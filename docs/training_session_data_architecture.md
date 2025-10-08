# Training Session Data Architecture

## 🎯 Overview

Two-tier data capture system for training sessions using PowerSync (Supabase + Flutter):

- **Tier 1:** Local-only temporary data (in-progress session)
- **Tier 2:** Persistent synced data (saved session after user confirmation)

---

## 🔧 **CRITICAL: Prerequisites Before Implementation**

These issues MUST be resolved before implementing the training session save flow:

### **P0 - High-Frequency Data Collection Architecture Change**

**Current Issue**: `HighFrequencyDataCollectionService` collects data for the entire session and returns one blob at the end. This architecture requires a separate temporal blob FOR EACH WORK REP.

**Location**: `lib/features/train/data/services/high_frequency_data_collection_service.dart`

**Current Flow**:
```dart
initialize() → collect for entire session → getFinalCompressedData() at end
```

**Required Flow**:
```dart
// For EACH work rep completion:
1. startCollectingForRep()   // Start fresh data collection for this rep
2. [User does rep]             // Collect 60Hz data during rep
3. stopCollectingForRep()      // Finalize this rep's data collection
4. getRepCompressedData()      // Get compressed blob for THIS rep only
5. saveToBreakdownLocal()      // Save with temporal_blob_data for this rep
6. resetForNextRep()           // Clear buffer for next rep
```

**Impact**: Major refactoring required. Each work rep row in database needs its own compressed blob.

**Implementation Requirements**:
- Add per-rep data collection windows (not session-wide)
- Add buffer management for individual reps
- Add state tracking for current rep's data collection
- Modify compression to work on per-rep data segments

---

### **P0 - Data Corruption Bug in Pause/Resume Service**

**Current Issue**: `training_pause_resume_service.dart:203-204` causes mixed data corruption when user backgrounds app mid-rep and resumes.

**Location**: `lib/features/device/domain/services/training_pause_resume_service.dart:203-204`

**Current Code (WRONG)**:
```dart
// Resume HF data service from same index (don't increment - user restarts same rep)
final resumeIndex = state.pausedDataIndex ?? 0;
_hfDataService.resumeFrom(resumeIndex);  // ❌ CAUSES DATA CORRUPTION
```

**Why This is Wrong**:
```
User does rep → 5 seconds of data collected (indices 0-299 at 60Hz)
App backgrounds → HF service pauses at index 299
App resumes → resumeFrom(299) continues from index 299
Rep RESETS to PULL state (structured_training_session_page.dart:725)
User does rep again → NEW data appends starting at index 300
Temporal blob = [0-299: old attempt, 300-599: actual rep] ❌ MIXED DATA
```

**Required Fix**:
```dart
// CORRECT: Reset HF service for fresh data collection
_hfDataService.reset();  // Clear all data, start fresh

// Remove pausedDataIndex from state (no longer needed)
final updatedState = state.copyWith(
  isBackgroundPaused: false,
  pausedDataIndex: null,  // Remove this field entirely
  backgroundTime: null,
  errorMessage: null,
);
```

**Why This Fix Works**:
- User was mid-rep → partial data collected
- App backgrounds → HF pauses (keeps data temporarily)
- App resumes → HF resets (discards partial data)
- Rep resets to PULL state → user starts fresh
- New rep data collected cleanly from index 0

**Implementation Note**:
- This reset happens in pause/resume service for **background → resume** flow
- For **timeout** and **disconnect exit**, HF reset happens in those handlers (session ends, no resume)
- Matches UI behavior: rep always restarts from PULL state after background pause

---

### **P0 - HF Service Architecture & Ownership**

**Current Issue**: No specification for how `StructuredTrainingSessionPage` accesses HF service for per-rep collection lifecycle.

**Problem**: HF service is currently injected only into `TrainingPauseResumeService`, but `StructuredTrainingSessionPage` needs to call per-rep collection methods during rep completion.

**Required Architecture Decision - Option A (Recommended): Controller Wrapper Methods**

```dart
// Modify TrainingModeController to expose HF methods
class TrainingModeController extends _$TrainingModeController {
  final HighFrequencyDataCollectionService _hfDataService;

  // Per-rep data collection lifecycle
  void startRepDataCollection() {
    _hfDataService.startCollectingForRep();
  }

  Future<Uint8List?> stopRepDataCollection() async {
    return await _hfDataService.stopCollectingForRep();
  }

  void resetForNextRep() {
    _hfDataService.resetForNextRep();
  }

  // Existing methods...
}
```

**Usage in StructuredTrainingSessionPage**:
```dart
// When rep starts (2kg + zone threshold reached)
void _startHoldTimer() {
  final trainingController = ref.read(trainingModeControllerProvider.notifier);
  trainingController.startRepDataCollection();

  // ... existing hold timer logic
}

// When rep completes
Future<void> _handleRepComplete() async {
  final trainingController = ref.read(trainingModeControllerProvider.notifier);

  // Get compressed data for this rep
  final compressedBytes = await trainingController.stopRepDataCollection();

  // Save breakdown record...

  // Reset for next rep
  trainingController.resetForNextRep();
}
```

**Alternative Option B: Riverpod Provider** (if controller doesn't fit)
```dart
@riverpod
HighFrequencyDataCollectionService hfDataService(HfDataServiceRef ref) {
  return HighFrequencyDataCollectionService();
}

// Direct access in StructuredTrainingSessionPage:
final hfService = ref.read(hfDataServiceProvider);
await hfService.startCollectingForRep();
```

**Implementation Requirement**: Choose and implement one option before proceeding with save flow.

---

### **P0 - Schema Migration Requirements**

**Current Issue**: The new tables (`training_breakdown_local`, `training_session`, `training_breakdown`) do not exist in current PowerSync schema.

**Location**: `lib/models/schema.dart`

**Required Changes**:

```dart
import 'package:powersync/powersync.dart';

// Existing table names
const userProfilesTable = 'user_profiles';
const climbingMetricsTable = 'climbing_metrics';
const trainingDevicesTable = 'training_devices';
const trainingProfilesTable = 'training_profiles';
const maxPullSessionsTable = 'maxpull_sessions';
const sustainableSessionsTable = 'sustainable_sessions';

// NEW: Training session tables
const trainingBreakdownLocalTable = 'training_breakdown_local';
const trainingSessionTable = 'training_session';
const trainingBreakdownTable = 'training_breakdown';

Schema schema = const Schema([
  // ... existing tables (user_profiles, climbing_metrics, etc.) ...

  // NEW: Local-only temporary breakdown data (NOT synced to Supabase)
  Table.localOnly(trainingBreakdownLocalTable, [
    Column.integer('id'),  // SQLite AUTOINCREMENT primary key
    Column.text('session_temp_id'),
    Column.integer('set_index'),
    Column.integer('rep_index'),
    Column.integer('actual_duration_seconds'),
    Column.real('actual_max_force'),
    Column.real('actual_avg_force'),
    Column.integer('time_above_target_seconds'),
    Column.text('rep_outcome'),
    Column.text('temporal_blob_data'),
    Column.text('started_at'),
    Column.text('completed_at'),
    Column.text('created_at'),
  ], indexes: [
    Index('session_temp', [IndexedColumn('session_temp_id')]),
  ]),

  // NEW: Synced training session summary
  Table(trainingSessionTable, [
    Column.text('user_id'),
    Column.text('training_profile_snapshot'),
    Column.text('device_snapshot'),
    Column.integer('completed_sets'),
    Column.integer('completed_reps'),
    Column.integer('actual_duration_seconds'),
    Column.integer('all_reps_completed'),
    Column.text('started_at'),
    Column.text('completed_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index('user', [IndexedColumn('user_id')]),
    Index('completed', [IndexedColumn('completed_at')]),
  ]),

  // NEW: Synced training breakdown (per-rep data)
  Table(trainingBreakdownTable, [
    Column.text('session_id'),
    Column.integer('set_index'),
    Column.integer('rep_index'),
    Column.integer('actual_duration_seconds'),
    Column.real('actual_max_force'),
    Column.real('actual_avg_force'),
    Column.integer('time_above_target_seconds'),
    Column.text('rep_outcome'),
    Column.text('temporal_blob_data'),
    Column.text('started_at'),
    Column.text('completed_at'),
    Column.text('created_at'),
  ], indexes: [
    Index('session', [IndexedColumn('session_id')]),
    Index('set_rep', [IndexedColumn('session_id'), IndexedColumn('set_index'), IndexedColumn('rep_index')]),
  ]),
]);
```

**Migration Steps**:

1. **Update schema.dart** with the code above
2. **Development Reset** (clears all local data):
   ```dart
   // In development only - DO NOT run in production
   await resetDatabase();
   ```
3. **Test PowerSync Schema Creation**:
   - Launch app after schema update
   - Check PowerSync logs for table creation
   - Verify tables exist in local SQLite database
4. **Verify Supabase Sync**:
   - Ensure Supabase has corresponding tables with same schema
   - Test sync rule configurations allow user data access

**⚠️ WARNING**: `resetDatabase()` deletes ALL local data. Only use during development. Implement proper migration strategy for production.

---

### **P0 - Session Start Timestamp Field Missing**

**Current Issue**: `TrainingSessionStateEntity` only tracks `repStartTime` which resets on every rep. Need separate `sessionStartTime` for `training_session.started_at`.

**Location**: `lib/features/train/domain/entities/training_session_state_entity.dart`

**Required Changes**:

```dart
@freezed
class TrainingSessionStateEntity with _$TrainingSessionStateEntity {
  const TrainingSessionStateEntity._();

  const factory TrainingSessionStateEntity({
    required String profileId,
    required List<RepetitionEntity> repetitions,
    @Default(0) int currentRepIndex,
    @Default(false) bool isActive,
    @Default(false) bool isCompleted,
    @Default(false) bool isInHoldPhase,
    @Default(false) bool isShowingDown,
    @Default(false) bool isFailedDown,
    @Default(false) bool isInRestPhase,
    @Default(false) bool shouldShowInitialPull,
    @Default(0) int remainingHoldTime,
    @Default(0) int remainingRestTime,
    DateTime? sessionStartTime,  // ✅ NEW: Set once when session starts
    DateTime? repStartTime,       // Existing: Reset per rep
    @Default(false) bool skipRepTriggered,
  }) = _TrainingSessionStateEntity;

  // ... existing methods
}
```

**Update TrainingSessionController**:

```dart
@riverpod
class TrainingSessionController extends _$TrainingSessionController {
  // ... existing code ...

  /// Start training session
  void startTraining() {
    state = state.copyWith(
      isActive: true,
      currentRepIndex: 0,
      sessionStartTime: DateTime.now(),  // ✅ NEW: Capture session start
      repStartTime: DateTime.now(),
      shouldShowInitialPull: true,
    );
  }

  /// Complete current repetition and move to next
  void completeCurrentRep() {
    final nextIndex = state.currentRepIndex + 1;

    if (nextIndex >= state.repetitions.length) {
      // Training completed
      state = state.copyWith(
        isCompleted: true,
        isActive: false,
      );
    } else {
      // Move to next rep
      state = state.copyWith(
        currentRepIndex: nextIndex,
        repStartTime: DateTime.now(),  // Reset per-rep timer
        // sessionStartTime NOT reset - preserves original start time
        shouldShowInitialPull: true,
        isInHoldPhase: false,
        isShowingDown: false,
        isFailedDown: false,
        isInRestPhase: false,
        remainingHoldTime: 0,
        remainingRestTime: 0,
      );
    }
  }

  // ... rest of existing code
}
```

**Usage When Saving Session**:
```dart
await db.insert('training_session', {
  'started_at': sessionState.sessionStartTime!.toIso8601String(),  // ✅ When first rep actually started (user reached 2kg+zone)
  'completed_at': DateTime.now().toIso8601String(),                 // When last rep completed (user saved session)
  // ...
});
```

**IMPORTANT CLARIFICATION**:
- `sessionStartTime` is set when `startTraining()` is called (page load)
- BUT the first work rep's `started_at` timestamp is when user ACTUALLY reaches 2kg+zone
- For accurate training duration, consider using first breakdown record's `started_at` instead
- Current design: `session.started_at` = page load time (includes prep time before first pull)
- Alternative design: Query first breakdown record for true training start time

---

### **P0 - Skip Button Must Save as Failed Rep**

**Current Issue**: Skip button just moves to next rep without saving any breakdown record.

**Location**: `lib/features/train/presentation/pages/structured_training_session_page.dart:436-462`

**Current Code (WRONG)**:
```dart
void _handleSkip() {
  // ... cancel timers ...

  if (sessionState.isInRestPhase) {
    _moveToNextRep();  // OK - no record for rest
  } else {
    // ❌ WRONG: Just moves to next rep, no record saved
    _moveToNextRep();
  }
}
```

**Required Fix**:
```dart
void _handleSkip() {
  _animationService.cancelAllTimers();
  _isInGracePeriod = false;

  ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
     .resetSkipFlag();

  final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));

  if (sessionState.isInRestPhase) {
    // Skip rest - just move to next rep (no record needed)
    ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
       .stopRestPhase();
    _moveToNextRep();
  } else {
    // ✅ CORRECT: Check if rep started before saving
    if (sessionState.repStartTime != null) {
      // Rep started - save as failed (same as grace period timeout)
      _handleRepComplete(isFailed: true);
    } else {
      // Rep never started - just move to next rep (no record)
      _moveToNextRep();
    }
  }
}
```

**Why This Fix Works**:
- Skip after rep starts → saves with `failed_low_force` outcome
- Skip before rep starts → no record (user never attempted)
- Consistent with grace period behavior (both are failures)
- Preserves partial force data for analysis
- `repStartTime != null` indicates user reached 2kg+zone (rep officially started)

**Design Decision**: Skip = Failed (user-initiated failure vs automatic grace period failure)

---

## 🏗️ Table Architecture

| Table | Sync | Purpose |
|-------|------|---------|
| `training_breakdown_local` | ❌ Not synced | Holds in-progress per-rep data for current session only. **WORK REPS ONLY** (no rest). Cleared after save/discard. |
| `training_session` | ✅ Synced | Stores completed session summary with profile/device snapshots. |
| `training_breakdown` | ✅ Synced | Stores detailed rep-by-rep performance data. **WORK REPS ONLY** (no rest). |

---

## 🔄 PowerSync Behavior & Sync Flow

### Overview

PowerSync provides **local-first SQLite database** with **selective sync to Supabase**. This architecture uses PowerSync's ability to have **both synced and local-only tables** in the same database.

### Table Types

#### **Local-Only Table** (training_breakdown_local)
```dart
// PowerSync Schema Definition
const schema = Schema([
  // Local-only table (NEVER syncs to Supabase)
  Table.localOnly('training_breakdown_local', [
    Column.text('session_temp_id'),
    Column.integer('set_index'),
    Column.integer('rep_index'),
    Column.integer('actual_duration_seconds'),
    Column.real('actual_max_force'),
    Column.real('actual_avg_force'),
    Column.integer('time_above_target_seconds'),
    Column.text('rep_outcome'),
    Column.text('temporal_blob_data'),
    Column.text('started_at'),
    Column.text('completed_at'),
    Column.text('created_at'),
  ]),
]);
```

**Characteristics:**
- ✅ Exists ONLY in local SQLite database
- ❌ Never uploaded to Supabase (using `Table.localOnly()` API)
- ✅ Survives app restarts (SQLite persistence)
- ✅ Can be queried like normal tables
- ✅ Fast writes (no sync overhead - not in upload queue)
- ⚠️ Data lost if user uninstalls app (no cloud backup)

**PowerSync API Reference:**
- Uses `Table.localOnly()` constructor (not regular `Table()`)
- Designed for temporary data before sync decision
- Perfect for our use case: training data before user saves

#### **Synced Tables** (training_session, training_breakdown)
```dart
// PowerSync Schema Definition - Complete Schema with All Tables
const schema = Schema([
  // Local-only table (temporary training data)
  Table.localOnly('training_breakdown_local', [
    Column.text('session_temp_id'),
    Column.integer('set_index'),
    Column.integer('rep_index'),
    Column.integer('actual_duration_seconds'),
    Column.real('actual_max_force'),
    Column.real('actual_avg_force'),
    Column.integer('time_above_target_seconds'),
    Column.text('rep_outcome'),
    Column.text('temporal_blob_data'),
    Column.text('started_at'),
    Column.text('completed_at'),
    Column.text('created_at'),
  ]),

  // Synced table - session summary
  Table('training_session', [
    Column.text('id'),
    Column.text('user_id'),
    Column.text('training_profile_snapshot'),
    Column.text('device_snapshot'),
    Column.integer('completed_sets'),
    Column.integer('completed_reps'),
    Column.integer('actual_duration_seconds'),
    Column.integer('all_reps_completed'),
    Column.text('started_at'),
    Column.text('completed_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index('user', [IndexedColumn('user_id')]),
    Index('completed', [IndexedColumn('completed_at')]),
  ]),

  // Synced table - per-rep breakdown
  Table('training_breakdown', [
    Column.text('id'),
    Column.text('session_id'),
    Column.integer('set_index'),
    Column.integer('rep_index'),
    Column.integer('actual_duration_seconds'),
    Column.real('actual_max_force'),
    Column.real('actual_avg_force'),
    Column.integer('time_above_target_seconds'),
    Column.text('rep_outcome'),
    Column.text('temporal_blob_data'),
    Column.text('started_at'),
    Column.text('completed_at'),
    Column.text('created_at'),
  ], indexes: [
    Index('session', [IndexedColumn('session_id')]),
    Index('set_rep', [IndexedColumn('session_id'), IndexedColumn('set_index'), IndexedColumn('rep_index')]),
  ]),
]);
```

**Characteristics:**
- ✅ Exists in local SQLite database
- ✅ Automatically synced to Supabase (when sync active)
- ✅ Survives app uninstall (cloud backup)
- ✅ Can be queried like normal tables
- ⚠️ Slower writes (sync queue overhead)
- ✅ Bi-directional sync (cloud → local, local → cloud)

---

### Sync State Management

**RECOMMENDATION: Keep PowerSync Active (Don't Pause)**

The local-only table (`training_breakdown_local`) **NEVER syncs** regardless of PowerSync state because it's marked `localOnly: true` in the schema. Therefore, **pausing PowerSync is unnecessary** for this architecture.

**Why keep PowerSync active:**
1. ✅ **Simpler code** - No pause/resume management needed
2. ✅ **Fewer bugs** - Can't forget to resume sync
3. ✅ **Automatic upload** - PowerSync handles sync timing when transaction commits
4. ✅ **No performance impact** - Local-only writes are instant regardless of sync state

**What happens with PowerSync active:**

```dart
// During training (PowerSync active)
await db.insert('training_breakdown_local', {...});
// ✅ Instant write (~5-10ms)
// ❌ No sync triggered (localOnly: true table)

// When user saves (PowerSync active)
await db.transaction(() async {
  await db.insert('training_session', {...});
  await db.execute('INSERT INTO training_breakdown SELECT...');
  await db.delete('training_breakdown_local', ...);
});
// ✅ Transaction commits
// ✅ PowerSync detects new rows in synced tables
// ✅ PowerSync automatically queues and uploads
```

**When to consider pausing PowerSync (edge cases only):**
- Measured battery drain from background sync during training
- Need to prevent OTHER pending data from syncing during training
- Specific performance issues with sync during 60Hz data collection

**For this architecture:** PowerSync pause/resume is **not required**.

---

### Complete Sync Flow Timeline

#### **🎬 Phase 1: Training Session Starts**

```dart
// IMPORTANT: Training mode is already started in training_page.dart BEFORE navigation
// Location: lib/features/train/presentation/pages/training_page.dart:263-266
await trainingController.initializeWithDevice(connectedDevice.id);
await trainingController.startTrainingMode(
  connectedDevice.id,
  trainingType: 'structured_training',
);

// Then user navigates to StructuredTrainingSessionPage
// Location: lib/features/train/presentation/pages/structured_training_session_page.dart:62-96
void initState() {
  super.initState();
  WidgetsBinding.instance.addObserver(this);

  // Training mode already started - just start session controller
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _startTrainingSession();
  });
}

void _startTrainingSession() {
  // 1. Initialize session controller with profile data
  ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
     .initialize(widget.profile);

  // 2. Start training session (sets isActive, repStartTime, sessionStartTime)
  ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
     .startTraining();

  // NOTE: PowerSync remains active throughout training
  // Local-only table writes are instant regardless of sync state
}
```

**Database State:**
- `training_breakdown_local` = empty
- PowerSync status = ACTIVE ✅ (running in background, but ignores local-only table)

---

#### **🏋️ Phase 2: User Completes Reps (Live Training)**

**Rep 1 Completes (Success):**
```dart
// When user completes rep
void _handleRepComplete() {
  // Calculate metrics...

  // Write to LOCAL-ONLY table
  await db.insert('training_breakdown_local', {
    'session_temp_id': tempSessionId,  // Groups all reps
    'set_index': 0,
    'rep_index': 0,
    'actual_duration_seconds': 12,
    'actual_max_force': 36.8,
    'actual_avg_force': 35.2,
    'time_above_target_seconds': 12,
    'rep_outcome': 'success',
    'temporal_blob_data': base64Blob,
    'started_at': '2025-01-15T10:00:01',
    'completed_at': '2025-01-15T10:00:13',
    'created_at': '2025-01-15T10:00:13',
  });

  // NO SYNC TRIGGERED ❌
  // Local-only table NEVER syncs (marked localOnly: true)
  // Write is instant (~5-10ms)
  // PowerSync ignores this table completely
}
```

**Database State:**
```
training_breakdown_local:
  Row 1: session_temp_id=abc-123, set_index=0, rep_index=0, outcome='success'

PowerSync status: ACTIVE ✅ (but ignores local-only table)
Supabase: (no data yet - local-only table never syncs)
```

**Rep 2 Completes (Failed):**
```dart
await db.insert('training_breakdown_local', {
  'session_temp_id': tempSessionId,
  'set_index': 0,
  'rep_index': 2,
  // ... metrics
  'rep_outcome': 'failed_low_force',
});

// STILL NO SYNC ❌
// Local-only table never syncs
```

**Database State:**
```
training_breakdown_local:
  Row 1: session_temp_id=abc-123, set_index=0, rep_index=0, outcome='success'
  Row 2: session_temp_id=abc-123, set_index=0, rep_index=2, outcome='failed_low_force'

PowerSync status: ACTIVE ✅ (ignores local-only table)
Supabase: (no data yet - local-only table never syncs)
```

**User Completes 15 Work Reps Total...**

**Database State:**
```
training_breakdown_local:
  Row 1-15: session_temp_id=abc-123, various set/rep indices, various outcomes

PowerSync status: ACTIVE ✅ (ignores local-only table)
Supabase: (no data yet - local-only table never syncs)
```

---

#### **💾 Phase 3: User Saves Session**

```dart
// User taps "Save" button on TrainingSessionSavePage
Future<void> _saveSession() async {
  await db.transaction(() async {
    // 1. Generate permanent session ID
    final sessionId = const Uuid().v4();

    // 2. Create training_session record (SYNCED TABLE)
    await db.insert('training_session', {
      'id': sessionId,
      'user_id': userId,
      'training_profile_snapshot': jsonEncode(profile.toJson()),
      'device_snapshot': jsonEncode(deviceSnapshot),
      'completed_sets': 3,
      'completed_reps': 15,
      'actual_duration_seconds': 480,
      'all_reps_completed': false,
      'started_at': startedAt.toIso8601String(),
      'completed_at': lastRepCompletedTime.toIso8601String(),
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    // 3. Copy from local → synced breakdown table (with proper UUIDs)
    // ⚠️ NOTE: Cannot use SQL randomblob() for UUIDs - generates wrong format
    // Must use Flutter Uuid().v4() for proper UUID generation
    final localRecords = await db.query('training_breakdown_local',
      where: 'session_temp_id = ?',
      whereArgs: [tempSessionId],
    );

    for (final record in localRecords) {
      await db.insert('training_breakdown', {
        'id': const Uuid().v4(),  // ✅ Proper UUID format with dashes
        'session_id': sessionId,
        'set_index': record['set_index'],
        'rep_index': record['rep_index'],
        'actual_duration_seconds': record['actual_duration_seconds'],
        'actual_max_force': record['actual_max_force'],
        'actual_avg_force': record['actual_avg_force'],
        'time_above_target_seconds': record['time_above_target_seconds'],
        'rep_outcome': record['rep_outcome'],
        'temporal_blob_data': record['temporal_blob_data'],
        'started_at': record['started_at'],
        'completed_at': record['completed_at'],
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    // 4. Clear local-only table
    await db.delete(
      'training_breakdown_local',
      where: 'session_temp_id = ?',
      whereArgs: [tempSessionId],
    );
  }); // ← Transaction commits here

  // 5. Clear SharedPreferences metadata
  await TrainingSessionPersistence().clearActiveSession();

  // 6. PowerSync automatically detects new rows and uploads
  // No need to manually trigger sync - happens in background
}
```

**What Happens Inside Transaction:**

**Step 2 - Insert training_session:**
```
Local SQLite:
  training_session:
    id=session-123, user_id=user-456, completed_reps=15, ...

PowerSync: ACTIVE ✅ (transaction not committed yet, no upload yet)
Supabase: (no data yet)
```

**Step 3 - Bulk copy to training_breakdown:**
```sql
-- This single SQL statement creates 15 rows
INSERT INTO training_breakdown (id, session_id, ...)
SELECT lower(hex(randomblob(16))), 'session-123', ...
FROM training_breakdown_local
WHERE session_temp_id = 'abc-123';

-- Result: 15 INSERT operations in one statement
```

```
Local SQLite:
  training_session: 1 row (session-123)
  training_breakdown: 15 rows (all linked to session-123)
  training_breakdown_local: 15 rows (still there)

PowerSync: ACTIVE ✅ (transaction not committed yet, no upload yet)
Supabase: (no data yet)
```

**Step 4 - Clear local table:**
```dart
await db.delete(
  'training_breakdown_local',
  where: 'session_temp_id = ?',
  whereArgs: ['abc-123'],
);
```

```
Local SQLite:
  training_session: 1 row (session-123)
  training_breakdown: 15 rows (all linked to session-123)
  training_breakdown_local: 0 rows ✅ (cleared)

PowerSync: ACTIVE ✅ (transaction not committed yet, no upload yet)
Supabase: (no data yet)
```

**Transaction Commits ✅**

At this point:
- All data is in local SQLite synced tables
- PowerSync detects the new rows (1 session + 15 breakdowns)
- Upload begins automatically in background

---

#### **☁️ Phase 4: PowerSync Auto-Upload**

**PowerSync Behavior (Automatic):**
```
PowerSync detects:
  - training_session: 1 new row (needs upload)
  - training_breakdown: 15 new rows (need upload)

PowerSync upload queue:
  1. Upload training_session row
  2. Upload 15 training_breakdown rows (may be batched)

Upload process:
  - PowerSync → Supabase (via write checkpoint system)
  - Automatic retry on network failure
  - Queued until successful
```

**Timeline:**
```
T=0s:  Transaction commits
T=0s:  PowerSync detects new rows
T=1s:  PowerSync starts upload (automatic)
T=2s:  training_session uploaded to Supabase ✅
T=3s:  training_breakdown rows 1-5 uploaded ✅
T=4s:  training_breakdown rows 6-10 uploaded ✅
T=5s:  training_breakdown rows 11-15 uploaded ✅
T=6s:  Upload complete, all data in Supabase ✅
```

**Final State:**
```
Local SQLite:
  training_session: 1 row (session-123)
  training_breakdown: 15 rows
  training_breakdown_local: 0 rows

Supabase (Cloud):
  training_session: 1 row (session-123) ✅
  training_breakdown: 15 rows ✅

PowerSync status: ACTIVE ✅ (automatically uploaded)
```

---

#### **🗑️ Alternative: User Discards Session**

```dart
// User taps "Discard" button
Future<void> _discardSession() async {
  // 1. Delete all local data
  await db.delete(
    'training_breakdown_local',
    where: 'session_temp_id = ?',
    whereArgs: [tempSessionId],
  );

  // 2. Clear SharedPreferences metadata
  await TrainingSessionPersistence().clearActiveSession();

  // 3. Done - no synced tables were written to
  // PowerSync has nothing to upload
}
```

**Final State:**
```
Local SQLite:
  training_breakdown_local: 0 rows (deleted)
  training_session: 0 rows (never created)
  training_breakdown: 0 rows (never created)

Supabase: (no data)

PowerSync status: ACTIVE ✅ (no new data to upload)
```

**Result:** Zero trace of discarded session, all data gone.

---

### 🔍 Why This Architecture Works

#### **1. Performance During Training**
```
Rep completes → Write to local-only table → Instant (5-10ms)
NO sync overhead, NO network calls, NO delays
```

#### **2. Atomic Save Operation**
```
Transaction ensures:
  - EITHER all data saved (session + all breakdowns)
  - OR nothing saved (transaction rollback)

No partial sessions in Supabase
```

#### **3. Offline Support**
```
User trains → All data in local SQLite
User goes offline → Can still save session
User comes online later → PowerSync auto-uploads
```

#### **4. Data Integrity**
```
local table cleared INSIDE transaction
  → If transaction fails, local data preserved
  → User can retry save

local table cleared AFTER synced table populated
  → Data copied before deletion
  → No data loss window
```

#### **5. Sync Reliability**
```
PowerSync handles:
  - Automatic retry on network failure
  - Conflict resolution (timestamp-based)
  - Queue management (FIFO)
  - Exponential backoff

Developer doesn't handle network errors
```

---

### 📊 Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    TRAINING SESSION                          │
│                   (PowerSync ACTIVE)                         │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
          ┌─────────────────────────┐
          │  Rep 1 completes        │
          │  INSERT INTO            │
          │  training_breakdown_    │
          │  local                  │
          └────────┬────────────────┘
                   │
                   ▼
          ┌─────────────────────────┐
          │  Rep 2 completes        │
          │  INSERT INTO            │
          │  training_breakdown_    │
          │  local                  │
          └────────┬────────────────┘
                   │
                  ...
                   │
                   ▼
          ┌─────────────────────────┐
          │  Rep 15 completes       │
          │  INSERT INTO            │
          │  training_breakdown_    │
          │  local                  │
          └────────┬────────────────┘
                   │
                   ▼
┌──────────────────────────────────────────────────────────────┐
│              USER DECISION: SAVE OR DISCARD?                 │
└───────┬──────────────────────────────────────────┬───────────┘
        │                                          │
        ▼ SAVE                                     ▼ DISCARD
┌─────────────────────┐                  ┌─────────────────────┐
│ BEGIN TRANSACTION   │                  │ DELETE FROM         │
│                     │                  │ training_breakdown_ │
│ INSERT INTO         │                  │ local               │
│ training_session    │                  │                     │
│                     │                  │ clearActiveSession  │
│ INSERT INTO         │                  │                     │
│ training_breakdown  │                  │ (Done - no sync)    │
│ (bulk copy)         │                  └─────────────────────┘
│                     │
│ DELETE FROM         │
│ training_breakdown_ │
│ local               │
│                     │
│ COMMIT TRANSACTION  │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│ clearActiveSession  │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│ resumeSync()        │
└──────┬──────────────┘
       │
       ▼
┌──────────────────────────────────────┐
│      POWERSYNC UPLOAD PROCESS        │
│                                      │
│  1. Detect new rows in synced tables│
│  2. Queue for upload                │
│  3. Upload to Supabase              │
│  4. Retry on failure                │
│  5. Mark as synced when complete    │
└──────┬───────────────────────────────┘
       │
       ▼
┌─────────────────────┐
│  SUPABASE (CLOUD)   │
│                     │
│  training_session   │
│  training_breakdown │
│                     │
│  ✅ Data persisted  │
└─────────────────────┘
```

---

### 🚨 Critical Implementation Notes

#### **1. PowerSync Should Remain Active**
```dart
// No need to pause PowerSync during training
// Local-only table writes are instant regardless of sync state
// PowerSync automatically uploads synced tables after transaction commits

// Only pause if you have specific performance/battery concerns
```

#### **2. Transaction is CRITICAL**
```dart
// ❌ WRONG: No transaction
await db.insert('training_session', ...);
await db.execute('INSERT INTO training_breakdown SELECT...');
await db.delete('training_breakdown_local', ...);
// If app crashes between operations → partial data

// ✅ CORRECT: Transaction
await db.transaction(() async {
  await db.insert('training_session', ...);
  await db.execute('INSERT INTO training_breakdown SELECT...');
  await db.delete('training_breakdown_local', ...);
});
// Either all succeed or none (atomic)
```

#### **3. Clear Local Table INSIDE Transaction**
```dart
// ✅ CORRECT: Delete inside transaction
await db.transaction(() async {
  await db.insert('training_session', ...);
  await db.execute('INSERT INTO training_breakdown SELECT...');
  await db.delete('training_breakdown_local', ...); // ← INSIDE
});

// ❌ WRONG: Delete outside transaction
await db.transaction(() async {
  await db.insert('training_session', ...);
  await db.execute('INSERT INTO training_breakdown SELECT...');
});
await db.delete('training_breakdown_local', ...); // ← OUTSIDE
// If transaction fails, local data deleted anyway!
```

#### **4. SharedPreferences Must Be Cleared After Save/Discard**
```dart
// After save
await db.transaction(() async { ... });
await TrainingSessionPersistence().clearActiveSession(); // ✅
// PowerSync automatically uploads (no manual trigger needed)

// After discard
await db.delete('training_breakdown_local', ...);
await TrainingSessionPersistence().clearActiveSession(); // ✅
```

---

## 📊 Table Schemas

### `training_session` (Synced)

```sql
CREATE TABLE training_session (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,

  -- Immutable historical snapshots
  training_profile_snapshot TEXT NOT NULL, -- Full TrainingProfileEntity JSON
  device_snapshot TEXT,                    -- Device info at session time

  -- Actual session completion data
  completed_sets INTEGER NOT NULL,         -- How many sets user actually finished
  completed_reps INTEGER NOT NULL,         -- How many reps user actually completed (work only)
  actual_duration_seconds INTEGER NOT NULL, -- Real elapsed time including rest periods
  all_reps_completed BOOLEAN NOT NULL,     -- true = completed every rep, false = stopped early or skipped

  -- Timestamps
  started_at TEXT NOT NULL,    -- When session began (first rep started)
  completed_at TEXT NOT NULL,  -- When last rep completed
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,

  INDEX idx_user (user_id),
  INDEX idx_completed (completed_at),
  INDEX idx_all_completed (all_reps_completed)
);
```

**Key Design Decisions:**

- **`training_profile_snapshot`** - Full JSON snapshot prevents data loss if user deletes profile
- **`device_snapshot`** - Preserves device info if user deletes/modifies device
- **`completed_*` fields** - Track actual completion (user may stop early)
- **`actual_duration_seconds`** - Total session elapsed time = `completed_at - started_at` (includes all work reps, rest periods, and any pauses)
- **`started_at`** - Timestamp when first rep started (user reached 2kg+zone on first work rep)
- **`completed_at`** - Timestamp when last rep completed (user dropped below 2kg on final work rep)
- **`all_reps_completed`** - Boolean flag: true if every rep in profile completed, false if stopped early or skipped any

### `training_breakdown` (Synced)

```sql
CREATE TABLE training_breakdown (
  id TEXT PRIMARY KEY,
  session_id TEXT NOT NULL REFERENCES training_session(id) ON DELETE CASCADE,

  -- Rep identification (lookup keys into profile snapshot)
  set_index INTEGER NOT NULL,  -- Outer array index in sets_json (includes rest in count)
  rep_index INTEGER NOT NULL,  -- Inner array index in sets_json (includes rest in count, stores work reps only)

  -- Actual performance data (WORK REPS ONLY - no rest reps stored)
  actual_duration_seconds INTEGER NOT NULL,     -- How long they held
  actual_max_force REAL NOT NULL,               -- Peak kg achieved
  actual_avg_force REAL NOT NULL,               -- Average force during active portion
  time_above_target_seconds INTEGER NOT NULL,   -- Time >= lower bound
  rep_outcome TEXT NOT NULL,                    -- 'success', 'failed_low_force', 'skipped'

  -- Detailed time-series data
  temporal_blob_data TEXT NOT NULL,  -- Base64(Zstd(RLE+Delta)) - always collected for work reps

  -- Timestamps
  started_at TEXT NOT NULL,     -- When user reached 2kg threshold
  completed_at TEXT NOT NULL,   -- When user dropped below 2kg
  created_at TEXT NOT NULL,

  INDEX idx_session (session_id),
  INDEX idx_set_rep (session_id, set_index, rep_index),
  INDEX idx_outcome (session_id, rep_outcome)
);
```

**Key Design Decisions:**

- **WORK REPS ONLY** - Rest reps (type=2) are NOT stored in this table. Rest info is in profile snapshot.
- **Indices include rest reps** - `rep_index` counts ALL reps in array (e.g., rep_index=2 might be 3rd item, skipping rest at index 1)
- **No planned parameters stored** - All planned data is in `training_profile_snapshot`, accessible via `set_index` and `rep_index`
- **`time_above_target_seconds`** - Tracks time >= lower bound (not strict zone), based on actual logic in `structured_training_session_page.dart:198-199`
- **`rep_outcome` enum** - `'success'`, `'failed_low_force'`, `'skipped'` (only if skipped AFTER reaching 2kg threshold)
- **`temporal_blob_data`** - Same compression as max pull sessions (Base64+Zstd+RLE+Delta)
- **All fields NOT NULL** - Work reps always have force data and timestamps
- **`started_at`** - Timestamp when user reached 2kg threshold (rep officially starts)
- **`completed_at`** - Timestamp when user dropped below 2kg (rep officially ends)

### `training_breakdown_local` (NOT Synced)

```sql
CREATE TABLE training_breakdown_local (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_temp_id TEXT NOT NULL,  -- Temporary session grouping ID

  -- Same fields as training_breakdown (WORK REPS ONLY)
  set_index INTEGER NOT NULL,
  rep_index INTEGER NOT NULL,
  actual_duration_seconds INTEGER NOT NULL,
  actual_max_force REAL NOT NULL,
  actual_avg_force REAL NOT NULL,
  time_above_target_seconds INTEGER NOT NULL,
  rep_outcome TEXT NOT NULL,
  temporal_blob_data TEXT NOT NULL,
  started_at TEXT NOT NULL,
  completed_at TEXT NOT NULL,
  created_at TEXT NOT NULL,

  INDEX idx_session_temp (session_temp_id)
);
```

**Key Design Decisions:**

- **WORK REPS ONLY** - Rest reps are NOT stored (same as synced table)
- **`session_temp_id`** - Groups reps before user saves (allows multiple offline sessions)
- **Same structure as synced** - Makes copy operation trivial
- **Cleared after save/discard** - Keeps database light

---

## 🔄 Data Flow

### 1️⃣ Session Initialization

```dart
// In StructuredTrainingSessionPage.initState()
void initState() {
  super.initState();

  // 1. Generate temporary session ID
  tempSessionId = const Uuid().v4();

  // 2. Start training session
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _startTrainingSession();
  });
}

void _startTrainingSession() {
  // Initialize session controller with profile data
  ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
     .initialize(widget.profile);

  // Start training session (captures sessionStartTime)
  ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
     .startTraining();
}
```

---

### 2️⃣ Rep Start - Data Collection Begins

```dart
// When user enters target zone (2kg + zone threshold)
// Location: structured_training_session_page.dart _updateTrainingLogic()
void _updateTrainingLogic() {
  final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));
  final trainingState = ref.read(trainingModeControllerProvider);
  final currentValue = trainingState.currentSession?.currentValue ?? 0.0;

  // Check if entered target zone during PULL state
  final isInTargetZone = _isCurrentValueInTargetZone();
  if (currentValue >= 2.0 &&
      isInTargetZone &&
      sessionState.shouldShowInitialPull) {
    // MARK: Rep officially starts here
    ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
       .resetInitialPullFlag();

    _startHoldTimer();
  }
}

void _startHoldTimer() {
  final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));
  final currentRep = sessionState.currentRepetition;

  if (currentRep == null) return;

  // ✅ START HF DATA COLLECTION FOR THIS REP
  final trainingController = ref.read(trainingModeControllerProvider.notifier);
  trainingController.startRepDataCollection();

  final duration = currentRep.durationSeconds;

  // Start hold phase in state
  ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
     .startHoldPhase(duration);

  // Start animation timer
  _animationService.startHoldTimer(
    duration: duration,
    vsync: this,
    onTimerComplete: () {
      if (_pausedRepIndex == null) {
        _showDownState();
      }
    },
    onTimerTick: (tick) { /* ... */ },
    isInTargetZone: _isCurrentValueInTargetZone,
  );
}
```

---

### 3️⃣ Rep Completion - Save Breakdown Record

**CRITICAL**: This is the complete implementation with all fixes applied.

```dart
import 'dart:convert';  // For base64Encode

// When user drops below 2kg after DOWN state
// Location: structured_training_session_page.dart
void _handleRepComplete({required bool isFailed}) async {
  final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));
  final currentRep = sessionState.currentRepetition;

  // ✅ CRITICAL: Skip if rest rep (no database record)
  if (currentRep == null || currentRep.type == RepetitionType.rest) {
    debugPrint('⏭️ [StructuredTraining] Rest rep - no breakdown record');
    ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
       .hideDownState();
    _moveToNextRep();
    return;
  }

  // ✅ CRITICAL: Calculate set/rep indices BEFORE incrementing currentRepIndex
  final (setIndex, repIndex) = _calculateSetAndRepIndices(
    sessionState.currentRepIndex,
    widget.profile,
  );

  debugPrint('✅ [RepComplete] Saving breakdown: set=$setIndex, rep=$repIndex');

  // ✅ CRITICAL: Stop HF data collection and get compressed blob
  final trainingController = ref.read(trainingModeControllerProvider.notifier);
  final compressedBytes = await trainingController.stopRepDataCollection();

  if (compressedBytes == null) {
    debugPrint('❌ [RepComplete] No HF data collected - skipping save');
    _moveToNextRep();
    return;
  }

  // ✅ CRITICAL: Convert to Base64 string for TEXT column
  final base64Blob = base64Encode(compressedBytes);

  // Calculate rep metrics from collected data
  final repDuration = DateTime.now().difference(sessionState.repStartTime!).inSeconds;

  // TODO: Calculate max/avg force and time in zone from HF data
  // For now using placeholder values - implement actual calculation
  final maxForce = 36.8;  // TODO: Get from HF data analysis
  final avgForce = 35.2;  // TODO: Get from HF data analysis
  final timeInZone = repDuration;  // TODO: Calculate from zone tracking

  // ✅ Save to training_breakdown_local
  try {
    await db.insert('training_breakdown_local', {
      'session_temp_id': tempSessionId,
      'set_index': setIndex,
      'rep_index': repIndex,
      'actual_duration_seconds': repDuration,
      'actual_max_force': maxForce,
      'actual_avg_force': avgForce,
      'time_above_target_seconds': timeInZone,
      'rep_outcome': isFailed ? 'failed_low_force' : 'success',
      'temporal_blob_data': base64Blob,
      'started_at': sessionState.repStartTime!.toIso8601String(),
      'completed_at': DateTime.now().toIso8601String(),
      'created_at': DateTime.now().toIso8601String(),
    });

    debugPrint('✅ [RepComplete] Breakdown saved successfully');
  } catch (e) {
    debugPrint('❌ [RepComplete] Failed to save breakdown: $e');
  }

  // ✅ Reset HF service for next rep
  trainingController.resetForNextRep();

  // Hide DOWN state
  ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
     .hideDownState();

  // Hide success gradient
  Future(() {
    if (mounted) {
      ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
    }
  });

  // NOW progress to next rep (increments currentRepIndex)
  _moveToNextRep();
}

// ✅ Helper: Map flat currentRepIndex to (set_index, rep_index)
(int, int) _calculateSetAndRepIndices(int flatIndex, TrainingProfileEntity profile) {
  int remaining = flatIndex;

  for (var setIdx = 0; setIdx < profile.sets.length; setIdx++) {
    final set = profile.sets[setIdx];
    if (remaining < set.repetitions.length) {
      return (setIdx, remaining);  // Found the set and rep
    }
    remaining -= set.repetitions.length;
  }

  throw StateError('Invalid rep index: $flatIndex exceeds total reps');
}
```

**Important:**
- Only work reps (left/right) create records
- Rest reps are timed but NOT stored in database
- Set/rep indices calculated before incrementing currentRepIndex
- HF data collected per-rep, not per-session
- Base64 encoding applied to binary blob data

### 4️⃣ User Discards Session

```dart
// Delete all local data
await db.delete(
  'training_breakdown_local',
  where: 'session_temp_id = ?',
  whereArgs: [tempSessionId],
);

// No training_session record created
// User abandons training = just clear local data, no sync
```

---

### 5️⃣ User Saves Session

**Complete implementation with all field calculations:**

```dart
import 'dart:convert';
import 'package:uuid/uuid.dart';

Future<void> _saveSession() async {
  final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));

  // ✅ Calculate session summary fields

  // 1. Count completed work reps (from breakdown records - most accurate)
  final completedReps = await db.query('training_breakdown_local',
    where: 'session_temp_id = ?',
    whereArgs: [tempSessionId],
  ).then((rows) => rows.length);

  // 2. Calculate completed sets (only fully completed sets)
  final completedSets = _calculateCompletedSets(widget.profile, sessionState.currentRepIndex);

  // 3. Calculate session duration (from first rep start to last rep end)
  final sessionDuration = DateTime.now().difference(sessionState.sessionStartTime!).inSeconds;

  // 4. Check if all reps completed (reached end of profile)
  final allRepsCompleted = sessionState.currentRepIndex >= sessionState.repetitions.length;

  // 5. Get device snapshot
  final deviceState = ref.read(deviceControllerProvider);
  final device = deviceState.connectedDevices.isNotEmpty
      ? deviceState.connectedDevices.first
      : null;
  final deviceSnapshot = device != null ? {
    'device_id': device.id,
    'device_name': device.name,
    'device_size_mm': device.size,
    'device_color_hex': device.color,
  } : null;

  // 6. Start atomic transaction
  await db.transaction(() async {
    // Generate permanent session ID
    final sessionId = const Uuid().v4();

    // Insert training_session record
    await db.insert('training_session', {
      'id': sessionId,
      'user_id': getUserId(),
      'training_profile_snapshot': jsonEncode(widget.profile.toJson()),
      'device_snapshot': deviceSnapshot != null ? jsonEncode(deviceSnapshot) : null,
      'completed_sets': completedSets,
      'completed_reps': completedReps,
      'actual_duration_seconds': sessionDuration,
      'all_reps_completed': allRepsCompleted ? 1 : 0,  // INTEGER boolean
      'started_at': sessionState.sessionStartTime!.toIso8601String(),
      'completed_at': DateTime.now().toIso8601String(),
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    // ✅ CRITICAL FIX: Use Flutter UUID generation, NOT SQL randomblob()
    // Query local records first
    final localRecords = await db.query('training_breakdown_local',
      where: 'session_temp_id = ?',
      whereArgs: [tempSessionId],
    );

    // Insert each record with proper UUID
    for (final record in localRecords) {
      await db.insert('training_breakdown', {
        'id': const Uuid().v4(),  // ✅ Proper UUID format with dashes
        'session_id': sessionId,
        'set_index': record['set_index'],
        'rep_index': record['rep_index'],
        'actual_duration_seconds': record['actual_duration_seconds'],
        'actual_max_force': record['actual_max_force'],
        'actual_avg_force': record['actual_avg_force'],
        'time_above_target_seconds': record['time_above_target_seconds'],
        'rep_outcome': record['rep_outcome'],
        'temporal_blob_data': record['temporal_blob_data'],
        'started_at': record['started_at'],
        'completed_at': record['completed_at'],
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    // Clear local table INSIDE transaction
    await db.delete(
      'training_breakdown_local',
      where: 'session_temp_id = ?',
      whereArgs: [tempSessionId],
    );
  });

  // PowerSync automatically uploads (no manual trigger needed)
  debugPrint('✅ [SaveSession] Session saved successfully');

  // Navigate back or show success message
  if (mounted) {
    Navigator.of(context).pop();
  }
}

// ✅ Helper: Calculate completed sets
int _calculateCompletedSets(TrainingProfileEntity profile, int finalRepIndex) {
  int completedSets = 0;
  int repCounter = 0;

  for (var set in profile.sets) {
    int setEndIndex = repCounter + set.repetitions.length;

    if (finalRepIndex >= setEndIndex) {
      // User completed all reps in this set
      completedSets++;
    } else {
      // User stopped mid-set
      break;
    }

    repCounter = setEndIndex;
  }

  return completedSets;
}
```

**Key Points:**
- ✅ Uses proper UUID generation (Flutter `Uuid().v4()` not SQL `randomblob()`)
- ✅ Counts completed_reps from database rows (most accurate)
- ✅ Calculates completed_sets using set boundary algorithm
- ✅ all_reps_completed = reached end of profile (not all successful)
- ✅ Duration calculated from sessionStartTime to completion
- ✅ Local data cleared INSIDE transaction for atomicity

---

## 📐 Training Profile Structure

### Compact Array Format

The `sets_json` column in `training_profiles` uses ultra-compact encoding:

```json
[
  [[0,90,10], [2,60], [1,90,10], [2,60], [0,90,10]],
  [[0,90,10], [2,60], [1,90,10], [2,60], [0,90,10]],
  [[0,90,10], [2,60], [1,90,10]]
]
```

**Encoding:**
- Work rep: `[type, load, duration]` → `[0, 90, 10]` = Left hand, 90%, 10s
- Rest rep: `[type, duration]` → `[2, 60]` = Rest, 60s
- Type codes: `0`=left, `1`=right, `2`=rest

### Accessing Planned Parameters

```dart
// 1. Get session with profile snapshot
final session = await getTrainingSession(sessionId);

// 2. Parse profile snapshot
final profile = TrainingProfileEntity.fromJson(
  jsonDecode(session.trainingProfileSnapshot)
);

// 3. Lookup rep using breakdown indices
final breakdown = await getBreakdown(breakdownId);
final plannedRep = profile.sets[breakdown.setIndex]
                          .repetitions[breakdown.repIndex];

// Now you have all planned parameters:
// - plannedRep.type              → RepetitionType.left/right (never rest)
// - plannedRep.targetLoad        → 90.0 (the % or kg value)
// - plannedRep.durationSeconds   → 10
// - profile.targetPowerMode      → TargetPowerMode enum
```

**Why this works:**
- Array indices are stable (set_index/rep_index always point to same rep)
- **Indices include rest reps** - rep_index=2 means 3rd item in array (might be work rep after a rest)
- Snapshot is immutable (profile can't change after session starts)
- No redundant data stored in breakdown table

**Index Example:**
```dart
// Profile: [[0,90,10], [2,60], [1,90,10], [2,60], [0,90,10]]
// Array:      ↑ 0       ↑ 1     ↑ 2        ↑ 3     ↑ 4

// Breakdown records:
// rep_index=0 → [0,90,10] left work (record exists)
// rep_index=1 → [2,60] rest (NO RECORD)
// rep_index=2 → [1,90,10] right work (record exists)
// rep_index=3 → [2,60] rest (NO RECORD)
// rep_index=4 → [0,90,10] left work (record exists)
```

### Reconstructing Session Timeline with Rest Periods

```dart
// Get all breakdown records for session (work reps only)
final breakdowns = await getBreakdowns(sessionId);
final profile = TrainingProfileEntity.fromJson(
  jsonDecode(session.trainingProfileSnapshot)
);

// Reconstruct complete timeline including rest periods
var timeline = <TimelineEvent>[];

for (var i = 0; i < breakdowns.length; i++) {
  final breakdown = breakdowns[i];
  final plannedRep = profile.sets[breakdown.setIndex]
                           .repetitions[breakdown.repIndex];

  // Add work rep to timeline
  timeline.add(TimelineEvent(
    type: plannedRep.type,
    startTime: breakdown.startedAt,
    endTime: breakdown.completedAt,
    actualDuration: breakdown.actualDurationSeconds,
    outcome: breakdown.repOutcome,
  ));

  // Check if there's a rest after this work rep
  final nextRepIndex = breakdown.repIndex + 1;
  final currentSet = profile.sets[breakdown.setIndex];

  if (nextRepIndex < currentSet.repetitions.length) {
    final nextRep = currentSet.repetitions[nextRepIndex];

    if (nextRep.type == RepetitionType.rest) {
      // Add rest period to timeline (using planned duration)
      final restStart = breakdown.completedAt;
      final restEnd = restStart.add(Duration(seconds: nextRep.durationSeconds));

      timeline.add(TimelineEvent(
        type: RepetitionType.rest,
        startTime: restStart,
        endTime: restEnd,
        plannedDuration: nextRep.durationSeconds,
        outcome: 'completed', // Rest always completes
      ));
    }
  }
}

// Now timeline contains full session: work + rest periods
```

**Rest Period Analysis:**
- Rest periods are inferred from profile snapshot
- No actual/planned duration comparison (rest always completes)
- Rest duration is always planned duration (no variance tracking)
- Session total duration includes rest periods automatically

---

## 🎯 Structured Training Logic

### Target Zone Behavior

Based on `structured_training_session_page.dart:198-199`:

```dart
// Only check lower bound - user can pull harder than upper bound without penalty
final isInZone = currentValue >= targetZone.lowerBound;
```

**Key Points:**
- Target zone = `targetValue ± 10%` (visual guidance only)
- Success criteria = stay **above lower bound** (not within strict band)
- User can exceed upper bound without penalty
- **`time_above_target_seconds`** tracks time >= lower bound

### Rep Outcome Logic

**Outcome Values**:

```dart
enum RepOutcome {
  success,              // Completed full duration above lower bound
  failed_low_force,     // Two cases:
                        //   1. Grace period expired (dropped below lower bound for >3s)
                        //   2. User skipped (after rep started)
}
```

**Note**: Only work reps that start (reach 2kg+zone) create breakdown records. Skipping before rep starts = no record.

**Grace Period Implementation** (`structured_training_session_page.dart:154-303`):
```dart
// In _updateTrainingLogic():
if (sessionState.isInHoldPhase && !sessionState.isShowingDown) {
  if (!isInTargetZone && !_isInGracePeriod) {
    _startGracePeriod();  // User dropped below lower bound
  } else if (isInTargetZone && _isInGracePeriod) {
    _cancelGracePeriod(); // User recovered within grace period
  }
}

void _startGracePeriod() {
  _isInGracePeriod = true;
  const gracePeriodSeconds = 3;

  _animationService.startGracePeriod(
    () {
      if (mounted && _pausedRepIndex == null) {
        _handleFailedRep();  // Grace period expired - rep failed
      }
    },
    this,
    gracePeriodSeconds: gracePeriodSeconds,
  );
}

void _cancelGracePeriod() {
  _isInGracePeriod = false;
  _animationService.cancelGracePeriod();
  _animationService.resumeAnimation();
}

void _handleFailedRep() {
  final trainingState = ref.read(trainingModeControllerProvider);
  final currentValue = trainingState.currentSession?.currentValue ?? 0.0;

  if (currentValue < 2.0) {
    // User already released - skip to next rep (no record)
    _moveToNextRep();
  } else {
    // Still pulling - show failed DOWN state (red)
    ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
       .showDownState(isFailed: true);
  }
}
```

**Success Path:**
1. Pull >= lower bound → starts hold timer
2. Stay >= lower bound for `planned_duration_seconds` (3s grace allowed)
3. Timer completes → shows "DOWN" state (green gradient)
4. Drop below 2kg → rep complete (`success`)

**Failure Path: Low Force**
1. Pull >= lower bound → starts hold timer
2. Drop below lower bound → 3s grace period starts
3. Stay below for full 3s → shows failed "DOWN" state (red)
4. Drop below 2kg → rep complete (`failed_low_force`)

**Skip Path:**

**REQUIRED CHANGE** - Skip must save as failed rep:

```dart
void _handleSkip() {
  _animationService.cancelAllTimers();
  _isInGracePeriod = false;

  ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
     .resetSkipFlag();

  final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));

  if (sessionState.isInRestPhase) {
    // Skip rest - just move to next rep (no record)
    ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
       .stopRestPhase();
    _moveToNextRep();
  } else {
    // ✅ NEW: Skip active rep = treat as failed rep
    // Check if rep started (has repStartTime)
    if (sessionState.repStartTime != null) {
      // Rep started - save as failed
      _handleRepComplete(isFailed: true);
    } else {
      // Rep never started - just move to next rep (no record)
      _moveToNextRep();
    }
  }
}
```

**Key Points:**
1. User taps "Skip" button → `_handleSkipPress()` → sets skipRepTriggered flag
2. Next update cycle → `_handleSkip()` triggered
3. **IF rep started (repStartTime exists)** → Save breakdown record with `failed_low_force` outcome
4. **IF rep never started** → Just move to next rep (no record)
5. Skip = Failed (both save as `failed_low_force`)

**Design Rationale:**
- User who skips mid-rep should still have that attempt recorded
- Skip and grace-period-timeout are both failures → same outcome
- Only difference: skip is user-initiated, grace period is automatic
- Both cases save partial force data for analysis

**Important:** There is NO automatic timeout. User must either:
- Complete the rep (success) → saves record with `success`
- Drop below threshold (grace period) → saves record with `failed_low_force`
- Manually skip → saves record with `failed_low_force` (if rep started)

---

## ⏱️ Rep Timing & Data Collection

### 🎬 When Does a Rep Start?

**For WORK Reps (Left/Right):**

A rep **officially starts** when the user reaches **2kg threshold AND enters target zone** (structured_training_session_page.dart:137):

```dart
// Rep starts when:
// 1. currentValue >= 2.0 (2kg threshold)
// 2. currentValue >= targetZone.lowerBound (in target zone)
// 3. shouldShowInitialPull = true (first entry to zone)

if (currentValue >= 2.0 && isInTargetZone && sessionState.shouldShowInitialPull) {
  // MARK REP START
  repStartTime = DateTime.now(); // Stored in started_at column

  // Start hold timer
  startHoldPhase(duration);

  // Begin data collection
  startCollectingRepData();
}
```

**Key Points:**
- Rep does NOT start when user first touches device
- Rep does NOT start at 5kg threshold (that's for max pull mode)
- Rep starts at **2kg + in zone** (line 137-143)
- `started_at` timestamp = when this condition is met
- Data collection begins at this exact moment

**Timeline:**
```
User pulls device
      ↓
  < 2kg = WAITING (shows "LEFT HAND" or "RIGHT HAND")
      ↓
  >= 2kg but below lower bound = WAITING (shows "PULL")
      ↓
  >= 2kg AND >= lower bound = REP STARTS ← started_at timestamp
      ↓
  Hold timer begins
  Data collection begins
```

**For REST Reps:**

Rest reps **do not have start/end timestamps** because they don't create breakdown records.

```dart
void _startRestPhase() {
  final duration = currentRep.durationSeconds;

  // Start rest timer (no data collection)
  startRestPhase(duration);

  // NO breakdown record created
  // NO started_at timestamp
}
```

### 🏁 When Does a Rep End?

**For WORK Reps (Left/Right):**

A rep **officially ends** when the user drops **below 2kg after the DOWN state** (structured_training_session_page.dart:129):

```dart
// Rep ends when:
// 1. isShowingDown = true (hold timer completed, showing DOWN state)
// 2. currentValue < 2.0 (dropped below 2kg)

if (sessionState.isShowingDown && currentValue < 2.0) {
  // MARK REP END
  repCompletedTime = DateTime.now(); // Stored in completed_at column

  // Stop data collection
  stopCollectingRepData();

  // Calculate metrics from collected data
  calculateRepMetrics();

  // Save breakdown record to database
  saveBreakdownRecord();

  // Progress to next rep
  _handleRepComplete(isFailed: sessionState.isFailedDown);
}
```

**Key Points:**
- Rep does NOT end when hold timer completes
- Rep ends when user **releases and drops below 2kg**
- `completed_at` timestamp = when user drops below 2kg
- This allows user to hold longer than required (extra credit)
- Data collection stops at this exact moment

**Timeline:**
```
Hold timer completes (10s)
      ↓
  Shows DOWN state (green for success, red for failed)
  Data collection CONTINUES
      ↓
  User holds above 2kg = still collecting (extra time counted)
      ↓
  User drops below 2kg = REP ENDS ← completed_at timestamp
      ↓
  Stop data collection
  Calculate metrics
  Save to database
  Move to next rep
```

**For REST Reps:**

Rest ends when timer expires (no timestamp recorded):

```dart
// Rest timer completion
onTimerComplete: () {
  // NO completed_at timestamp
  // NO breakdown record saved

  // Stop rest phase
  stopRestPhase();

  // Move to next work rep
  _moveToNextRep();
}
```

### 📊 Complete Rep Lifecycle State Machine

```
WORK REP (Creates breakdown record):
┌──────────────┐  User pulls     ┌──────────────┐  Timer         ┌──────────────┐  Drop
│   WAITING    │  >= 2kg + zone  │  COLLECTING  │  completes     │     DOWN     │  below 2kg
│  (show PULL) ├────────────────>│    (hold)    ├───────────────>│  (show DOWN) ├────────────> SAVE
└──────────────┘  🕐 started_at  └──────────────┘  Keep collect  └──────────────┘  🕐 completed_at
                  Start collect                   Count time                       Stop collect
                  Start timer                     in zone                          Calculate metrics
                                                                                    ↓
                                                                                 INSERT INTO
                                                                                 breakdown_local

REST REP (No breakdown record):
┌──────────────┐  Rest begins    ┌──────────────┐  Timer
│   WAITING    ├────────────────>│   RESTING    │  completes
│              │  Start timer     │ (no collect) ├───────────────> NEXT REP
└──────────────┘  (no timestamp) └──────────────┘  (no record)
```

### 🔢 Calculating Rep Duration

**Actual Duration:**
```dart
// From breakdown record timestamps
final actualDuration = completedAt.difference(startedAt).inSeconds;

// Example:
// started_at:   2025-01-15T10:00:00
// completed_at: 2025-01-15T10:00:12
// actualDuration: 12 seconds (held 2s longer than required)
```

**Planned Duration:**
```dart
// From profile snapshot
final plannedRep = profile.sets[setIndex].repetitions[repIndex];
final plannedDuration = plannedRep.durationSeconds; // 10 seconds
```

**Comparison:**
- User can hold longer than planned (extra credit)
- `actual_duration_seconds` may exceed `planned_duration_seconds`
- Rep is successful if hold timer completes (even if user holds longer)

### 📡 High-Frequency Data Collection

During active collection (from `started_at` to `completed_at`), force data is captured at **60Hz**:

```dart
// From high_frequency_data_collection_service.dart:92-99
if (_isCurrentlyPulling) {
  // Store active force data (above 5kg threshold)
  _forceData.add((force, hand));
} else {
  // Store zero/rest data for RLE compression
  _forceData.add((0.0, HandSelection.none));
}
```

**Collection Details:**
- **Frequency:** 60Hz (16.67ms per sample)
- **Duration:** From `started_at` to `completed_at`
- **Example:** 12 second rep = ~720 samples
- **Storage:** Compressed to 0.5-1KB using RLE+Delta+Zstd
- **Threshold:** 5kg threshold filters noise (values <5kg stored as 0)

### 🎯 Calculating Rep Metrics (Work Reps Only)

When work rep completes, calculate performance metrics and save:

```dart
void saveBreakdownRecord() {
  // Get current rep from profile
  final currentRep = profile.sets[currentSetIndex].repetitions[currentRepIndex];

  // Skip if rest rep
  if (currentRep.type == RepetitionType.rest) {
    return; // No record for rest
  }

  final collectedData = getCollectedForceData();

  // Calculate metrics
  final actualDuration = repCompletedTime.difference(repStartTime).inSeconds;
  final maxForce = collectedData.map((d) => d.force).reduce(max);
  final avgForce = collectedData.map((d) => d.force).average;

  // Time above target = samples where force >= lowerBound
  final timeAboveTarget = collectedData
    .where((d) => d.force >= targetZone.lowerBound)
    .length / 60.0; // 60Hz = samples per second

  // Compress temporal data
  final temporalBlob = await compressForceData(collectedData);

  // Determine outcome
  final outcome = determineRepOutcome(
    timerCompleted: holdTimerCompleted,
    gracePeriodExceeded: gracePeriodExceeded,
    reachedThreshold: reachedThreshold,
  );

  // Insert into training_breakdown_local (WORK REPS ONLY)
  await db.insert('training_breakdown_local', {
    'session_temp_id': tempSessionId,
    'set_index': currentSetIndex,
    'rep_index': currentRepIndex,
    'actual_duration_seconds': actualDuration,
    'actual_max_force': maxForce,
    'actual_avg_force': avgForce,
    'time_above_target_seconds': timeAboveTarget.toInt(),
    'rep_outcome': outcome, // 'success', 'failed_low_force', 'skipped'
    'temporal_blob_data': temporalBlob,
    'started_at': repStartTime.toIso8601String(),
    'completed_at': repCompletedTime.toIso8601String(),
    'created_at': DateTime.now().toIso8601String(),
  });
}
```

---

## 📊 Example Data

### Session Record

```sql
INSERT INTO training_session VALUES (
  'session-uuid-123',
  'user-uuid-456',
  '{"id":"prof-uuid","name":"Heavy Training","targetPowerMode":"percentMaxPull",...}',
  '{"device_id":"dev-uuid","device_name":"Blue Gripster","device_size_mm":18.5}',
  3,      -- completed_sets (planned was 5)
  15,     -- completed_reps (work reps only, planned was 25)
  480,    -- actual_duration_seconds (8 minutes including rest)
  false,  -- all_reps_completed (stopped early)
  '2025-01-15T10:00:00',  -- started_at
  '2025-01-15T10:08:00',  -- completed_at
  '2025-01-15T10:08:00',  -- created_at
  '2025-01-15T10:08:00'   -- updated_at
);
```

### Breakdown Records

**Note:** Only WORK reps are stored. Rest reps have no records.

```sql
-- Rep 0 (set 0): Left hand work (Success)
-- Profile: sets_json[0][0] = [0, 90, 10]
-- Timeline: 10:00:00 → 10:00:10 (10 seconds)
INSERT INTO training_breakdown VALUES (
  'uuid1', 'session-uuid-123', 0, 0,
  10, 36.8, 35.2, 10, 'success',
  'base64-zstd-rle-delta-blob',
  '2025-01-15T10:00:00',  -- started_at (reached 2kg+zone)
  '2025-01-15T10:00:10',  -- completed_at (dropped below 2kg)
  '2025-01-15T10:00:10'   -- created_at
);

-- Rep 1 is REST (sets_json[0][1] = [2, 60]) → NO RECORD CREATED
-- Timeline: 10:00:10 → 10:01:10 (60 seconds, inferred from profile)

-- Rep 2 (set 0): Right hand work (Failed - grace period exceeded)
-- Profile: sets_json[0][2] = [1, 90, 10]
-- Timeline: 10:01:10 → 10:01:17 (7 seconds, gave up early)
INSERT INTO training_breakdown VALUES (
  'uuid2', 'session-uuid-123', 0, 2,
  7, 34.2, 32.8, 5, 'failed_low_force',
  'base64-zstd-rle-delta-blob',
  '2025-01-15T10:01:10',  -- started_at
  '2025-01-15T10:01:17',  -- completed_at (only 7s, failed)
  '2025-01-15T10:01:17'   -- created_at
);

-- Rep 3 is REST (sets_json[0][3] = [2, 60]) → NO RECORD CREATED
-- Timeline: 10:01:17 → 10:02:17 (60 seconds, inferred)

-- Rep 4 (set 0): Left hand work (Success with extra hold)
-- Profile: sets_json[0][4] = [0, 90, 10]
-- Timeline: 10:02:17 → 10:02:29 (12 seconds, held 2s extra)
INSERT INTO training_breakdown VALUES (
  'uuid3', 'session-uuid-123', 0, 4,
  12, 37.5, 36.1, 12, 'success',
  'base64-zstd-rle-delta-blob',
  '2025-01-15T10:02:17',  -- started_at
  '2025-01-15T10:02:29',  -- completed_at (held longer than required)
  '2025-01-15T10:02:29'   -- created_at
);
```

---

## 📈 Analytics Queries

### Success Rate (Work Reps Only)

```sql
-- Note: breakdown table only contains work reps
SELECT
  (COUNT(CASE WHEN rep_outcome = 'success' THEN 1 END) * 100.0 / COUNT(*)) as success_rate
FROM training_breakdown
WHERE session_id = ?;
```

### Force Decline Across Sets

```sql
SELECT
  set_index,
  AVG(actual_avg_force) as avg_force,
  AVG(time_above_target_seconds) as avg_time_in_zone
FROM training_breakdown
WHERE session_id = ?
GROUP BY set_index
ORDER BY set_index;
```

### Total Training Load (Work Reps Only)

```sql
-- Note: All fields are NOT NULL since breakdown only stores work reps
SELECT
  SUM(actual_duration_seconds) as total_work_seconds,
  AVG(actual_max_force) as avg_max_force,
  SUM(time_above_target_seconds) as total_zone_time
FROM training_breakdown
WHERE session_id = ?;
```

### Session Timeline Reconstruction

```sql
-- Get all work reps with timing
SELECT
  set_index,
  rep_index,
  actual_duration_seconds,
  rep_outcome,
  started_at,
  completed_at
FROM training_breakdown
WHERE session_id = ?
ORDER BY started_at;

-- Then use profile snapshot to infer rest periods between reps
```

---

## 🔒 Rollback Safety

PowerSync handles retry automatically, but timing matters:

1. ✅ **Local writes are transactional** - Either all succeed or none
2. ✅ **Clear local only after transaction commits** - Prevents data loss
3. ✅ **PowerSync retries upload if network fails** - Automatic retry queue
4. ❌ **Don't clear local before transaction completes** - Could lose data

```dart
// ✅ SAFE: Clear after transaction success
await db.transaction(() async {
  await createSession();
  await copyBreakdown();
  await clearLocal(); // Inside transaction
});

// ❌ UNSAFE: Clear before transaction
await db.transaction(() async {
  await createSession();
  await copyBreakdown();
});
await clearLocal(); // Outside transaction - risky!
```

---

## 📱 App Lifecycle Management

### Overview

Structured training sessions have complex lifecycle requirements because they involve:
- Sequential rep progression (work and rest phases)
- Real-time 60Hz data collection
- BLE device connectivity
- Timer coordination across multiple rep types

This section defines how to handle all lifecycle events while preserving training data integrity.

---

### 🔄 Lifecycle Scenarios

#### **1️⃣ App Goes to Background (Mid-Rep)**

**SCENARIO:** User is 5 seconds into a 10-second work rep, then app minimizes

**PROBLEM:** Existing implementation pauses HF service without resetting, causing data corruption when user resumes.

**WHY DATA CORRUPTION OCCURS:**
```
User does rep → 5 seconds collected (indices 0-299)
App backgrounds → HF service pauses at index 299
App resumes → resumeFrom(299) continues from index 299
Rep RESETS to PULL state (line 725 in structured_training_session_page.dart)
User does rep again → NEW data appends starting at index 300
Temporal blob = [0-299: old attempt, 300-599: actual rep] ❌ WRONG
```

**SOLUTION (Option A - Simpler, No Partial Rep Tracking):**
```dart
void _handleAppGoingToBackground() {
  final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));

  if (!sessionState.isActive) return;

  // 1. Cancel all timers
  _animationService.cancelAllTimers();
  _isInGracePeriod = false;

  // 2. Pause HF service (keeps data in memory temporarily)
  final currentIndex = _hfDataService.currentIndex;
  _hfDataService.pauseAt(currentIndex);

  // 3. Save pause state
  _pausedRepIndex = sessionState.currentRepIndex;

  // 4. Send BLE stop command
  trainingController.pauseStructuredTraining();

  // 5. Save rest time if in rest phase
  if (sessionState.isInRestPhase) {
    _pausedRestTime = sessionState.remainingRestTime;
  }

  // 6. Start 10-minute timeout timer
  _backgroundTimestamp = DateTime.now();
  _backgroundTimer = Timer(const Duration(minutes: 10), _handleSessionTimeout);
}
```

**KEY CHANGES:**
- ✅ Pause HF service (not reset) to preserve pause state
- ✅ On resume: HF service will be reset by pause/resume service
- ✅ User restarts same rep fresh with clean data buffer
- ✅ No partial rep tracking - simpler implementation
- ✅ Matches UI behavior (rep resets to PULL state)

---

#### **2️⃣ App Returns from Background**

**SCENARIO:** User returns to app after 3 minutes

**EXISTING BEHAVIOR:** Already well-implemented in `structured_training_session_page.dart`

**ENHANCEMENTS:**
```dart
void _handleAppReturningFromBackground() {
  if (_backgroundTimestamp == null) return;

  final backgroundDuration = DateTime.now().difference(_backgroundTimestamp!);

  // 1. Check timeout (>= 10 min)
  if (backgroundDuration.inMinutes >= 10) {
    _handleSessionTimeout(); // Navigate to save page, not discard
    return;
  }

  // 2. Cancel timeout timer
  _backgroundTimer?.cancel();

  // 3. Update rest timer if was in rest phase
  if (_pausedRestTime != null) {
    final elapsedSeconds = backgroundDuration.inSeconds;
    final newRestTime = (_pausedRestTime! - elapsedSeconds).clamp(0, double.infinity).toInt();

    if (newRestTime <= 0) {
      // Rest completed during background
      _pausedRestTime = null;
      _stopRestPhase(); // Moves to next rep
    } else {
      // Update remaining rest time
      _pausedRestTime = newRestTime;
      ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
         .updateRemainingRestTime(newRestTime);
    }
  }

  // 4. Clear background timestamp
  _backgroundTimestamp = null;

  // 5. Check device connection and resume
  _attemptResume(); // Shows countdown dialog if connected
}
```

**NOTES:**
- User who was mid-rep will restart same rep (partial attempt discarded)
- HF service buffer will be reset by pause/resume service on resume
- Rest timer accounts for background time

---

#### **3️⃣ Session Timeout (10 Minutes in Background)**

**DESIGN DECISION:** Navigate to save page (preserve completed reps before timeout).

**Current Implementation** (`structured_training_session_page.dart:805-848`):
```dart
void _handleSessionTimeout() {
  debugPrint('⏱️ [StructuredTraining] Session timed out after 10 minutes');

  _backgroundTimer?.cancel();
  _backgroundTimestamp = null;
  _pausedRestTime = null;

  // Stop training mode
  _stopTrainingMode();

  // Show timeout dialog and navigate back - ❌ WRONG: Loses completed reps
  if (mounted) {
    showDialog(...); // "Session Timed Out" → Pop back
  }
}
```

**Required Change**:
```dart
void _handleSessionTimeout() {
  debugPrint('⏱️ [StructuredTraining] Session timed out after 10 minutes');

  _backgroundTimer?.cancel();
  _backgroundTimestamp = null;
  _pausedRestTime = null;

  // Stop training mode (preserves completed reps in training_breakdown_local)
  _stopTrainingMode();

  // ✅ NEW: Navigate to save page with timeout message
  if (mounted) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => TrainingSessionSavePage(
          profileId: widget.profile.id,
          messageTitle: 'Session Timed Out',
          message: 'Your session was paused for more than 10 minutes.',
        ),
      ),
    );
  }
}
```

**Rationale**:
- User may have completed significant work before timeout (8+ minutes)
- Give user choice to save or discard instead of automatic data loss
- Consistent with back button and disconnect behavior

**✅ REQUIRES CHANGE** - Navigate to save page instead of abandoning

---

#### **4️⃣ Device Disconnection During Training**

**DESIGN DECISION:** "Exit Session" navigates to save page (preserve completed reps).

**Current Flow** (`structured_training_session_page.dart:671-694`):
```dart
void _handleDeviceDisconnection() {
  // 1. Cancel timers and save state
  _animationService.cancelAllTimers();
  _pausedRepIndex = sessionState.currentRepIndex;

  if (sessionState.isInRestPhase) {
    _pausedRestTime = sessionState.remainingRestTime;
  }

  // 2. Send BLE stop command (will fail silently if already disconnected)
  trainingController.pauseStructuredTraining();

  // 3. Show reconnection dialog
  _showBLESelectionDialog(); // Two options: "Exit Session" or "Connect Device"
}
```

**BLE Selection Dialog Options**:
1. **"Connect Device"** → Device pairing → Reconnect → Resume training ✅ (Already correct)
2. **"Exit Session"** → ❌ Currently pops back (loses data) → ✅ Should navigate to save page

**Required Change in BLE Selection Dialog**:
```dart
// "Exit Session" button
OutlinedButton(
  onPressed: () {
    Navigator.of(context).pop(); // Close dialog

    // Stop training mode (preserves completed reps in training_breakdown_local)
    _stopTrainingMode();

    // ✅ NEW: Navigate to save page instead of popping
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => TrainingSessionSavePage(
          profileId: widget.profile.id,
          messageTitle: 'Device Disconnected',
          message: 'Your training device disconnected during the session.',
        ),
      ),
    );
  },
  child: const Text('Exit Session'),
)
```

**Rationale**:
- User may have completed work before disconnect
- Give choice to save or discard
- Consistent with back button and timeout behavior

**✅ REQUIRES CHANGE** - Update "Exit Session" button to navigate to save page

---

#### **5️⃣ Manual Session Stop (Back Button)**

**DESIGN DECISION:** User pressing back button → Navigate to save page (preserve completed reps).

**Current Implementation** (`structured_training_session_page.dart:860-867`):
```dart
Future<void> _handleBackPress() async {
  await _stopTrainingMode();
  if (mounted) {
    Navigator.of(context).pop();  // ❌ WRONG: Abandons session
  }
}
```

**Required Change**:
```dart
Future<void> _handleBackPress() async {
  // Stop training mode (preserves completed reps in training_breakdown_local)
  await _stopTrainingMode();

  // ✅ NEW: Navigate to save page instead of abandoning
  if (mounted) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => TrainingSessionSavePage(
          profileId: widget.profile.id,
        ),
      ),
    );
  }
}
```

**Rationale**:
- User pressed back = wants to exit, but may want to save completed work
- Consistent with max pull session behavior (always shows save page)
- Prevents accidental data loss from completed reps
- User can still discard from save page if desired

**✅ REQUIRES CHANGE** - Navigate to save page instead of popping

---

#### **6️⃣ App Killed (Force Quit)**

**DESIGN DECISION:** Force quit = complete session abandonment - this is intentional behavior.

**CURRENT BEHAVIOR:**
- ✅ `training_breakdown_local` data PERSISTS (SQLite) - becomes orphaned
- ❌ `session_temp_id` stored only in memory (LOST)
- ❌ No training_session record created
- **RESULT:** Orphaned breakdown records (cleaned up on next force quit or manually)

**Rationale**:
- Force quit indicates user wants to terminate the app immediately
- No recovery dialog should interrupt next app launch
- Orphaned data in `training_breakdown_local` is acceptable - it's a local-only table
- Consistent with timeout/exit session design philosophy
- Keeps app launch fast and clean (no recovery dialogs)

**Orphaned Data Cleanup Strategy** (Time-Based - Recommended):

```dart
// In main.dart or app initialization
Future<void> cleanupOrphanedTrainingData() async {
  try {
    // Delete orphaned breakdown records older than 24 hours
    await db.execute('''
      DELETE FROM training_breakdown_local
      WHERE created_at < datetime('now', '-24 hours')
    ''');

    debugPrint('✅ [Cleanup] Orphaned training data cleaned up');
  } catch (e) {
    debugPrint('❌ [Cleanup] Failed to clean orphaned data: $e');
  }
}

// Call during app launch
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadSupabase();
  await openDatabase();

  // Clean up old orphaned data
  await cleanupOrphanedTrainingData();

  runApp(const MyApp());
}
```

**Why Time-Based is Better**:
- ✅ Prevents data loss if user immediately restarts app after force quit
- ✅ Gives 24-hour grace period for potential recovery (future feature)
- ✅ Automatic cleanup without manual intervention
- ✅ No risk of deleting current session's data

**Alternative (Session-Based) - NOT Recommended**:
```dart
// ❌ UNSAFE: Can delete recent force quit data
// When starting NEW training session:
await db.delete('training_breakdown_local');  // Deletes everything including recent crashes
```

**✅ NO RECOVERY SYSTEM NEEDED** - Force quit means full abandonment by design

---

#### **6️⃣ Training Pause/Resume Service Fix**

**CRITICAL BUG:** This is covered in the Prerequisites section above and MUST be fixed before implementing the save flow.

See: **P0 - Data Corruption Bug in Pause/Resume Service** at the top of this document.

---

## 🛡️ Error Handling & Edge Case Recommendations

### Database Transaction Failures

**Scenario**: Transaction fails during session save (network loss during PowerSync sync, constraint violations, etc.)

**Recommendation**:
```dart
Future<void> _saveSession() async {
  try {
    await db.transaction(() async {
      // All save operations...
    });

    // Success - navigate away
    if (mounted) {
      Navigator.of(context).pop(); // or navigate to success page
    }
  } on PostgrestException catch (e) {
    // Supabase-specific errors
    debugPrint('❌ [Save] Database error: ${e.message}');
    _showErrorDialog('Failed to save session. Please try again.');
  } catch (e) {
    // Generic errors
    debugPrint('❌ [Save] Unexpected error: $e');
    _showErrorDialog('An unexpected error occurred. Your data is preserved locally.');
  }
}
```

**Key Points**:
- Transaction rollback is automatic on error - no partial saves
- Local data in `training_breakdown_local` persists even if save fails
- User can retry save operation
- PowerSync will eventually sync when connection restored

### HF Data Collection Failures

**Scenario**: `stopRepDataCollection()` returns null or throws error

**Recommendation**:
```dart
void _handleRepComplete({required bool isFailed}) async {
  final currentRep = sessionState.currentRepetition;

  if (currentRep == null || currentRep.type == RepetitionType.rest) {
    _moveToNextRep();
    return;
  }

  try {
    final compressedBytes = await trainingController.stopRepDataCollection();

    if (compressedBytes == null || compressedBytes.isEmpty) {
      // HF data collection failed - save rep with null temporal_blob_data
      debugPrint('⚠️ [Rep Complete] No HF data collected for rep');
      await _saveRepWithoutHFData(setIndex, repIndex, isFailed);
    } else {
      final base64Blob = base64Encode(compressedBytes);
      await _saveRepWithHFData(setIndex, repIndex, isFailed, base64Blob);
    }
  } catch (e) {
    debugPrint('❌ [Rep Complete] HF data collection error: $e');
    // Save rep metadata even if HF data failed
    await _saveRepWithoutHFData(setIndex, repIndex, isFailed);
  }

  trainingController.resetForNextRep();
  _moveToNextRep();
}
```

**Key Points**:
- Rep metadata (duration, completion status) is more critical than HF data
- Allow reps to be saved with null `temporal_blob_data`
- Log failures for debugging
- Don't block rep progression due to HF collection issues

### Index Calculation Edge Cases

**Scenario**: `_calculateSetAndRepIndices()` called with invalid flatIndex

**Recommendation**:
```dart
(int, int) _calculateSetAndRepIndices(int flatIndex, TrainingProfileEntity profile) {
  // Validate input
  if (flatIndex < 0) {
    debugPrint('❌ [Index Calc] Negative index: $flatIndex');
    return (0, 0); // Default to first rep
  }

  int remaining = flatIndex;

  for (var setIdx = 0; setIdx < profile.sets.length; setIdx++) {
    final set = profile.sets[setIdx];
    if (remaining < set.repetitions.length) {
      return (setIdx, remaining);
    }
    remaining -= set.repetitions.length;
  }

  // Index exceeds total reps - return last valid rep
  debugPrint('⚠️ [Index Calc] Index $flatIndex exceeds total reps, using last rep');
  final lastSet = profile.sets.last;
  return (profile.sets.length - 1, lastSet.repetitions.length - 1);
}
```

**Key Points**:
- Defensive programming for state corruption scenarios
- Return sensible defaults rather than throwing
- Log anomalies for debugging
- Prevents app crashes during session

### Orphaned Data Cleanup Failures

**Scenario**: Cleanup query fails during app initialization

**Recommendation**:
```dart
Future<void> cleanupOrphanedTrainingData() async {
  try {
    await db.execute('''
      DELETE FROM training_breakdown_local
      WHERE created_at < datetime('now', '-24 hours')
    ''');
    debugPrint('✅ [Cleanup] Orphaned training data cleaned up');
  } catch (e) {
    // Don't block app launch if cleanup fails
    debugPrint('❌ [Cleanup] Failed to clean orphaned data: $e');
    // Optional: Schedule retry for later
  }
}
```

**Key Points**:
- Never block app initialization on cleanup failures
- Orphaned data is low priority - temporary storage only
- Failed cleanup is non-critical (will retry next launch)

### Session Timeout Edge Cases

**Scenario**: Timeout occurs while rep is in progress

**Recommendation**:
```dart
void _handleSessionTimeout() {
  // Stop any in-progress rep data collection
  final trainingController = ref.read(trainingModeControllerProvider.notifier);
  trainingController.stopRepDataCollection(); // Don't await - fire and forget
  trainingController.resetForNextRep();

  _backgroundTimer?.cancel();
  _backgroundTimestamp = null;
  _pausedRestTime = null;
  _stopTrainingMode();

  if (mounted) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => TrainingSessionSavePage(
          profileId: widget.profile.id,
          messageTitle: 'Session Timed Out',
          message: 'Your session was paused for more than 10 minutes.',
        ),
      ),
    );
  }
}
```

**Key Points**:
- Clean up HF service state before navigating
- Last in-progress rep won't be saved (acceptable for timeout)
- All completed reps preserved in `training_breakdown_local`

### Navigation Edge Cases

**Scenario**: Multiple back presses or exit triggers during async operations

**Recommendation**:
```dart
class _StructuredTrainingSessionPageState extends State<StructuredTrainingSessionPage> {
  bool _isExiting = false; // Prevent double-exit

  Future<void> _handleBackPress() async {
    if (_isExiting) return; // Already handling exit
    _isExiting = true;

    try {
      await _stopTrainingMode();

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => TrainingSessionSavePage(
              profileId: widget.profile.id,
            ),
          ),
        );
      }
    } finally {
      if (mounted) _isExiting = false;
    }
  }
}
```

**Key Points**:
- Guard flag prevents race conditions on multiple back presses
- Always reset flag in finally block
- Check `mounted` before navigation

---

### 📊 Lifecycle State Diagram

```
┌─────────────────┐
│  Session Active │  ← Normal training
│  (collecting)   │
└────────┬────────┘
         │
         ├─────────── App Background ─────────> Pause HF → PAUSED
         │                                          ↓
         │                                       10 min? → TIMEOUT → Reset HF → Save Page
         │                                          ↓
         │                                       < 10 min? → RESUME → Reset HF → Countdown → Active
         │
         ├─────────── Device Disconnect ──────> Reset HF → PAUSED
         │                                          ↓
         │                                       Reconnect? → RESUME → Countdown → Active
         │                                       Exit? → Save Page
         │
         ├─────────── Force Quit ─────────────> Data orphaned in training_breakdown_local
         │                                          ↓
         │                                       Next launch → Orphaned data cleanup (24hr)
         │                                       ❌ NO RECOVERY DIALOG (by design)
         │
         └─────────── User Finishes ──────────> Save Page (normal flow)
```

---

### 🛡️ Data Integrity Guarantees

#### **Local Data Persistence:**
- ✅ `training_breakdown_local` survives app kill (SQLite) - becomes orphaned by design
- ❌ No session recovery on force quit - full abandonment by design
- ✅ Partial in-progress reps discarded on background resume (matches restart UX)

#### **No Completed Rep Data Loss (Updated Design):**
1. **App kill mid-rep** → Full abandonment (no recovery) ✅ By design
2. **10-minute timeout** → Full abandonment (data discarded) ✅ By design
3. **Device disconnect** → "Exit Session" full abandonment ✅ By design, "Connect Device" resumes ✅
4. **Background mid-rep** → Partial attempt discarded, user restarts rep fresh ✅

#### **Clean Data Collection (Option A):**
- ✅ HF service reset on resume (no mixed data)
- ✅ Each rep gets fresh temporal blob
- ✅ No data corruption from pause/resume cycles
- ✅ Simpler implementation - no partial rep tracking

---

### 🔧 Implementation Checklist (Lifecycle-Specific)

**1. Structured Training Session Page:**
- [ ] Update `_handleAppGoingToBackground()` - keep existing pause logic (NO changes needed)
- [ ] Update `_handleSessionTimeout()` to:
  - Reset HF service before stopping training
  - Navigate to save page instead of showing timeout dialog
- [ ] Update BLE selection dialog "Exit Session" button to:
  - Reset HF service
  - Navigate to save page instead of home
- [ ] Add `TrainingSessionPersistence` class for SharedPreferences
- [ ] Call `saveActiveSession()` in `initState()`
- [ ] Call `clearActiveSession()` in save/discard flow
- [ ] Update `_handleDeviceDisconnection()` to reset HF service

**2. Training Pause/Resume Service:**
- [ ] **CRITICAL FIX:** Update `resumeStructuredTraining()` line 203:
  - Change `_hfDataService.resumeFrom(resumeIndex)`
  - To `_hfDataService.reset()`
- [ ] Remove `pausedDataIndex` from state (no longer needed)

**3. Training Session Save Page:**
- [ ] Add `recoveredTempSessionId` parameter for recovery flow
- [ ] Add `timeoutMessage` parameter for timeout scenario
- [ ] Handle recovery message display

**4. App Initialization:**
- [ ] Create `TrainingSessionRecoveryService`
- [ ] Call `checkForOrphanedSession()` on app launch
- [ ] Show recovery dialog if orphaned data found

**5. Testing:**
- [ ] Test background mid-rep → rep restarts fresh on resume
- [ ] Test 10-minute timeout → save page shown with completed reps only
- [ ] Test force quit → recovery dialog on relaunch
- [ ] Test device disconnect → save page on exit
- [ ] **CRITICAL:** Test HF data integrity - verify no mixed data from multiple attempts

---

## 🚀 Implementation Checklist

- [ ] Create PowerSync schema definitions for all three tables
- [ ] Implement `training_breakdown_local_datasource.dart`
- [ ] Implement `training_session_repository_impl.dart`
- [ ] Create `TrainingBreakdownEntity` domain entity
- [ ] Create `SaveTrainingSessionUseCase` business logic
- [ ] Update `StructuredTrainingSessionController` to write to local table during rep completion
- [ ] Add save/discard UI flow to `StructuredTrainingSessionPage`
- [ ] Implement rep timing tracking (started_at/completed_at)
- [ ] Implement rep metrics calculation (max/avg force, time above target)
- [ ] Integrate `HighFrequencyDataCollectionService` for 60Hz capture
- [ ] Test sync pause/resume logic
- [ ] Test transaction rollback scenarios
- [ ] Implement analytics query services
- [ ] Test rest period reconstruction from profile snapshot

---

## 📝 Resolved Design Decisions

1. **Grace period tracking** - ❌ Not tracked per rep (adds complexity, minimal value)
2. **Failure reasons** - ✅ Granular outcomes: `success`, `failed_low_force`, `skipped` (no automatic timeout)
3. **Temporal blob for failed reps** - ✅ Store blob even for failures (useful for analysis/debugging)
4. **Multiple devices** - ❌ Single device per session (current app behavior)
5. **Session completion tracking** - ✅ Use `all_reps_completed` boolean instead of state enum
6. **Rest rep storage** - ❌ Rest reps NOT stored in breakdown table (inferred from profile snapshot)
7. **Rep timing** - ✅ `started_at` = 2kg+zone threshold, `completed_at` = drop below 2kg
