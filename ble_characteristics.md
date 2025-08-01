# BLE Characteristics Documentation

This document provides comprehensive documentation for all BLE services and characteristics implemented in the FormaDueV3 smart scale device. Each characteristic is documented with its UUID, data format, access permissions, and usage examples.

## Table of Contents
- [Standard BLE Services](#standard-ble-services)
  - [Battery Service](#battery-service)
  - [Device Information Service](#device-information-service)
- [Custom Service](#custom-service)
  - [Device Management](#device-management)
  - [Training Mode](#training-mode)
  - [Calibration](#calibration)
  - [Configuration](#configuration)

## Standard BLE Services

### Battery Service
**Service UUID**: `180F` (Standard Battery Service)

#### Battery Level Characteristic
- **UUID**: `2A19`
- **Properties**: READ, NOTIFY
- **Data Type**: `uint8_t` (1 byte)
- **Range**: 0-100 (percentage)
- **Description**: Current battery level as a percentage
- **Update Frequency**: Every 30 seconds (automatic notifications)

**Usage Example**:
```
Read Response: 0x64 (100%)
Notification: 0x32 (50%)
```

### Device Information Service
**Service UUID**: `180A` (Standard Device Information Service)

#### Device Name Characteristic
- **UUID**: `2A00`
- **Properties**: READ
- **Data Type**: UTF-8 String
- **Max Length**: 32 bytes
- **Format**: Must start with "Forma#"
- **Default**: "Forma#Due"

#### Firmware Revision String
- **UUID**: `2A26`
- **Properties**: READ
- **Data Type**: UTF-8 String
- **Max Length**: 64 bytes
- **Default**: "1.0.0"

#### Manufacturer Name String
- **UUID**: `2A29`
- **Properties**: READ
- **Data Type**: UTF-8 String
- **Max Length**: 64 bytes
- **Default**: "Forma Training Pty Ltd Australia"

#### Model Number String
- **UUID**: `2A24`
- **Properties**: READ
- **Data Type**: UTF-8 String
- **Max Length**: 64 bytes
- **Default**: "1"

#### Hardware Revision String
- **UUID**: `2A27`
- **Properties**: READ
- **Data Type**: UTF-8 String
- **Max Length**: 64 bytes
- **Default**: "1.0.0"

#### Serial Number String
- **UUID**: `2A25`
- **Properties**: READ
- **Data Type**: UTF-8 String
- **Max Length**: 64 bytes
- **Default**: "100000"

## Custom Service
**Service UUID**: `72d06610-1ea5-4ec7-8691-959b38283571`

### Device Management

#### Name Change Characteristic
- **UUID**: `058f4d90-36f5-484f-bf1b-9bd857605ea3`
- **Properties**: WRITE
- **Data Type**: UTF-8 String
- **Max Length**: 32 bytes
- **Validation**: Must start with "Forma#"
- **Effect**: Device restarts after successful name change

**Usage Example**:
```
Write: "Forma#MyScale" (UTF-8 encoded)
Response: Device accepts and restarts with new name
```

#### Sleep Time Characteristic
- **UUID**: `ab27449b-448e-44fd-b587-624890f82b16`
- **Properties**: READ, WRITE, NOTIFY
- **Data Type**: `uint8_t` (1 byte)
- **Range**: 1-30 (minutes)
- **Default**: 3 minutes
- **Description**: Inactivity timeout before deep sleep

**Usage Example**:
```
Write: 0x05 (5 minutes)
Read Response: 0x05
Notification: 0x05 (after successful change)
```

### Training Mode

#### Training Mode Control
- **UUID**: `c8770637-1739-4677-b3aa-ca4bf61608a7`
- **Properties**: READ, WRITE, NOTIFY
- **Data Type**: `uint8_t` (1 byte)
- **Values**:
  - `0x00`: Stop training mode
  - `0x01`: Start training mode
- **Description**: Controls 60Hz real-time data streaming

**Usage Example**:
```
Write: 0x01 (start training)
Read Response: 0x01 (training active)
Notification: 0x00 (training stopped)
```

#### Training Data Stream
- **UUID**: `00767e89-b02b-487f-b636-9ccbd1e6acac`
- **Properties**: READ, NOTIFY
- **Data Type**: Binary packet (6 bytes)
- **Format**:
  ```
  Bytes 0-3: float weight (little-endian, kg)
  Byte 4: uint8_t gesture state
          - 0x00: No gesture
          - 0x01: Flip gesture detected
  Byte 5: uint8_t hall sensor state
          - 0x00: No trigger
          - 0x01: Left sensor triggered
          - 0x02: Right sensor triggered
  ```
- **Frequency**: 60Hz when training mode active

**Usage Example**:
```
Notification: 0x00 0x00 0x20 0x41 0x00 0x01
Decoded: Weight = 10.0kg, No gesture, Left hall sensor triggered
```

### Calibration

#### Calibration Command
- **UUID**: `1d8798da-5748-4b87-ae2c-02743c2935f1`
- **Properties**: WRITE
- **Data Type**: Binary packet
- **Format**:
  ```
  For Tare Command:
    Byte 0: 0x01 (CALIBRATION_CMD_START_TARE)
  
  For Weight Calibration:
    Byte 0: 0x02 (CALIBRATION_CMD_START_CALIBRATION)
    Bytes 1-4: float weight (little-endian, kg)
  ```

**Usage Examples**:
```
Tare: Write 0x01
Weight Calibration: Write 0x02 0x00 0x00 0x48 0x42 (50.0kg)
```

#### Calibration Status
- **UUID**: `12b92911-f3d2-4f6f-b23f-406215986291`
- **Properties**: READ, NOTIFY
- **Data Type**: `uint8_t` (1 byte)
- **Values** (SystemState enum):
  - `0x01`: SYSTEM_IDLE - Ready for calibration
  - `0x03`: SYSTEM_CALIBRATING_TARE - Tare in progress
  - `0x04`: SYSTEM_CALIBRATING_WEIGHT - Weight calibration in progress
  - `0x05`: SYSTEM_CALIBRATION_COMPLETE - Calibration finished
  - `0xFF`: SYSTEM_ERROR - Calibration error

**Usage Example**:
```
Read: 0x01 (ready)
Notification: 0x03 (tare started)
Notification: 0x05 (calibration complete)
```

#### Calibration Data
- **UUID**: `48c99f3c-833a-4148-8cff-6938fc08a8f3`
- **Properties**: READ, NOTIFY
- **Data Type**: Binary packet (16 bytes)
- **Format**:
  ```
  Bytes 0-3: int32_t zero_offset (little-endian)
  Bytes 4-7: float calibrated_weight (little-endian, kg)
  Bytes 8-11: int32_t calibrated_raw (little-endian)
  Bytes 12-15: float calibration_factor (little-endian)
  ```
- **Note**: Returns all zeros if no calibration data available

**Usage Example**:
```
Read Response: 16 bytes of calibration data
All zeros: No calibration performed yet
```

### Configuration

#### Gesture Configuration
- **UUID**: `66e178e3-58d6-4253-a75b-30a754b1f431`
- **Properties**: READ, WRITE, NOTIFY
- **Data Type**: Binary packet (16 bytes)
- **Format**:
  ```
  Bytes 0-3: float threshold_high (degrees/sec, little-endian)
  Bytes 4-7: float threshold_low (degrees/sec, little-endian)
  Bytes 8-9: uint16_t min_duration (ms, little-endian)
  Bytes 10-11: uint16_t debounce_time (ms, little-endian)
  Bytes 12-13: uint16_t timeout (ms, little-endian)
  Byte 14: uint8_t enabled (0=disabled, 1=enabled)
  Byte 15: uint8_t reserved
  ```

**Validation Ranges**:
- threshold_high: 1,500,000 - 3,000,000 degrees/sec
- threshold_low: 1,000,000 - 2,500,000 degrees/sec
- min_duration: 10 - 200 ms
- debounce_time: 100 - 1,000 ms
- timeout: 200 - 2,000 ms

**Default Values**:
- threshold_high: 1,800,000 degrees/sec
- threshold_low: 1,500,000 degrees/sec
- min_duration: 25 ms
- debounce_time: 250 ms
- timeout: 500 ms
- enabled: 1

#### Hall Sensor Configuration
- **UUID**: `b6101851-e548-40bc-8ee0-ba6f4a8ae545`
- **Properties**: READ, WRITE, NOTIFY
- **Data Type**: Binary packet (16 bytes)
- **Format**:
  ```
  Bytes 0-3: float threshold_voltage_left (volts, little-endian)
  Bytes 4-7: float threshold_voltage_right (volts, little-endian)
  Bytes 8-9: uint16_t debounce_time (ms, little-endian)
  Byte 10: uint8_t enabled (0=disabled, 1=enabled)
  Byte 11: uint8_t trigger_direction (0=voltage>threshold, 1=voltage<threshold)
  Bytes 12-15: uint8_t reserved[4]
  ```

**Validation Ranges**:
- threshold_voltage: 0.1 - 3.9 volts
- debounce_time: 10 - 1,000 ms

**Default Values**:
- threshold_voltage_left: 2.05V
- threshold_voltage_right: 2.05V
- debounce_time: 50 ms
- enabled: 1
- trigger_direction: 0

## Implementation Notes

### Data Encoding
- All multi-byte values use **little-endian** byte order
- Float values follow IEEE 754 single-precision format
- Strings are UTF-8 encoded without null termination

### State Machine Integration
Many operations are validated against the device's state machine:
- Training mode cannot start during calibration
- Calibration cannot start during training mode
- Name changes trigger device restart
- Some operations may be rejected based on current state

### Error Handling
- Invalid commands or data result in no action (fail silently)
- State transitions are logged internally for debugging
- LED patterns indicate various error conditions

### Performance Considerations
- Training mode runs at 60Hz with minimal latency
- BLE notifications are rate-limited to prevent buffer overflow
- Configuration changes take effect immediately
- Calibration processes take ~10 seconds (800 samples at 80 SPS)

## Example Application Flow

### Initial Setup
1. Connect to device
2. Read Device Information Service for device details
3. Read current configurations (gesture, hall sensor)
4. Subscribe to battery level notifications

### Calibration Process
1. Write `0x01` to Calibration Command (start tare)
2. Monitor Calibration Status notifications
3. Wait for status `0x05` (complete)
4. Write `0x02` + weight value to Calibration Command
5. Monitor status until complete
6. Read Calibration Data for stored values

### Training Mode Operation
1. Subscribe to Training Data notifications
2. Write `0x01` to Training Mode Control
3. Receive 60Hz data stream with weight, gesture, and hall sensor data
4. Write `0x00` to stop training mode

### Configuration Updates
1. Read current configuration
2. Modify desired parameters
3. Write complete 16-byte configuration packet
4. Verify with read or notification