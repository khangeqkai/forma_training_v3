# Gesture Detection API Documentation

## Overview

The FormaDueV3 device now includes gesture detection capabilities integrated into the training mode. When training mode is active, the device simultaneously streams weight measurements and gesture detection data via BLE notifications.

## Integration with Training Mode

### Training Mode Activation
Gesture detection is automatically enabled when training mode is started:
1. App writes `0x01` to Training Mode characteristic (`12345678-1234-1234-1234-123456789AC5`)
2. Device enters `SYSTEM_TRAINING` state
3. Both weight measurement and gesture detection begin operating
4. Combined data is streamed at 67Hz via Training Data characteristic

### Training Mode Deactivation
Gesture detection stops when training mode is stopped:
1. App writes `0x00` to Training Mode characteristic
2. Device returns to `SYSTEM_IDLE` state
3. Data streaming stops

## Data Protocol

### Enhanced Training Data Format
The Training Data characteristic (`12345678-1234-1234-1234-123456789AC6`) now sends **5-byte packets** instead of 4-byte:

```
Byte 0-3: Weight (IEEE 754 float, little-endian, kg)
Byte 4:   Gesture State (uint8, see states below)
```

### Gesture States
| Value | State | Description |
|-------|-------|-------------|
| `0` | `GESTURE_NONE` | No gesture detected |
| `1` | `GESTURE_FLIP_DETECTED` | Flip gesture was detected |

## Gesture Detection Behavior

### Detection Algorithm
- **Sensor**: LSM6DSV16X 6-axis IMU, Y-axis gyroscope
- **Threshold**: 1800°/sec to start detection, 1500°/sec to end
- **Duration**: Minimum 25ms gesture duration required
- **Debounce**: 250ms cooldown between gestures

### Gesture Persistence (Critical for App Developers)

**Key Feature**: Gesture state persists for **500ms** to prevent missed notifications.

#### How It Works:
1. **Detection**: When flip gesture is detected, gesture state becomes `1`
2. **Persistence**: State remains `1` for 500ms (approximately 33 BLE notifications)
3. **Reset**: After 500ms timeout, state automatically returns to `0`
4. **Blocking**: New gestures are ignored during the 500ms persistence period

#### Example Timeline:
```
Time 0ms:   Gesture detected → state = 1
Time 15ms:  BLE notification (gesture=1)
Time 30ms:  BLE notification (gesture=1)
Time 45ms:  BLE notification (gesture=1)
...         (continues for 500ms)
Time 500ms: Timeout → state = 0
Time 515ms: BLE notification (gesture=0)
```

## App Implementation Guidelines

### Data Parsing
```
// Pseudo-code for parsing 5-byte training data
byte[] data = characteristic.getValue();
float weight = bytesToFloat(data[0:3]);  // IEEE 754 little-endian
int gestureState = data[4];              // uint8
```

### Gesture Handling Strategy

#### Option 1: Edge Detection (Recommended)
Track state changes to detect gesture events:
```
// Pseudo-code
if (previousGestureState == 0 && currentGestureState == 1) {
    // New gesture detected
    onGestureDetected();
}
```

#### Option 2: State Monitoring
Monitor for any non-zero gesture state:
```
// Pseudo-code
if (currentGestureState == 1) {
    // Gesture is active (may be repeated notification)
    showGestureActive();
}
```

### Handling Multiple Notifications
**Important**: During the 500ms persistence period, the app will receive ~33 notifications with `gesture=1`. Apps should:
- Use edge detection to trigger actions only once per gesture
- Ignore repeated `gesture=1` values during persistence period
- Not rely on `gesture=0` as an "end of gesture" signal

## Reliability Features

### High Redundancy
- **33 notification attempts** per gesture (500ms ÷ 15ms intervals)
- Handles BLE packet loss, connection hiccups, and app processing delays
- Guarantees gesture delivery even with poor connection quality

### No False Positives
- **Physical thresholds**: Requires significant rotation (1800°/sec)
- **Duration filtering**: Minimum 25ms prevents noise
- **Debouncing**: 250ms cooldown prevents multiple detections

### No Missed Gestures
- **Continuous polling**: Gesture detection runs at 500-1000Hz internally
- **State persistence**: Ensures delivery even if gesture occurs between BLE notifications
- **Timeout-based reset**: Automatic cleanup prevents stuck states

## Technical Specifications

### Performance Characteristics
- **Detection Latency**: < 50ms from physical gesture to first BLE notification
- **Detection Rate**: Up to 4 gestures per second (250ms debounce)
- **BLE Overhead**: +1 byte per notification (5-byte vs 4-byte packets)
- **Power Impact**: Minimal (LSM6DSV16X already powered for motion detection)

### Gesture Requirements
- **Motion Type**: Rapid rotation around Y-axis (flip/roll motion)
- **Minimum Speed**: 1800°/sec peak rotation rate
- **Minimum Duration**: 25ms continuous motion above threshold
- **Direction**: Bidirectional (clockwise or counterclockwise)

## Error Conditions

### No Gesture Detection
If gesture detection is not working:
1. Verify training mode is active (`SYSTEM_TRAINING` state)
2. Check LSM6DSV16X sensor presence in device logs
3. Ensure sufficient gesture speed (>1800°/sec)
4. Verify gesture duration (>25ms)

### Stuck Gesture State
If gesture state remains `1` indefinitely:
- This should auto-resolve after 500ms maximum
- May indicate device firmware issue if persistent
- Stopping and restarting training mode will reset state

## Gesture Configuration API

### Overview
The gesture detection system can be configured at runtime using a dedicated BLE characteristic. This allows apps to customize gesture sensitivity, timing parameters, and enable/disable detection without firmware updates.

**Configuration Persistence**: Changes are automatically saved to NVS (Non-Volatile Storage) when the storage system is available. If NVS initialization fails, the device shows 4 blinks and enters deep sleep, following the standard error handling pattern.

### Configuration Characteristic
**UUID**: `12345678-1234-1234-1234-123456789ACA`  
**Properties**: READ, WRITE, NOTIFY  
**Data Size**: 16 bytes

### Configuration Data Structure
The configuration is sent as a 16-byte binary packet:

```
Byte 0-3:   thresholdHigh (IEEE 754 float, degrees/sec)
Byte 4-7:   thresholdLow (IEEE 754 float, degrees/sec)  
Byte 8-9:   minDuration (uint16_t, milliseconds)
Byte 10-11: debounceTime (uint16_t, milliseconds)
Byte 12-13: timeoutMs (uint16_t, milliseconds)
Byte 14:    enabled (uint8_t, 0=disabled 1=enabled)
Byte 15:    reserved (uint8_t, future use)
```

### Parameter Ranges and Validation

| Parameter | Min Value | Max Value | Default | Description |
|-----------|-----------|-----------|---------|-------------|
| `thresholdHigh` | 1,500,000 | 3,000,000 | 1,800,000 | Start detection threshold (°/sec) |
| `thresholdLow` | 1,000,000 | 2,500,000 | 1,500,000 | End detection threshold (°/sec) |
| `minDuration` | 10 | 200 | 25 | Minimum gesture duration (ms) |
| `debounceTime` | 100 | 1,000 | 250 | Cooldown between gestures (ms) |
| `timeoutMs` | 200 | 2,000 | 500 | BLE notification persistence (ms) |
| `enabled` | 0 | 1 | 1 | Detection enabled flag |

### Configuration Constraints
- **Hysteresis Required**: `thresholdHigh` must be greater than `thresholdLow`
- **Safety Blocking**: Configuration changes blocked during:
  - Active gesture detection
  - Calibration processes  
  - BLE name changes
  - Gesture persistence timeout period

### Usage Examples

#### Reading Current Configuration
```dart
// Flutter example
List<int> config = await gestureConfigChar.read();
double thresholdHigh = bytesToFloat(config.sublist(0, 4));
double thresholdLow = bytesToFloat(config.sublist(4, 8));
int minDuration = bytesToUint16(config.sublist(8, 10));
// ... parse remaining fields
```

#### Writing New Configuration  
```dart
// Flutter example - increase sensitivity
ByteData buffer = ByteData(16);
buffer.setFloat32(0, 2000000.0, Endian.little);  // thresholdHigh
buffer.setFloat32(4, 1600000.0, Endian.little);  // thresholdLow
buffer.setUint16(8, 20, Endian.little);          // minDuration
buffer.setUint16(10, 200, Endian.little);        // debounceTime
buffer.setUint16(12, 400, Endian.little);        // timeoutMs
buffer.setUint8(14, 1);                          // enabled
buffer.setUint8(15, 0);                          // reserved

await gestureConfigChar.write(buffer.buffer.asUint8List());
```

### Configuration Response Behavior

#### Successful Update
1. Configuration validated and applied immediately
2. Gesture detection state reset  
3. New settings saved to NVS storage (if NVS system available)
4. Notification sent with new configuration

#### Rejected Update
1. Validation fails or change blocked
2. Original configuration maintained
3. Notification sent with current (unchanged) configuration
4. Check device logs for rejection reason

### Safety and State Management

#### When Changes Are Allowed
- ✅ System idle state
- ✅ Training mode (if no active gesture)
- ✅ Any time gesture detection is inactive

#### When Changes Are Blocked
- ❌ Active gesture detection in progress
- ❌ Gesture persistence timeout active  
- ❌ Calibration procedures running
- ❌ BLE name change in progress

#### Configuration Persistence
- **NVS Storage**: Configuration automatically saved to flash memory when NVS system is available
- **Startup Loading**: Saved configuration loaded on device boot (defaults used if NVS unavailable)
- **Factory Reset**: Use all-zero values to reset to defaults
- **NVS System Failure**: If NVS initialization fails, device shows 4 blinks and enters deep sleep

### Troubleshooting

#### Configuration Not Applied
1. Check parameter ranges and validation constraints
2. Verify no active gesture or calibration in progress
3. Ensure 16-byte packet size exactly
4. Check device debug logs for specific rejection reason
5. If device shows 4 blinks on startup, NVS system has failed

#### Gesture Detection Not Working
1. Verify `enabled` flag is set to 1
2. Check threshold values aren't too high/low
3. Ensure minimum duration isn't too long
4. Verify device is in training mode

#### NVS System Behavior
The gesture configuration system respects the device's NVS (Non-Volatile Storage) initialization status:

**Normal Operation (NVS Available)**
- Configuration changes persist across device reboots
- Custom settings automatically saved to flash memory
- Full persistence guarantee for all parameter changes

**Degraded Operation (NVS Unavailable)**
- Configuration changes work during current session
- Changes lost when device restarts (reverts to defaults)
- Device remains fully functional for gesture detection
- Only affects persistence, not real-time functionality

**Critical NVS Failure**
- Device shows 4 blinks on startup and enters deep sleep
- No gesture configuration possible until NVS issue resolved
- Button press wakes device to retry initialization
- Indicates hardware or filesystem corruption requiring attention

## Migration Notes

### From 4-byte to 5-byte Packets
Existing apps receiving training data must be updated to handle the new 5-byte format:
- **Breaking Change**: Packet size increased from 4 to 5 bytes
- **Weight Data**: Still in bytes 0-3 (unchanged format)
- **New Data**: Gesture state in byte 4

### Backward Compatibility
- Training mode activation/deactivation unchanged
- Weight data format and precision unchanged
- BLE characteristics and UUIDs unchanged
- Only packet size and gesture data added