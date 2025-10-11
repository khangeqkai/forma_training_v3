# Training Session Completion Map

## Overview
The `completion_map` field provides detailed rep-by-rep tracking of training session completion status, replacing the simple `completed_sets` counter with granular data that enables advanced analytics.

**Migration**: `completed_sets` column removed, replaced with `completion_map` (2025-10-11)

---

## Format

### Structure
```json
[[1,1,0,1], [1,1,1,1], [1,1,1,1]]
```

- **Nested array** mirroring `sets_json` structure from training profile
- **Outer array**: Each element represents one set
- **Inner arrays**: Each element represents one rep (work or rest)
- **Values**: `1` = success/completed, `0` = failed/skipped

---

## Encoding Rules

### Work Reps
- `1` = Rep succeeded (met target criteria)
- `0` = Rep failed, skipped, or abandoned

Determined by `rep_outcome` field in `training_breakdown` records:
- `'success'` → `1`
- `'failed_low_force'` → `0`
- `'skipped'` → `0`
- `'abandoned'` → `0`
- Not attempted (stopped early) → `0`

### Rest Periods
- `1` = Rest period completed (assumed if session continued)
- `0` = Rest period skipped/not reached (session stopped early)

**Note**: Rest periods are NOT stored in `training_breakdown` (work reps only). Rest completion is inferred:
- If session continued past rest period → `1`
- If session stopped before/during rest → `0`

---

## Examples

### Example Training Profile
```json
{
  "sets": [
    {
      "id": "set_0",
      "repetitions": [
        {"type": "left", "durationSeconds": 3, "targetLoad": 25.0},    // rep 0 (work)
        {"type": "rest", "durationSeconds": 3},                        // rep 1 (rest)
        {"type": "right", "durationSeconds": 3, "targetLoad": 30.0},   // rep 2 (work)
        {"type": "rest", "durationSeconds": 3}                         // rep 3 (rest)
      ]
    },
    {
      "id": "set_1",
      "repetitions": [
        {"type": "both", "durationSeconds": 5, "targetLoad": 40.0},    // rep 0 (work)
        {"type": "rest", "durationSeconds": 5},                        // rep 1 (rest)
        {"type": "both", "durationSeconds": 5, "targetLoad": 40.0},    // rep 2 (work)
        {"type": "rest", "durationSeconds": 5}                         // rep 3 (rest)
      ]
    },
    {
      "id": "set_2",
      "repetitions": [
        {"type": "left", "durationSeconds": 3, "targetLoad": 20.0},    // rep 0 (work)
        {"type": "rest", "durationSeconds": 3},                        // rep 1 (rest)
        {"type": "right", "durationSeconds": 3, "targetLoad": 25.0},   // rep 2 (work)
        {"type": "rest", "durationSeconds": 3}                         // rep 3 (rest)
      ]
    }
  ]
}
```

---

### Scenario 1: Perfect Completion ✅
**User completes all reps successfully**

```json
{
  "completion_map": "[[1,1,1,1], [1,1,1,1], [1,1,1,1]]",
  
  "all_reps_completed": true
}
```

**Interpretation**:
- Set 0: left✅, rest✅, right✅, rest✅
- Set 1: both✅, rest✅, both✅, rest✅
- Set 2: left✅, rest✅, right✅, rest✅

**Derived metrics** (calculated via `TrainingCompletionService`):
- `calculateCompletedSets()` → 3 (all sets have all work reps = 1)
- `calculateRestCompliance()` → 1.0 (100%)
- `countFailedReps()` → 0

---

### Scenario 2: Failed Rep in Middle Set ⚠️
**Set 0 perfect, Set 1 rep 2 failed, Set 2 perfect**

```json
{
  "completion_map": "[[1,1,1,1], [1,1,0,1], [1,1,1,1]]",
  
  "all_reps_completed": false
}
```

**Interpretation**:
- Set 0: `[1,1,1,1]` → All work reps successful ✅
- Set 1: `[1,1,0,1]` → first both✅, rest✅, second both❌, rest✅
- Set 2: `[1,1,1,1]` → All work reps successful ✅

**Derived metrics**:
- `calculateCompletedSets()` → 2 (Set 0 and Set 2 have all work reps successful)
- `countFailedReps()` → 1 (Set 1, rep index 2)
- `findFirstFailedSet()` → 1 (Set 1 index)

---

### Scenario 3: Stopped Early 🛑
**User completes Set 0, starts Set 1 but stops after first work rep**

```json
{
  "completion_map": "[[1,1,1,1], [1,0]]",
  
  "all_reps_completed": false
}
```

**Interpretation**:
- Set 0: Complete (all 4 reps tracked)
- Set 1: Partial (only 2 reps: first work rep done, rest skipped, then stopped)
- Set 2: Never attempted (not in map)

**Note**: When user stops mid-session, completion_map only includes attempted reps.

---

### Scenario 4: Multiple Failures Across Sets 📉
**Various failures throughout session**

```json
{
  "completion_map": "[[1,1,0,1], [0,1,1,1], [1,1,1,0]]",
  
  "all_reps_completed": false
}
```

**Interpretation**:
- Set 0: left✅, rest✅, right❌, rest✅
- Set 1: both❌, rest✅, both✅, rest✅
- Set 2: left✅, rest✅, right✅, rest❌ (or stopped)

**Derived metrics**:
- `calculateCompletedSets()` → 0 (no set has ALL work reps successful)
- `countFailedReps()` → 2
- `calculateRestCompliance()` → 0.83 (5/6 rest periods)

---

## Database Schema

### training_session Table
```sql
CREATE TABLE training_session (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  training_profile_snapshot TEXT NOT NULL,
  session_rating TEXT,
  device_snapshot TEXT,
  notes TEXT,
  climbing_metrics_snapshot TEXT,

  -- Completion tracking
  completion_map TEXT NOT NULL,        -- NEW: "[[1,1,0,1], [1,1,1,1]]"
  
  actual_duration_seconds INTEGER NOT NULL,
  all_reps_completed INTEGER NOT NULL, -- Boolean: 1 = completed all, 0 = stopped early

  -- Timestamps
  started_at TEXT NOT NULL,
  completed_at TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,

  INDEX idx_user (user_id),
  INDEX idx_completed (completed_at)
);
```

**Changes from previous schema**:
- ❌ Removed `completed_sets` column
- ✅ Added `completion_map` column

---

## TrainingCompletionService API

### Creating Completion Map

```dart
import 'package:your_app/features/train/domain/services/training_completion_service.dart';

// Build completion_map from breakdown records
final completionMapJson = TrainingCompletionService.createCompletionMap(
  profile: trainingProfile,
  breakdownRecords: localRecords, // List<Map<String, dynamic>> from database
);
// Returns: "[[1,1,0,1], [1,1,1,1]]"
```

### Parsing and Analysis
```dart// Calculate completed reps (replaces old completed_reps column)final completedReps = TrainingCompletionService.calculateCompletedReps(  completionMapJson: session.completionMap,  profile: trainingProfile,);

```dart
// Calculate completed sets (all work reps in set = 1)
final completedSets = TrainingCompletionService.calculateCompletedSets(
  completionMapJson: session.completionMap,
  profile: trainingProfile,
);

// Calculate rest compliance (0.0 to 1.0)
final restCompliance = TrainingCompletionService.calculateRestCompliance(
  completionMapJson: session.completionMap,
  profile: trainingProfile,
);

// Find first set with any failure
final firstFailedSetIndex = TrainingCompletionService.findFirstFailedSet(
  completionMapJson: session.completionMap,
  profile: trainingProfile,
);

// Count failed work reps
final failedCount = TrainingCompletionService.countFailedReps(
  completionMapJson: session.completionMap,
  profile: trainingProfile,
);

// Count skipped rest periods
final skippedRests = TrainingCompletionService.countSkippedRests(
  completionMapJson: session.completionMap,
  profile: trainingProfile,
);

// Check if specific rep completed
final repStatus = TrainingCompletionService.getRepCompletion(
  completionMapJson: session.completionMap,
  setIndex: 1,
  repIndex: 2,
);
// Returns: 1 (success), 0 (failed), or null (not found)

// Check if specific set fully completed
final setCompleted = TrainingCompletionService.isSetCompleted(
  completionMapJson: session.completionMap,
  profile: trainingProfile,
  setIndex: 0,
);
```

---

## Benefits

### 1. Granular Analytics
- **Performance patterns**: Identify which sets/reps consistently fail
- **Fatigue analysis**: Detect if failures cluster at session end
- **Rest behavior**: Track if users skip rest periods
- **Comparison**: Compare completion patterns across sessions

### 2. Backward Compatibility
- `completed_reps` can be calculated via `calculateCompletedReps()` method
- `completed_sets` can be calculated on-demand from `completion_map`
- No breaking changes to existing analytics

### 3. Future-Proof
- Can add new completion states (e.g., `2` = "assisted", `3` = "partial")
- Supports variable set lengths (stopped early)
- Enables rep-level UI feedback (show which reps failed)

### 4. Storage Efficient
- ~30-50 characters per session
- Example: `[[1,1,1,1],[1,0,1,1],[1,1,1,1]]` = 31 chars
- Negligible compared to snapshots (~600 chars)

---

## Migration Notes

### Database Migration
```sql
-- File: supabase/migrations/20251011_replace_completed_sets_with_completion_map.sql

-- Add completion_map column
ALTER TABLE training_session
ADD COLUMN completion_map TEXT NOT NULL DEFAULT '[]';

-- Remove completed_sets column
ALTER TABLE training_session
DROP COLUMN completed_sets;
```

### Code Changes
1. ✅ Schema updated: `lib/models/schema.dart`
2. ✅ Service created: `lib/features/train/domain/services/training_completion_service.dart`
3. ✅ Save page updated: `lib/features/train/presentation/pages/training_session_save_page.dart`

### No Data Migration Required
- No existing sessions in database
- Fresh start with new format

---

## Future Analytics Use Cases

### Performance Dashboard
```dart
// Calculate average completion rate per set position
Map<int, double> getSetCompletionRates(List<TrainingSession> sessions) {
  Map<int, List<bool>> setResults = {};

  for (var session in sessions) {
    for (int setIndex = 0; setIndex < profile.sets.length; setIndex++) {
      final isCompleted = TrainingCompletionService.isSetCompleted(
        completionMapJson: session.completionMap,
        profile: profile,
        setIndex: setIndex,
      );
      setResults.putIfAbsent(setIndex, () => []).add(isCompleted);
    }
  }

  return setResults.map((setIndex, results) =>
    MapEntry(setIndex, results.where((r) => r).length / results.length)
  );
}
```

### Fatigue Detection
```dart
// Check if failures cluster at end of session
bool detectFatigue(String completionMapJson, TrainingProfileEntity profile) {
  final firstFailedSet = TrainingCompletionService.findFirstFailedSet(
    completionMapJson: completionMapJson,
    profile: profile,
  );

  final totalSets = profile.sets.length;
  // If first failure in last 33% of session → fatigue likely
  return firstFailedSet != -1 && firstFailedSet >= (totalSets * 0.67);
}
```

### Rest Compliance Tracking
```dart
// Track rest period adherence over time
List<double> getRestComplianceHistory(List<TrainingSession> sessions) {
  return sessions.map((session) =>
    TrainingCompletionService.calculateRestCompliance(
      completionMapJson: session.completionMap,
      profile: getProfileFromSnapshot(session.trainingProfileSnapshot),
    )
  ).toList();
}
```

---

## Testing

### Unit Test Example
```dart
test('completion_map tracks failed rep in middle set', () {
  final profile = TrainingProfileEntity(...);
  final breakdownRecords = [
    {'rep_outcome': 'success'},  // Set 0, rep 0
    {'rep_outcome': 'success'},  // Set 0, rep 2
    {'rep_outcome': 'success'},  // Set 1, rep 0
    {'rep_outcome': 'failed_low_force'},  // Set 1, rep 2 ❌
    {'rep_outcome': 'success'},  // Set 2, rep 0
    {'rep_outcome': 'success'},  // Set 2, rep 2
  ];

  final completionMapJson = TrainingCompletionService.createCompletionMap(
    profile: profile,
    breakdownRecords: breakdownRecords,
  );

  expect(completionMapJson, '[[1,1,1,1],[1,1,0,1],[1,1,1,1]]');

  final completedSets = TrainingCompletionService.calculateCompletedSets(
    completionMapJson: completionMapJson,
    profile: profile,
  );

  expect(completedSets, 2); // Set 0 and Set 2 complete, Set 1 incomplete
});
```

---

## See Also

- [Training Session Data Architecture](training_session_data_architecture.md)
- [Storage Optimization Guide](storage_optimization_guide.md)
- `lib/features/train/domain/services/training_completion_service.dart` - Implementation
