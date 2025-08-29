# Endurance Mode: Temporal Data Collection & Event System

## 🎯 **Overview**

This document describes the complete temporal data collection system for endurance training mode, implementing the Event-Based Dual-Stream Compression Algorithm with continuous 60Hz force monitoring and comprehensive event tracking.

## 📊 **Force Collection Strategy**

### **Hybrid Collection with Rest Period Gaps**
- **Collection Rate**: 60Hz (16.67ms intervals) when BLE active
- **Threshold Rule**: Values < 5kg stored as 0kg in temporal data
- **Above Threshold**: Store actual force value (e.g., 6.8kg → 6.8kg)
- **Below Threshold**: Normalize to zero (e.g., 3.2kg → 0kg)
- **During Rest Periods**: BLE FULLY BLOCKED - no data collection (gaps in stream)

### **Rest Duration Tracking**
✅ **Timestamp-Based**: Record start/end timestamps during rest periods  
✅ **Actual Duration Only**: Store only actual rest time (not planned vs actual)  
✅ **Skip Timing**: Capture exact moment when user skips rest  
✅ **Gap Acceptable**: Force stream gaps during rest are intentional  

### **Force Stream Example**
```
Timeline: [6.2, 5.8, 7.1, 0] [4-second gap] [0, 5.1, 6.8, 7.2]
Meaning:  [Pull----] [REST_DURATION: 4s] [----Pull]
```

---

## 🗂️ **Event Registry for Endurance Mode**

### **Core Training Events (1-99)**
| ID | Event Type | Payload | Trigger Point | Description |
|----|------------|---------|---------------|-------------|
| 1 | SET_START | No | Training launch | Begin new set |
| 2 | REP_START | No | Enter target zone | Begin rep attempt |
| 3 | REP_COMPLETE | No | Hold timer complete | Successful rep |
| 5 | SET_COMPLETE | No | All reps done | Finish current set |
| 8 | HAND_SWITCH | Yes | Hand selection change | 0=left, 1=right, 2=both |
| 9 | REP_FAILED | Yes | Grace expires OR skip | 0=grace expired, 1=user skipped |

### **System Events (100-199)**
| ID | Event Type | Payload | Trigger Point | Description |
|----|------------|---------|---------------|-------------|
| 100 | SESSION_PAUSE | No | App background/exit | BLE paused |
| 101 | SESSION_RESUME | No | App foreground | BLE resumed |
| 102 | REST_DURATION | Yes | Rest period end | Actual duration in seconds |

### **Rest Interaction Events (200-299) - NEW**
| ID | Event Type | Payload | Trigger Point | Description |
|----|------------|---------|---------------|-------------|
| 200 | SKIP_DURING_REST_REPS | No | Skip during "LH IN X" | Skip rest between reps countdown |
| 201 | SKIP_DURING_REST_SETS | No | Skip during "Rest X" | Skip rest between sets countdown |

---

## 🚀 **Training Launch Sequence**

### **Step 1: Training Mode Initialization**
```
User taps "Start Training"
    ↓
Initialize temporal data collection
    ↓
Generate: SET_START (ID: 1) at sample 0
    ↓
State: IDLE → SET_ACTIVE
    ↓
UI: "PULL LH" / "PULL RH" / "PULL BOTH"
    ↓
Begin 60Hz force collection (all values, <5kg as 0)
```

### **Step 2: Initial Force Data**
```
Sample 0-50: [0, 0, 0, 0, 0...] → User not pulling yet
Sample 51: [5.2] → User starts pulling
Sample 52-60: [5.8, 6.2, 6.5...] → Force increasing
```

---

## 🎯 **Training Scenarios & Event Generation**

### **Scenario 1: Perfect Rep (Full Hold)** ✅

**Force Timeline:**
```
[0, 0, 0, 5.2, 6.8, 7.1, 7.3, 7.2, 7.0, 6.9, 7.1, 7.2, 0, 0, 0...]
```

**Event Sequence:**
1. **Sample 3**: Force enters target zone → `REP_START (ID: 2)`
2. **Sample 11**: Hold timer completes → `REP_COMPLETE (ID: 3)`  
3. **Sample 12**: Force drops to 0 (user released)
4. **Sample 12**: Rest begins → `REST_DURATION (ID: 102)` + payload (rest seconds)

**Key Points:**
- BLE buttons disabled from sample 3-12 (force > 5kg)
- Perfect timing preservation in force stream
- Clean event markers at state transitions

### **Scenario 2: Failed Rep (Grace Period)** ❌

**Force Timeline:**
```
[0, 0, 5.1, 6.8, 5.2, 4.1, 0, 0, 0, 6.2, 7.1, 5.8, 0, 0, 0...]
```

**Event Sequence:**
1. **Sample 2**: Force enters target zone → `REP_START (ID: 2)`
2. **Sample 4**: Force leaves zone (but hold timer continues during grace period)
3. **Sample 6**: Grace period expires → `REP_FAILED (ID: 9)` + payload: 0 (grace expired)
4. **Sample 6**: Rest begins → `REST_DURATION (ID: 102)` + payload

**Key Points:**
- Force stream shows exact moment of zone exit (sample 4)
- Grace period tracked through force data (samples 4-6)
- REP_FAILED generated when grace expires, not when zone exited

### **Scenario 3: User Drops Below 5kg Then Skips** ⏭️

**Force Timeline:**
```
[0, 0, 5.8, 6.2, 5.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0...]
```

**Event Sequence:**
1. **Sample 2**: Force > 5kg (no REP_START - never entered target zone)
2. **Sample 5**: Force drops below 5kg → Skip button becomes available
3. **Sample 10**: User taps skip → `REP_FAILED (ID: 9)` + payload: 1 (user skipped)
4. **Sample 10**: Rest begins → `REST_DURATION (ID: 102)` + payload

**Key Points:**
- No REP_START event generated (never reached target zone)
- Skip available only when force = 0 in stream
- REP_FAILED with payload 1 marks the user-initiated skip

### **Scenario 4: Exit During Active Pull** 🚪

**Force Timeline:**
```
[0, 0, 0, 5.2, 6.1, 7.3, 8.1, 7.8, 0, 0, 0...]
```

**Event Sequence:**
1. **Sample 3**: Force enters target zone → `REP_START (ID: 2)`
2. **Sample 7**: User taps back (force still > 5kg) → Should be disabled!
3. **Sample 8**: Force drops → Exit allowed → `SESSION_PAUSE (ID: 100)`
4. **Session End**: No SESSION_RESUME (incomplete session)

**Key Points:**
- Back button disabled samples 3-7 (force > 5kg)
- SESSION_PAUSE only when force returns to 0
- No REP_COMPLETE or REP_FAILED (incomplete rep - no failure event generated)

---

## 🛑 **BLE Blocking & Rest Duration Tracking**

### **Rest Between Reps (LH IN X / RH IN X)**
```
REP_COMPLETE → Record timestamp T1 (rest starts)
    ↓
Trigger: showCountdown() → BLE FULLY BLOCKED (no data collection)
    ↓
Force stream: [GAP during rest countdown]
    ↓
Timer expires OR skip → Record timestamp T2 (rest ends)
    ↓
Generate: REST_DURATION (ID: 102) + payload: (T2-T1) actual seconds
    ↓
hideCountdown() → BLE collection resumes
    ↓
Force stream: [GAP] [0, 6.2, 7.1...] when user pulls again
```

### **Rest Between Sets (Rest X)**
```
SET_COMPLETE → Record timestamp T1 (rest starts)  
    ↓
Same BLE blocking mechanism as rest between reps
    ↓
Force stream: [GAP during entire rest period]
    ↓
Timer expires OR skip → Record timestamp T2 (rest ends)
    ↓
Generate: REST_DURATION (ID: 102) + payload: (T2-T1) actual seconds
    ↓
Next set begins with user pull
```

### **Critical Point: Complete BLE Blocking During Rest**
- **Force Collection**: STOPPED during rest periods (creates gaps)
- **BLE Processing**: BLOCKED during rest periods (no UI decisions)
- **Duration Tracking**: Timestamp-based calculation (T2-T1)
- **Result**: Force stream has gaps, actual rest duration in events

---

## ⏭️ **Skip Button Event Tracking**

### **Skip During Rest Between Reps**
```
State: Showing "LH IN 3"
    ↓
User taps skip → SKIP_DURING_REST_REPS (ID: 200)
    ↓
hideCountdown() → BLE processing resumes
    ↓
Continue to next rep without waiting
```

### **Skip During Rest Between Sets** 
```
State: Showing "Rest 15"
    ↓
User taps skip → SKIP_DURING_REST_SETS (ID: 201)
    ↓
hideCountdown() → BLE processing resumes
    ↓
Continue to next set without waiting
```

### **Skip During Active Training**
```
State: Force > 5kg (buttons disabled)
    ↓
Skip button disabled → No SKIP_DURING_ACTIVE events generated
    ↓
Exception: If somehow triggered → SKIP_DURING_ACTIVE (ID: 202) + error flag
```

### **Skip Button Availability Rules**
| Force Value | Back Button | Skip Button | Events Possible |
|-------------|-------------|-------------|-----------------|
| > 5kg | ❌ Disabled | ❌ Disabled | Training events only |
| = 0kg (rest) | ✅ Available | ✅ Available | REP_FAILED (payload 1) + Exit events |
| = 0kg (countdown) | ❌ Disabled | ✅ Available | Skip rest events only |

---

## 🔄 **Complete Event Flow Examples**

### **Successful 2-Rep Set with Hand Switch**
```
Sample 0: SET_START (ID: 1)
[0, 0, 0, 5.2, 6.8, 7.1, 7.2, 7.1, 0, 0, 0, 0, 0...]

Sample 3: REP_START (ID: 2)
Sample 7: REP_COMPLETE (ID: 3) 
Sample 8: REST_DURATION (ID: 102) + payload: 5 seconds
Sample 8: HAND_SWITCH (ID: 8) + payload: 1 (right hand)

[0, 0, 0, 0, 0, 6.1, 7.3, 7.8, 7.5, 7.2, 0, 0, 0...]

Sample 13: REP_START (ID: 2)
Sample 17: REP_COMPLETE (ID: 3)
Sample 18: SET_COMPLETE (ID: 5)
```

### **Failed Rep with Skip During Rest**
```
Sample 0: SET_START (ID: 1)  
[0, 0, 5.2, 6.8, 5.1, 0, 0, 0, 0, 0...]

Sample 2: REP_START (ID: 2)
Sample 4: REP_FAILED (ID: 9) + payload: 0 [grace period expired]
Sample 5: REST_DURATION (ID: 102) + payload: 5 seconds  
Sample 8: SKIP_DURING_REST_REPS (ID: 200) [user skipped rest]

[0, 0, 6.3, 7.1, 7.8, 7.2, 0, 0...]

Sample 10: REP_START (ID: 2) [next rep immediately]
```

---

## 🎛️ **Edge Cases & Error Handling**

### **Edge Case 1: Rapid 5kg Oscillations**
**Scenario**: User oscillates around 5kg threshold
```
Force: [4.8, 5.1, 4.9, 5.2, 4.7, 5.3]
Stored: [0, 5.1, 0, 5.2, 0, 5.3]
```
**Handling**: No hysteresis - store exactly as received with threshold rule
**Benefits**: Perfect timing preservation, no data loss

### **Edge Case 2: Target Zone Micro-Exits**
**Scenario**: Force briefly exits target zone during hold
**Force Stream**: Shows exact exit/re-entry timing
**Grace Period**: Tracked through continuous force data
**Events**: REP_FAILED only if grace period fully expires

### **Edge Case 3: App Kill During Active Rep**
```
Sample 0: SET_START (ID: 1)
Sample 50: REP_START (ID: 2)
[Force data stops abruptly at sample 78]
Result: Incomplete session, no SESSION_PAUSE event
```

### **Edge Case 4: BLE Disconnection**
```
Last force reading: Sample 234
Gap in data: Samples 235-456 (BLE disconnected)
Reconnection: Sample 457 → SESSION_PAUSE + SESSION_RESUME events
```

### **Edge Case 5: Invalid Skip During Active Training**
```
Scenario: Skip somehow triggered while force > 5kg (should be impossible)
Event: No skip event generated - buttons disabled
Handling: Log as UI error, ignore skip request
Result: Training continues normally
```

---

## 📊 **Data Compression Benefits**

### **Force Stream Compression**
```
Original 10-minute session: 36,000 samples × 4 bytes = 144KB
With 0-normalization: Long sequences of 0 compress to <1KB
Typical compression: 144KB → 15-25KB (80-85% reduction)
```

### **Event Stream Efficiency**
```
Typical 10-minute session events: 20-40 events
Event data: <200 bytes uncompressed
Post-compression: <50 bytes
```

### **Combined Benefits**
- **Perfect timeline preservation**
- **Superior compression ratios**  
- **Rich contextual information**
- **No data reconstruction needed**

---

## 🔧 **Implementation Integration Points**

### **High-Frequency Data Collection Service**
- **Input**: Raw BLE force readings at 60Hz
- **Processing**: Apply 5kg threshold rule (< 5kg → 0)
- **Output**: Continuous force stream + event triggers
- **Storage**: Dual-stream temporal data blob

### **Training Mode Controller**
- **Event Generation**: Based on state machine transitions
- **Skip Tracking**: Generate skip events with context
- **Session Management**: Handle pause/resume scenarios

### **Endurance Display Widget**
- **BLE Blocking**: Coordinate with data collection during rest
- **Event Triggers**: Generate training events at state changes
- **Force Threshold**: Respect button disable rules

### **Analytics Engine**
- **Timeline Reconstruction**: Direct from continuous force stream
- **Event Analysis**: Rich training pattern detection
- **Rest Analysis**: Count consecutive 0 values for rest duration
- **Performance Metrics**: Success rates, timing analysis, fatigue detection

This comprehensive system provides complete temporal training data with perfect timing preservation and rich contextual information for advanced analytics while maintaining superior compression efficiency.