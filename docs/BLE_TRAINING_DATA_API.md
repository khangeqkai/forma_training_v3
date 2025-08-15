# FormaDue V3 - Optimized BLE Training Data API Documentation
## Developer Integration Guide for 3-Byte Voltage Monitoring Format

### Overview

This document provides complete technical specifications for integrating with the FormaDue V3 optimized training data format. The new system provides real-time voltage monitoring capabilities while reducing bandwidth by 50% through advanced bit-packing techniques and time-division multiplexing.

---

## API Changes Summary

### What Changed
- **Packet Size**: Reduced from 6 bytes to 3 bytes (50% reduction)
- **Data Format**: Changed from float-based to optimized bit-packed integers
- **New Feature**: Added real-time Hall sensor voltage monitoring
- **Performance**: 50% less BLE bandwidth usage

### What Stayed the Same
- **BLE Characteristic UUID**: `00767e89-b02b-487f-b636-9ccbd1e6acac` (unchanged)
- **Notification Rate**: Still 60Hz BLE notifications
- **Training Mode Control**: Same start/stop mechanism via training mode characteristic
- **Connection Flow**: Identical BLE connection and service discovery

---

## Data Format Specification

### Packet Structure (3 bytes total)

```
Byte 0: [W7][W6][W5][W4][W3][W2][W1][W0]           // Weight bits 0-7
Byte 1: [X][C][H][G][W11][W10][W9][W8]             // Mixed data byte  
Byte 2: [V7][V6][V5][V4][V3][V2][V1][V0]           // Voltage bits 0-7

Where:
W = Weight bits (12 bits total: W11-W0)
G = Gesture bit (1 bit)
H = Hall state bit (1 bit) 
C = Voltage channel bit (1 bit)
V = Voltage bits (8 bits: V7-V0)
X = Unused/reserved (1 bit)
```

### Bit Field Breakdown

| Field | Bits | Position | Range | Resolution | Description |
|-------|------|----------|-------|------------|-------------|
| Weight | 12 | Byte0[7:0] + Byte1[3:0] | 0-4095 | 0.1kg | Weight measurement |
| Gesture | 1 | Byte1[4] | 0-1 | On/Off | Flip gesture detection |
| Hall State | 1 | Byte1[5] | 0-1 | None/Any | Simplified hall trigger |
| Channel | 1 | Byte1[6] | 0-1 | Left/Right | Voltage channel indicator |
| Reserved | 1 | Byte1[7] | - | - | Future expansion |
| Voltage | 8 | Byte2[7:0] | 0-255 | 1.2mV | Hall sensor voltage |

---

## Data Encoding Algorithms

### Weight Encoding
```
Input Range: 0.0kg to 409.5kg
Resolution: 0.1kg steps
Encoding: encoded_weight = (weight_kg × 10)
Decoding: weight_kg = encoded_weight ÷ 10

Examples:
0.0kg    → 0     → 0.0kg
125.7kg  → 1257  → 125.7kg  
299.9kg  → 2999  → 299.9kg
409.5kg  → 4095  → 409.5kg (maximum)
```

### Voltage Encoding  
```
Input Range: 1.55V to 1.85V (Hall sensor operating range)
Resolution: 1.2mV (0.0012V)
Encoding: encoded = ((voltage - 1.5) ÷ 0.3) × 255
Decoding: voltage = 1.5 + ((encoded ÷ 255) × 0.3)

Examples:
1.500V → 0   → 1.500V
1.650V → 128 → 1.650V  
1.800V → 255 → 1.800V
```

### Gesture Encoding
```
Values: 0 = No gesture detected, 1 = Flip gesture detected
Direct binary mapping (no transformation required)
```

### Hall State Encoding (Simplified)
```  
Original States: 0=None, 1=Left triggered, 2=Right triggered
Simplified Logic: any_triggered = (original_state > 0) ? 1 : 0
Values: 0 = No hall sensors triggered, 1 = Any hall sensor triggered
```

### Channel Encoding
```
Values: 0 = Left voltage channel, 1 = Right voltage channel
Alternates with each packet transmission (time-division multiplexing)
```

---

## Time-Division Multiplexing Protocol

### Alternating Pattern
The system uses time-division multiplexing to provide both left and right voltage readings:

```
Time    Channel   Content
0ms     Left      Weight + Gesture + Hall + Left Voltage
17ms    Right     Weight + Gesture + Hall + Right Voltage  
33ms    Left      Weight + Gesture + Hall + Left Voltage
50ms    Right     Weight + Gesture + Hall + Right Voltage
...     Continues alternating indefinitely
```

### Data Reconstruction Logic
```
Client-Side Pseudocode:
1. Receive 3-byte packet
2. Extract channel bit from byte 1, position 6
3. Extract voltage from byte 2
4. if (channel == 0):
       leftVoltage = decodeVoltage(voltage)
   else:
       rightVoltage = decodeVoltage(voltage)
5. Update UI with appropriate voltage reading
```

### Update Frequencies
- **Weight, Gesture, Hall State**: 60Hz (every packet)
- **Left Voltage**: 30Hz (every other packet) 
- **Right Voltage**: 30Hz (every other packet)
- **Combined Voltage Data**: 60Hz effective rate

---

## Client Implementation Guide

### Packet Parsing Algorithm

#### Step 1: Extract Weight (12 bits)
```
weight_low = packet[0]                    // Extract bits 0-7
weight_high = packet[1] & 0x0F           // Extract bits 8-11 (mask lower 4 bits)
encoded_weight = (weight_high << 8) | weight_low
actual_weight_kg = encoded_weight / 10.0
```

#### Step 2: Extract Gesture (1 bit)
```
gesture_bit = (packet[1] >> 4) & 0x01    // Extract bit 4
gesture_detected = (gesture_bit == 1)
```

#### Step 3: Extract Hall State (1 bit)  
```
hall_bit = (packet[1] >> 5) & 0x01       // Extract bit 5
hall_triggered = (hall_bit == 1)
```

#### Step 4: Extract Channel (1 bit)
```
channel_bit = (packet[1] >> 6) & 0x01    // Extract bit 6
is_right_channel = (channel_bit == 1)
```

#### Step 5: Extract Voltage (8 bits)
```
encoded_voltage = packet[2]               // Full byte
normalized = encoded_voltage / 255.0
actual_voltage = 1.5 + (normalized * 0.3)
```

### State Management

#### Voltage State Tracking
```
class VoltageTracker {
    float leftVoltage = 1.5;     // Last received left voltage
    float rightVoltage = 1.5;    // Last received right voltage
    long leftTimestamp = 0;      // When left was last updated
    long rightTimestamp = 0;     // When right was last updated
    
    updateVoltage(channel, voltage, timestamp) {
        if (channel == 0) {
            leftVoltage = voltage;
            leftTimestamp = timestamp;
        } else {
            rightVoltage = voltage;
            rightTimestamp = timestamp;
        }
    }
}
```

#### Data Freshness
- **Maximum age difference**: 17ms between left/right readings
- **Steady state**: One reading is current, other is max 17ms old
- **Initial state**: Both readings start at 1.5V until first packets received

---

## Integration Examples

### Real-Time Voltage Monitoring UI

#### Dashboard Display Logic
```
Display Elements:
- Weight: Update every packet (60Hz)
- Gesture Indicator: Update every packet (60Hz)  
- Hall Trigger Status: Update every packet (60Hz)
- Left Voltage: Update when channel=0 (30Hz)
- Right Voltage: Update when channel=1 (30Hz)
- Voltage Threshold Sliders: Interactive adjustment
```

#### Threshold Tuning Workflow
```
User Experience:
1. User starts training mode
2. App displays real-time weight and both voltage readings
3. User adjusts left/right threshold sliders
4. App shows live voltage vs threshold comparison
5. User sees immediate trigger state feedback
6. 30Hz voltage updates provide smooth adjustment experience
```

### Data Logging and Analysis

#### Logging Strategy
```
For each received packet:
- Store: timestamp, weight, gesture, hall_state, channel, voltage
- Interpolate: missing voltage channel from previous reading
- Export: complete data set with both voltages per timestamp
```

#### Data Validation
```
Validation Checks:
- Weight range: 0.0 to 409.5kg
- Voltage range: 1.5V to 1.8V  
- Channel alternation: Should alternate 0,1,0,1...
- Packet rate: Should be ~60Hz ±5%
- Data continuity: No gaps longer than 100ms
```

---

## Error Handling and Edge Cases

### Packet Validation
```
Validation Rules:
1. Packet length must be exactly 3 bytes
2. Weight encoding should not exceed 4095 (409.5kg)
3. Voltage should decode to 1.5-1.8V range
4. Channel bit should alternate reasonably (not stuck on one value)
5. Reserved bit (position 7) should be ignored
```

### Connection State Handling
```
Training Mode States:
- INACTIVE: Packets contain zero data (0,0,0)
- STARTING: First few packets may have default values
- ACTIVE: Full alternating voltage data available
- STOPPING: May receive final packets with zero data
```

### Missing Data Recovery
```
Timeout Handling:
- If no packets for >200ms: Mark connection as unstable
- If voltage channel stuck: Use last known value for missing channel
- If weight data invalid: Display error, continue voltage monitoring
- If BLE disconnects: Clear all readings, show disconnected state
```

---

## Performance Characteristics

### Bandwidth Comparison
| Metric | Old Format | New Format | Improvement |
|--------|------------|------------|-------------|
| Packet Size | 6 bytes | 3 bytes | 50% reduction |
| Data Rate | 360 B/s | 180 B/s | 50% less bandwidth |
| BLE Efficiency | High | Very High | Improved |
| Power Usage | Normal | Reduced | Lower consumption |

### Precision Analysis  
| Parameter | Old Precision | New Precision | Notes |
|-----------|---------------|---------------|--------|
| Weight | 32-bit float | 0.1kg steps | Appropriate for 1-decimal display |
| Voltage | Not available | 1.2mV | Excellent for threshold tuning |
| Gesture | 8-bit enum | 1-bit binary | Sufficient for on/off detection |
| Hall State | 8-bit enum | 1-bit binary | Simplified but adequate |

### Latency Characteristics
- **Weight/Gesture/Hall**: 0ms additional latency (60Hz maintained)
- **Voltage Updates**: Max 17ms age difference between channels
- **Threshold Response**: 30Hz update rate provides smooth feedback
- **Total System**: Faster due to reduced I2C polling

---

## Migration Guide

### For Existing Integrations

#### Quick Migration Checklist
1. **Update packet parsing logic** from 6-byte to 3-byte format
2. **Implement bit extraction** instead of direct byte/float reading  
3. **Add voltage state tracking** for alternating channels
4. **Update UI** to display voltage information
5. **Test threshold adjustment** workflow with live voltage feedback

#### Backward Compatibility
- **BLE characteristics remain unchanged** (same UUIDs and properties)
- **Training mode control identical** (start/stop commands unchanged)
- **Connection flow unchanged** (same service discovery process)
- **Notification subscription same** (same characteristic for data)

#### Breaking Changes
- **Packet structure completely different** (requires parser rewrite)
- **Data types changed** (float to integer encoding)
- **Hall state simplified** (3-state to 2-state)
- **New alternating voltage concept** (requires state management)

---

## Testing and Validation

### Unit Test Requirements
```
Parser Tests:
- Test weight encoding/decoding across full range
- Test voltage encoding/decoding precision  
- Test bit field extraction accuracy
- Test alternating channel detection
- Test edge cases (min/max values)

Integration Tests:
- Test 60Hz packet reception
- Test channel alternation pattern
- Test voltage state tracking
- Test UI updates at correct frequencies
- Test threshold adjustment responsiveness
```

### Performance Validation
```
Metrics to Monitor:
- Packet reception rate (should be ~60Hz)
- Channel alternation pattern (should be 0,1,0,1...)
- Voltage update frequencies (30Hz each channel)
- UI responsiveness during threshold adjustment
- Memory usage for state tracking
- Battery life improvement measurement
```

---

## Troubleshooting Guide

### Common Integration Issues

#### Incorrect Weight Values
- **Symptom**: Weight readings too high/low by factor of 10
- **Cause**: Forgot to divide by 10 in decoding
- **Fix**: Ensure weight_kg = encoded_weight / 10.0

#### Missing Voltage Updates  
- **Symptom**: One voltage channel never updates
- **Cause**: Not handling channel alternation properly
- **Fix**: Check channel bit extraction and state management

#### Precision Loss
- **Symptom**: Voltage readings appear "jumpy" or imprecise
- **Cause**: Integer truncation in voltage decoding
- **Fix**: Use floating-point arithmetic in normalization

#### Performance Issues
- **Symptom**: UI updates seem slow or choppy
- **Cause**: Processing every packet instead of batching updates
- **Fix**: Update UI at display refresh rate, not packet rate

### Debug Information
```
Useful Debug Outputs:
- Raw packet bytes (hex): "A1 B2 C3"
- Parsed values: "Weight: 125.7kg, Gesture: 1, Hall: 0, Channel: LEFT, Voltage: 1.678V"
- Channel alternation: "L-R-L-R-L-R..." (should be regular pattern)
- Update frequencies: "Weight: 60Hz, Left V: 30Hz, Right V: 30Hz"
```

---

## Future Considerations

### Reserved Bit Usage
The unused bit in byte 1, position 7 is reserved for future enhancements:
- Additional gesture types
- System status indicators  
- Error condition flags
- Extended hall sensor states

### Potential Optimizations
- **Compression**: Could apply additional data compression if needed
- **Adaptive Rates**: Could adjust voltage update rates based on activity
- **Multi-Device**: Format supports extension for multiple sensor nodes
- **Precision Scaling**: Could dynamically adjust resolution based on use case

### API Evolution
- **Version Detection**: Consider adding version indicator for future format changes
- **Capability Negotiation**: Could implement format negotiation between device and client
- **Backward Compatibility**: Plan for supporting multiple formats simultaneously

---

This documentation provides everything needed to successfully integrate with the optimized FormaDue V3 training data format while taking full advantage of the new voltage monitoring capabilities and performance improvements.