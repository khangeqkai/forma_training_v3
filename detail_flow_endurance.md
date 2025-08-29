# Endurance Mode: Complete State Flow & BLE Control

## 🚀 **Training Launch Sequence**

```
Training Mode Start
    ↓
Set _shouldShowInitialPull = true
    ↓
UI: "PULL LH" / "PULL RH" / "PULL BOTH"
    ↓
BLE: ✅ ACTIVE (Processing all force data)
```

---

## 🎯 **User Pull Phase**

### **Phase 1: Initial Pull**
```
User Starts Pulling (force > threshold)
    ↓
hasReachedThreshold = true
    ↓
Check: _isCurrentValueInTargetZone()
```

### **Branch A: IN TARGET ZONE** ✅
```
Force enters target zone
    ↓
Set _shouldShowInitialPull = false
    ↓
Call _checkAndStartHoldTimer()
    ↓
Start hold countdown: "HOLD 7", "HOLD 6"...
    ↓
BLE: ✅ ACTIVE (Monitoring zone compliance)
```

### **Branch B: OUT OF TARGET ZONE** ❌
```
Force above/below target zone
    ↓
UI: Shows force reading (TrainingDisplayWidget)
    ↓
BLE: ✅ ACTIVE (Waiting for target zone entry)
```

---

## ⏱️ **Hold Timer Phase**

### **Scenario 1: Perfect Hold (Stays In Zone)**
```
Hold timer counts down: 7→6→5→4→3→2→1→0
    ↓
Timer completes → _showDownState()
    ↓
UI: "DOWN" (green background)
    ↓
BLE: ✅ ACTIVE (Waiting for release)
    ↓
User releases (force < 1kg)
    ↓
Call _completeHoldSequence()
```

### **Scenario 2: Out of Zone During Hold**
```
User leaves target zone during hold
    ↓
Start grace period (e.g., 3 seconds)
    ↓
Pause hold timer animation
    ↓
UI: Pulsing "HOLD X" (warning colors)
    ↓
BLE: ✅ ACTIVE (Monitoring return to zone)
```

**Sub-Branch 2A: Returns to Zone**
```
User re-enters target zone within grace period
    ↓
Resume hold timer animation
    ↓
Continue normal countdown
    ↓
BLE: ✅ ACTIVE
```

**Sub-Branch 2B: Grace Period Expires**
```
Grace period expires (still out of zone)
    ↓
Call _handleFailedRep()
    ↓
Mark rep as FAILED
    ↓
Check user's current force status...
```

---

## 📊 **Rep Completion Outcomes**

### **SUCCESS PATH** ✅
```
_completeHoldSequence()
    ↓
Hide success gradient
    ↓
Mark rep as COMPLETED
    ↓
Call _determineRestType()
    ↓
Branch to rest outcome...
```

### **FAILURE PATH** ❌
```
_handleFailedRep()
    ↓
Mark rep as FAILED
    ↓
Check current force level:

IF force < 1kg (already released):
    ↓
Skip to next rep → _determineRestType()
    
IF force > 1kg (still pulling):
    ↓
Show "DOWN" → Wait for release → _determineRestType()
```

---

## 🛑 **Rest Type Determination & BLE BLOCKING**

### **Rest Type Decision Tree**
```
_determineRestType()
    ↓
Check: Is this the last rep of current set?
    
NO (More reps in set):
    ↓
    RestType.betweenReps
    ↓
    Call _startRestBetweenReps()
    
YES (Set complete):
    ↓
    Check: Is this the last set?
    
    NO (More sets): RestType.betweenSets → _startRestBetweenSets()
    YES (Training complete): RestType.none → Training ends
```

### **REST BETWEEN REPS** (LH IN X / RH IN X)
```
_startRestBetweenReps()
    ↓
Set _isInRestPhase = true
    ↓
🛑 BLE BLOCKED: showCountdown() called
    ↓
Show blue gradient background
    ↓
UI: "LH IN 5", "RH IN 4"... (Blue bar + White text)
    ↓
BLE: ❌ BLOCKED (All force data ignored)
    ↓
Timer counts down to 0
    ↓
Call _stopRestTimer()
```

### **REST BETWEEN SETS** (Rest X)
```
_startRestBetweenSets()
    ↓
Set _isInRestPhase = true
    ↓
🛑 BLE BLOCKED: showCountdown() called
    ↓
Show blue gradient background
    ↓
UI: "Rest 30", "Rest 29"... (Blue bar + White text)
    ↓
BLE: ❌ BLOCKED (All force data ignored)
    ↓
Timer counts down to 0
    ↓
Call _stopRestTimer()
```

---

## ▶️ **BLE RESUMPTION & Next Cycle**

### **Rest Timer Completion**
```
_stopRestTimer()
    ↓
▶️ BLE RESUMED: hideCountdown() called
    ↓
Check current force level:

IF force < 5kg (not pulling):
    ↓
    Set _shouldShowInitialPull = true
    ↓
    UI: "PULL LH" / "PULL RH"
    ↓
    BLE: ✅ ACTIVE → Wait for next pull
    
IF force > 5kg (still pulling):
    ↓
    Show "DOWN" state
    ↓
    BLE: ✅ ACTIVE → Wait for release
    ↓
    When released → Transition to "PULL"
```

---

## ⏭️ **Skip Button Interactions**

### **Skip During Active Training**
```
Skip pressed during Pull/Hold/Down
    ↓
_handleExternalSkip() → _skipCurrentRep()
    ↓
Cancel all active timers
    ↓
Mark current rep as FAILED
    ↓
🛑 BLE BLOCKED: Transition to rest
    ↓
Proceed to normal rest flow
```

### **Skip During Rest Between Reps**
```
Skip pressed during "LH IN X"
    ↓
_handleExternalSkip() → _skipEntireRep()
    ↓
Skip entire next rep + Mark as failed
    ↓
Determine if need another rest period
    ↓
Either: Continue rest or End training
```

### **Skip During Rest Between Sets**
```
Skip pressed during "Rest X"
    ↓
_handleExternalSkip() → _skipRestBetweenSets()
    ↓
▶️ BLE RESUMED: End rest immediately
    ↓
hideCountdown() + hideRestGradient()
    ↓
Set _shouldShowInitialPull = true
    ↓
Ready for next set
```

---

## 🔄 **BLE Control Summary**

### **BLE ACTIVE States** ✅
- Initial Pull ("PULL LH/RH")
- Target Zone Monitoring
- Hold Timer Counting
- Grace Period Monitoring
- Force Reading Display
- "DOWN" State (waiting for release)

### **BLE BLOCKED States** ❌
- "LH IN X" / "RH IN X" countdown
- "Rest X" countdown
- During any rest timer period
- Triggered by `enduranceCountdownVisibilityProvider = true`

### **Critical Timing**
- **BLOCK START**: Instant when `showCountdown()` called
- **BLOCK END**: Instant when `hideCountdown()` called
- **NO GAPS**: Zero-latency state transitions

---

## 📋 **State Variables Reference**

| Variable | Controls | Impact |
|----------|----------|---------|
| `_isInRestPhase` | Rest phase logic | Blocks UI state changes |
| `_shouldShowInitialPull` | Pull message display | Shows "PULL" vs force reading |
| `_isInHoldPhase` | Hold countdown active | Enables timer logic |
| `_isShowingDown` | DOWN state display | Shows release instruction |
| `enduranceCountdownVisibilityProvider` | **BLE blocking** | **Controls all BLE processing** |
| `_currentRestType` | Rest type tracking | Determines UI colors/text |

---

## 🎯 **Flow Completion**

Training ends when:
1. All sets × reps completed successfully
2. User manually stops training
3. All reps skipped (training considered failed)

**Final State**: Return to training selection with session results saved.