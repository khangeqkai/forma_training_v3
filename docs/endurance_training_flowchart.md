# ENDURANCE TRAINING MODE DECISION-MAKING FLOWCHART

## Overview
This flowchart documents the complete decision-making flow for endurance training mode, covering both single hand and both hands configurations with all critical decision points and state transitions.

## Visual Flowchart

### Main Training Flow
```mermaid
graph TD
    %% INITIALIZATION
    A[SESSION START] --> B[Load Endurance Profile]
    B --> C{Target Hands?}
    C -->|Single| D[Set Hand Selection]
    C -->|Both| E[Start with RIGHT Hand]
    D --> PULL[PULL RH/LH]
    E --> PULL
    
    %% MAIN TRAINING CYCLE
    PULL --> TARGET{In Target Zone?<br/>±10% tolerance}
    TARGET -->|No| WAIT[Wait for Target Zone]
    WAIT --> TARGET
    TARGET -->|Yes| HOLD[HOLD X seconds]
    
    %% HOLD PHASE
    HOLD --> ZONE_CHECK{Still in Zone?}
    ZONE_CHECK -->|Yes| TIMER_CHECK{Timer Done?}
    ZONE_CHECK -->|No| GRACE[Start 3-sec Grace Period<br/>Pause hold timer]
    GRACE --> GRACE_CHECK{Grace period status?}
    GRACE_CHECK -->|Back in zone| RESUME[Resume hold timer]
    GRACE_CHECK -->|Grace expired| FAIL[FAIL REP]
    RESUME --> TIMER_CHECK
    TIMER_CHECK -->|No| ZONE_CHECK
    TIMER_CHECK -->|Yes| SUCCESS_DOWN[SUCCESS DOWN<br/>Green gradient]
    
    %% DOWN STATES
    SUCCESS_DOWN --> RELEASE1{Force < 1kg?}
    RELEASE1 -->|No| RELEASE1
    RELEASE1 -->|Yes| COMPLETE[COMPLETE REP]
    
    %% REP PROGRESSION
    COMPLETE --> PROGRESS[Update Rep/Set Counters]
    FAIL --> PROGRESS
    PROGRESS --> DONE_CHECK{Training Complete?}
    DONE_CHECK -->|Yes| END[Navigate to Save Page]
    DONE_CHECK -->|No| REST_TYPE{Rest Type?}
    
    %% REST HANDLING
    REST_TYPE -->|Between Reps| REST_REPS[RH/LH IN X<br/>Back & Skip Available]
    REST_TYPE -->|Between Sets| REST_SETS[Rest X<br/>Back & Skip Available]
    REST_TYPE -->|No Rest| POST_REST_CHECK
    
    REST_REPS --> REST_TIMER{Timer Done?}
    REST_SETS --> REST_TIMER
    REST_TIMER -->|No| REST_TIMER
    REST_TIMER -->|Yes| POST_REST_CHECK[Check Current Force]
    
    %% POST-REST FORCE CHECK (NEW CRITICAL LOGIC)
    POST_REST_CHECK --> FORCE_CHECK{Force > 5kg?}
    FORCE_CHECK -->|Yes| POST_REST_DOWN[POST-REST DOWN<br/>No rep completion]
    FORCE_CHECK -->|No| PULL
    
    POST_REST_DOWN --> RELEASE2{Force < 1kg?}
    RELEASE2 -->|No| RELEASE2
    RELEASE2 -->|Yes| PULL
    
    %% STYLING
    classDef start fill:#e1f5fe
    classDef display fill:#e8f5e8
    classDef decision fill:#fff3e0
    classDef action fill:#f3e5f5
    classDef rest fill:#fff8e1
    classDef critical fill:#ffebee
    
    class A,END start
    class PULL,SUCCESS_DOWN,POST_REST_DOWN,REST_REPS,REST_SETS display
    class C,TARGET,ZONE_CHECK,TIMER_CHECK,RETURN,RELEASE1,RELEASE2,DONE_CHECK,REST_TYPE,REST_TIMER,FORCE_CHECK decision
    class B,D,E,HOLD,GRACE,COMPLETE,FAIL,PROGRESS action
    class WAIT,POST_REST_CHECK rest
    class FORCE_CHECK,POST_REST_DOWN critical
```

### Button Availability Rules
```mermaid
graph LR
    %% FORCE-BASED BUTTON CONTROL
    STATE[Current State] --> FORCE_CHECK{Current Force}
    FORCE_CHECK -->|> 5kg| DISABLED[Back & Skip<br/>DISABLED]
    FORCE_CHECK -->|≤ 5kg| ENABLED[Back & Skip<br/>ENABLED]
    
    %% SPECIAL CASES
    REST[During REST<br/>RH/LH IN X<br/>Rest X] --> ALWAYS_ON[Buttons Always<br/>ENABLED]
    
    %% SKIP BEHAVIOR
    ENABLED --> SKIP{Skip Pressed}
    SKIP -->|During PULL/HOLD| ATOMIC[Skip Rep Atomic<br/>Fail + Progress]
    SKIP -->|During Rest Reps| SKIP_REP[Skip Entire Rep<br/>Fail + Progress]
    SKIP -->|During Rest Sets| SKIP_REST[Skip Rest Only<br/>Go to Force Check]
    
    classDef buttons fill:#fff8e1
    classDef special fill:#e8f5e8
    classDef skip fill:#fce4ec
    
    class DISABLED,ENABLED,ALWAYS_ON buttons
    class REST special
    class ATOMIC,SKIP_REP,SKIP_REST skip
```

## CRITICAL DECISION POINTS EXPLAINED

### 1. Target Zone Detection (±10% tolerance)
**Source:** `EnduranceTrainingDisplayWidget._isCurrentValueInTargetZone()`
- **Logic:** `currentValue within [targetForce - 10%, targetForce + 10%]`
- **Evidence:** Line 122 in `endurance_session_service.dart`

### 2. Grace Period Logic (3-second window)
**Source:** `EnduranceTrainingDisplayWidget` (lines 108-116)
- **Decision:** User exits zone during HOLD → 3-sec grace → Resume or Fail
- **Evidence:** `outOfZoneGracePeriodSeconds: 3` in `EnduranceProfileEntity`

### 3. Rep Completion vs Hand Switching
**Single Hand:**
```
Rep++ → Check set completion → Check training completion
```

**Both Hands:**
```
Rep++ → Hand switch → Check both hands completion → Check training completion
```

**Evidence:** `EnduranceSessionService._completeRepForHand()` vs `_completeRepForBothHands()` (lines 338-501)

### 4. Rest Type Determination
**Source:** `EnduranceRestManager.determineRestType()` (lines 13-73)

**Logic:**
- `currentRep == 1 && currentSet > 1` → **REST BETWEEN SETS** (5 min default)
- Otherwise → **REST BETWEEN REPS** (profile duration)

### 5. Button Availability & Skip Logic (UPDATED)
**Source:** `training_session_page.dart._isForceHigh()` (lines 194-221)

#### **Button Availability Rules:**
- **Both Back & Skip buttons DISABLED when:** `currentValue > 5.0kg` (user actively pulling)
- **Exception during REST periods:** Force check returns `false` - buttons remain ENABLED during countdowns
- **Evidence:** `_isForceHigh()` returns `false` when `isCountdownVisible` is `true` (lines 197-201)

#### **Skip Button Behavior (Context-dependent):**
- **During PULL/HOLD:** Skip Rep Atomic (fail + progress to next rep/hand)  
- **During REST between reps:** Skip entire rep (fail + progress to next rep/hand)
- **During REST between sets:** Skip only rest period (jump to force check after rest)

### 6. Training Completion Check
**Source:** `EnduranceSessionService.isEnduranceTrainingCompleted()` (lines 504-537)

- **Single Hand:** `currentSet > totalSets`
- **Both Hands:** `leftCurrentSet > leftTotalSets AND rightCurrentSet > rightTotalSets`

## KEY ARCHITECTURAL COMPONENTS

### Core Services and Their Responsibilities:

1. **TrainingModeController**
   - Session management and coordination
   - Rep completion/failure operations
   - Skip button handling

2. **EnduranceSessionService**  
   - Rep/set progression logic
   - Data collection during holds
   - Completion detection

3. **EnduranceOperationsManager**
   - Complete/fail/skip operations
   - Max pull statistics integration

4. **EnduranceTrainingDisplayWidget**
   - Main UI state machine (PULL/HOLD/DOWN/REST)
   - Timer management
   - Grace period handling

5. **EnduranceRestManager**
   - Rest type determination
   - Rest timing coordination

## CRITICAL BUSINESS RULES

### Target Zone Calculation
- Uses device-specific max pull data when available
- Falls back to general max pull statistics
- **±10% tolerance** for target zone boundaries

### Hand Selection Logic
- **Single Left:** Always `HandSelection.left`
- **Single Right:** Always `HandSelection.right`  
- **Both Hands:** Starts with `HandSelection.right`, alternates after completing all reps in a set

### Rest Period Behavior
- **All BLE data is frozen** during rest periods
- Rest between reps shows hand-specific countdown ("RH IN X", "LH IN X")
- Rest between sets shows generic countdown ("Rest X")
- **Both hands mode:** Rest between sets only when both hands reach same set, rep 1

### Data Collection
- **Rep timing starts** when user enters target zone
- **Force metrics calculated** from raw data points during hold duration
- **Failed reps still collect data** for analytics
- **Skipped reps without timing** get minimal data records

## POTENTIAL ISSUES IDENTIFIED

### 1. User Experience Issues
- **Both hands mode confusion**: Users might expect simultaneous training
- **Asymmetric advantage**: Right hand always gets "fresh start" at new sets
- **Complex skip behavior**: Same button has different effects based on state

### 2. Technical Complexity
- **State dependencies**: Skip behavior changes based on current state
- **Grace period edge cases**: Animation pause/resume timing inconsistencies
- **Rest period data freeze**: Complete BLE data blocking during countdowns

### 3. Business Logic Edge Cases
- **Zero duration rest**: Profile allows 0-second rest periods
- **Grace period during hold**: Timer pause/resume creates timing complexity
- **Hand switching algorithm**: Both hands mode has complex progression logic

## EXAMPLE FLOW SCENARIOS

### Scenario 1: Single Left Hand, 2 sets of 3 reps each
```
START → PULL LH → HOLD 20 → DOWN → (Complete Rep 1) → 
LH IN 20 → PULL LH → HOLD 20 → DOWN → (Complete Rep 2) → 
LH IN 20 → PULL LH → HOLD 20 → DOWN → (Complete Rep 3, Set 1) →
Rest 300 → PULL LH → HOLD 20 → DOWN → (Complete Rep 1, Set 2) → 
LH IN 20 → PULL LH → HOLD 20 → DOWN → (Complete Rep 2) →
LH IN 20 → PULL LH → HOLD 20 → DOWN → (Complete Rep 3, Set 2) →
TRAINING COMPLETE
```

### Scenario 2: Both Hands, 1 set of 2 reps each  
```
START → PULL RH → HOLD 20 → DOWN → (Complete RH Rep 1) →
RH IN 20 → PULL RH → HOLD 20 → DOWN → (Complete RH Rep 2, RH Set 1 done) →
Rest → PULL LH → HOLD 20 → DOWN → (Complete LH Rep 1) →
LH IN 20 → PULL LH → HOLD 20 → DOWN → (Complete LH Rep 2, LH Set 1 done) →
TRAINING COMPLETE (both hands finished set 1)
```

---
*Generated from code analysis of `/lib/features/` endurance training implementation*
*Key files: `training_mode_controller.dart`, `endurance_session_service.dart`, `endurance_training_display_widget.dart`*