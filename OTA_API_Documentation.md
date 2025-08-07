# FormaDueV3 OTA Firmware Update API Documentation

## Overview

This document describes the BLE-based Over-The-Air (OTA) firmware update system for the FormaDueV3 ESP32-S3 device. The system supports secure firmware updates with CRC32 integrity verification, battery protection, and real-time progress monitoring.

## BLE Service Architecture

### OTA Service
**UUID**: `4a9ad582-1c69-4e64-8dd2-79ec46b85022`

### Characteristics

1. **OTA Control Characteristic**
   - **UUID**: `5cb3f143-0bd4-43c6-94ad-e5e9cb4876b7`
   - **Properties**: Write
   - **Purpose**: Send commands (BEGIN, END, ABORT)

2. **OTA Data Characteristic**
   - **UUID**: `b2f8953f-3798-4ceb-93a9-d057dab4ce1a`
   - **Properties**: Write
   - **Purpose**: Stream firmware binary data

3. **OTA Status Characteristic**
   - **UUID**: `c64f970a-61e6-41c6-8028-4810c5dba638`
   - **Properties**: Read, Notify
   - **Purpose**: Monitor progress and status

## Complete OTA Process Flow

### Phase 1: Pre-Update Preparation

1. **Device Discovery and Connection**
   - Scan for devices advertising the FormaDueV3 OTA service
   - Connect to the target device
   - Verify the device is in IDLE state (not in training/calibration mode)

2. **MTU Negotiation**
   - Negotiate the maximum MTU size (device prefers 512 bytes)
   - Calculate optimal chunk size: MTU - 3 bytes (for BLE header)
   - Larger MTU = faster transfer speeds

3. **Firmware Preparation**
   - Read the firmware binary file from storage
   - Calculate the total file size
   - **Compute CRC32 checksum of the entire firmware file**:
     - Use **IEEE 802.3 CRC32** algorithm (polynomial 0xEDB88320)
     - Initial value: 0xFFFFFFFF
     - Final XOR: 0xFFFFFFFF (invert result)
     - Process entire firmware file as binary data
     - Common libraries: zlib.crc32(), boost::crc_32_type, etc.
   - Validate firmware size is between 100KB and 2MB

4. **Device Readiness Check**
   - Subscribe to Status characteristic notifications
   - Read current device status to confirm IDLE state
   - Check battery level (device will reject if below 30%)

### Phase 2: OTA Initiation

5. **Send BEGIN Command**
   - **With CRC32 verification** (recommended):
     - Send 9 bytes: `[0x01, size(4 bytes little-endian), crc32(4 bytes little-endian)]`
     - **CRC32 format**: 32-bit unsigned integer in little-endian byte order
     - **Example**: CRC32 = 0x84C3F03B → bytes = [0x3B, 0xF0, 0xC3, 0x84]
   - **Without CRC32 verification** (legacy):
     - Send 5 bytes: `[0x01, size(4 bytes little-endian)]`
   - Write command to OTA Control characteristic

6. **Wait for Acknowledgment**
   - Monitor Status characteristic for response
   - **Success**: Status = 0x01 (ACTIVE), Progress = 0%
   - **Failure**: Status = error code (0x10-0x15)
   - If CRC32 enabled, verify expected CRC32 appears in status bytes 2-5

### Phase 3: Data Transfer

7. **Stream Firmware Data**
   - Split firmware into chunks based on negotiated MTU
   - Write each chunk to OTA Data characteristic
   - **Important**: Maintain sequential order, no gaps or overlaps
   - **Timing**: No artificial delays needed - device handles flow control

8. **Monitor Transfer Progress**
   - Status notifications provide real-time progress updates
   - Progress percentage in status byte 1 (0-100)
   - Status remains 0x01 (ACTIVE) during transfer
   - If CRC32 enabled, computed CRC32 appears in status bytes 6-9

9. **Handle Transfer Errors**
   - If write fails or device reports error (status 0x13)
   - Transfer is automatically aborted
   - Device returns to IDLE state
   - App should retry or notify user of failure

### Phase 4: Verification and Completion

10. **Send END Command**
    - After all data chunks sent successfully
    - Send 1 byte: `[0x03]` to OTA Control characteristic
    - Device begins verification process

11. **Firmware Verification Process** (Device-side)
    - Device validates total bytes received = expected size
    - If CRC32 enabled: compares computed vs expected CRC32
    - Device validates firmware headers and integrity
    - Process typically takes 2-5 seconds

12. **Final Status Check**
    - **Success**: Status = 0x02 (SUCCESS), Progress = 100%
    - **CRC32 Failure**: Status = 0x12 (ERROR_CRC32)
    - **Size Mismatch**: Status = 0x11 (ERROR_SIZE)  
    - **Other Failure**: Status = 0x14 (ERROR_FINALIZE)

13. **Device Restart**
    - On successful verification, device automatically restarts
    - BLE connection will be lost during restart
    - New firmware begins execution after restart
    - Allow 5-10 seconds for complete restart cycle

### Phase 5: Error Handling and Recovery

14. **Abort Process** (if needed)
    - Send ABORT command: `[0x02]` to Control characteristic
    - Device immediately cancels OTA and returns to IDLE
    - Use for user cancellation or critical errors

15. **Connection Loss Handling**
    - If BLE disconnects during transfer, device auto-aborts
    - Partial firmware is discarded
    - Device remains on original firmware
    - App can retry entire process from beginning

16. **Timeout Protection**
    - **Total timeout**: 5 minutes maximum for entire OTA process
    - **Data timeout**: 30 seconds without receiving data chunks
    - **Auto-abort**: Device automatically aborts and returns to IDLE
    - **Recovery**: App can detect timeout and retry process

17. **Battery Protection**
    - Device rejects OTA if battery below 30%
    - Returns error status 0x10 (ERROR_BATTERY)
    - App should advise user to charge device

## Status Characteristic Format

The 10-byte status format provides comprehensive information:

- **Byte 0**: Status Code
  - `0x00` = IDLE (ready for OTA)
  - `0x01` = ACTIVE (transfer in progress)  
  - `0x02` = SUCCESS (completed successfully)
  - `0x10` = ERROR_BATTERY (insufficient battery)
  - `0x11` = ERROR_SIZE (invalid firmware size)
  - `0x12` = ERROR_CRC32 (checksum mismatch)
  - `0x13` = ERROR_WRITE (data write failure)
  - `0x14` = ERROR_FINALIZE (completion failure)
  - `0x15` = ERROR_ALREADY_ACTIVE (OTA in progress)

- **Byte 1**: Progress Percentage (0-100)

- **Bytes 2-5**: Expected CRC32 (little-endian, 0 if not enabled)

- **Bytes 6-9**: Computed CRC32 (little-endian, updated during transfer)

## CRC32 Implementation Details

### Algorithm Specification
The device uses **IEEE 802.3 CRC32** (also known as CRC-32/ISO-HDLC):
- **Polynomial**: 0xEDB88320 (reflected form of 0x04C11DB7)
- **Initial value**: 0xFFFFFFFF
- **Final XOR**: 0xFFFFFFFF (invert result)
- **Input reflection**: Yes (LSB first)
- **Output reflection**: Yes

### Platform-Specific Implementation

**Flutter/Dart**:
```dart
// Use archive package: crc32()
import 'package:archive/archive.dart';
Uint8List firmwareBytes = await file.readAsBytes();
int crc32Value = getCrc32(firmwareBytes);
```

**JavaScript/Node.js**:
```javascript
// Use crc-32 package
const CRC32 = require('crc-32');
const crc32 = CRC32.buf(firmwareBuffer) >>> 0; // Convert to unsigned
```

**Python**:
```python
import zlib
with open('firmware.bin', 'rb') as f:
    firmware_data = f.read()
crc32 = zlib.crc32(firmware_data) & 0xFFFFFFFF
```

**C/C++**:
```c
// Use zlib or implement IEEE 802.3 CRC32
uint32_t crc32 = crc32(0L, firmware_data, firmware_size);
```

### Byte Order Conversion
Convert CRC32 to little-endian bytes for BLE transmission:
```
CRC32 = 0x84C3F03B
Bytes = [0x3B, 0xF0, 0xC3, 0x84]  // LSB first
```

## Best Practices for App Implementation

### Transfer Optimization
- Negotiate maximum MTU for fastest transfer speeds
- Use largest possible chunk sizes (MTU - 3 bytes)
- Stream data continuously without artificial delays
- Monitor transfer rate and show estimated time remaining

### User Experience
- Display progress bar using status notifications
- Show transfer speed and time remaining
- Provide clear error messages for different failure types
- Allow user cancellation via ABORT command
- Warn user about battery requirements before starting

### Error Recovery
- Implement retry logic for connection failures
- Validate firmware file before starting transfer
- Handle device restart gracefully
- Provide clear success/failure feedback

### Security Considerations
- Always use CRC32 verification for production updates
- Validate firmware file authenticity before transfer
- Ensure firmware is intended for specific device model
- Consider implementing additional security measures as needed

## Typical Transfer Performance

- **Small firmware** (500KB): 30-60 seconds
- **Large firmware** (1.5MB): 90-180 seconds  
- **Factors affecting speed**: MTU size, BLE connection quality, device processing
- **Optimal conditions**: MTU 512+, good signal strength, minimal interference

This documentation provides the complete flow for implementing OTA firmware updates. The process is designed to be robust, secure, and user-friendly while providing comprehensive error handling and progress feedback.