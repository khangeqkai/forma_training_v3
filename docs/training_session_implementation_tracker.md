# Training Session Data Architecture - Implementation Tracker

**Status**: 🚧 In Progress
**Started**: 2025-10-08
**Document**: `docs/training_session_data_architecture.md`

---

## 📋 Progress Overview

| Phase | Agent | Tasks | Status | Dependencies |
|-------|-------|-------|--------|--------------|
| Phase 1 | Agent 1 | 2 tasks | ⏳ Pending | None |
| Phase 1 | Agent 2 | 3 tasks | ⏳ Pending | None |
| Phase 1 | Agent 3 | 1 task | ⏳ Pending | None |
| Phase 2 | Agent 4 | 3 tasks | ⏳ Pending | Phase 1 complete |
| Phase 3 | Agent 5 | 3 tasks | ⏳ Pending | Phase 2 complete |
| Phase 4 | Agent 6 | 2 tasks | ⏳ Pending | Phase 3 complete |
| Phase 5 | Agent 7 | 2 tasks | ⏳ Pending | Phase 4 complete |

**Legend**: ⏳ Pending | 🔄 In Progress | ✅ Complete | ❌ Blocked

---

## Phase 1: Foundation & Architecture Fixes
**Can run in parallel - 3 agents**

### Agent 1: Schema & Database Setup ⏳

#### Task 1.1: Update PowerSync schema with new tables
- **File**: `lib/models/schema.dart`
- **Status**: ⏳ Pending
- **Changes**:
  - [ ] Add table constants: `trainingBreakdownLocalTable`, `trainingSessionTable`, `trainingBreakdownTable`
  - [ ] Add `Table.localOnly(trainingBreakdownLocalTable, [...])` with all columns
  - [ ] Add `Table(trainingSessionTable, [...])` with all columns and indexes
  - [ ] Add `Table(trainingBreakdownTable, [...])` with all columns and indexes
- **Test Criteria**:
  - [ ] Run app without errors
  - [ ] Verify tables exist in local SQLite database
  - [ ] Verify `training_breakdown_local` is NOT synced to Supabase
  - [ ] Verify other tables appear in Supabase (if sync enabled)

#### Task 1.2: Create TrainingSessionPersistence service
- **File**: `lib/features/train/data/services/training_session_persistence_service.dart` (new)
- **Status**: ⏳ Pending
- **Changes**:
  - [ ] Create service class
  - [ ] Implement `saveActiveSession(String sessionTempId, String profileId, DateTime startTime)`
  - [ ] Implement `getActiveSession()` returning `Map<String, dynamic>?`
  - [ ] Implement `clearActiveSession()`
  - [ ] Use SharedPreferences for storage
- **Test Criteria**:
  - [ ] Save session metadata, retrieve it successfully
  - [ ] Clear session, verify returns null afterward
  - [ ] Survives app restart

---

### Agent 2: High Frequency Data Service Refactoring ⏳

#### Task 2.1: Refactor HF service for per-rep collection
- **File**: `lib/features/train/data/services/high_frequency_data_collection_service.dart`
- **Status**: ⏳ Pending
- **Changes**:
  - [ ] Add `startCollectingForRep()` method (clears buffer, resets state)
  - [ ] Add `stopCollectingForRep()` method returning `Future<Uint8List?>`
  - [ ] Add `resetForNextRep()` method (clears buffer for next rep)
  - [ ] Add per-rep buffer management (separate from session buffer)
  - [ ] Keep existing `initialize()` and `reset()` for backward compatibility
- **Test Criteria**:
  - [ ] Call `startCollectingForRep()`, add data points, call `stopCollectingForRep()`
  - [ ] Verify compressed blob returned with correct format
  - [ ] Call `resetForNextRep()`, verify buffer cleared
  - [ ] Collect data for 3 reps sequentially, verify each blob independent

#### Task 2.2: Fix pause/resume service data corruption bug
- **File**: `lib/features/device/domain/services/training_pause_resume_service.dart`
- **Status**: ⏳ Pending
- **Changes**:
  - [ ] Remove `pausedDataIndex` field from state (lines 40, 203-204)
  - [ ] Change `resumeStructuredTraining()` to call `_hfDataService.reset()` instead of `resumeFrom()`
  - [ ] Update state `copyWith()` calls to remove `pausedDataIndex`
- **Test Criteria**:
  - [ ] Start rep, background app mid-rep, resume
  - [ ] Verify rep resets cleanly (no mixed data)
  - [ ] Verify temporal blob contains only new attempt data

#### Task 2.3: Add HF service access to TrainingModeController
- **File**: `lib/features/device/presentation/controllers/training_mode_controller.dart`
- **Status**: ⏳ Pending
- **Changes**:
  - [ ] Inject `HighFrequencyDataCollectionService` into controller
  - [ ] Add `void startRepDataCollection()` wrapper method
  - [ ] Add `Future<Uint8List?> stopRepDataCollection()` wrapper method
  - [ ] Add `void resetForNextRep()` wrapper method
- **Test Criteria**:
  - [ ] Call `startRepDataCollection()` from page, verify HF service starts
  - [ ] Call `stopRepDataCollection()`, verify blob returned
  - [ ] Call `resetForNextRep()`, verify HF buffer cleared

---

### Agent 3: Session State Entity Updates ⏳

#### Task 3.1: Add sessionStartTime field
- **Files**:
  - `lib/features/train/domain/entities/training_session_state_entity.dart`
  - `lib/features/train/presentation/controllers/training_session_controller.dart`
- **Status**: ⏳ Pending
- **Changes**:
  - [ ] Add `DateTime? sessionStartTime` field to entity
  - [ ] Update `startTraining()` to set `sessionStartTime: DateTime.now()`
  - [ ] Update `completeCurrentRep()` to preserve `sessionStartTime` (don't reset)
  - [ ] Update `resetToStartOfCurrentRep()` to preserve `sessionStartTime`
  - [ ] Run `dart run build_runner build` to regenerate Freezed code
- **Test Criteria**:
  - [ ] Start training, verify `sessionStartTime` set once
  - [ ] Complete multiple reps, verify `sessionStartTime` unchanged
  - [ ] Verify `repStartTime` resets per-rep

---

## Phase 2: Core Data Collection Implementation
**Sequential after Phase 1 - Agent 4**

### Agent 4: Rep Completion & Data Saving ⏳

#### Task 4.1: Implement breakdown record saving on rep complete
- **File**: `lib/features/train/presentation/pages/structured_training_session_page.dart`
- **Status**: ⏳ Pending
- **Dependencies**: Phase 1 complete
- **Changes**:
  - [ ] Import `dart:convert` for base64Encode
  - [ ] Add helper `(int, int) _calculateSetAndRepIndices(int flatIndex, TrainingProfileEntity profile)`
  - [ ] Update `_handleRepComplete()` to:
    - [ ] Skip rest reps (early return)
    - [ ] Calculate set_index and rep_index BEFORE incrementing
    - [ ] Call `stopRepDataCollection()` to get blob
    - [ ] Convert blob to Base64: `base64Encode(compressedBytes)`
    - [ ] Calculate metrics (duration, max/avg force, time in zone)
    - [ ] Insert to `training_breakdown_local` table
    - [ ] Call `resetForNextRep()`
- **Test Criteria**:
  - [ ] Complete work rep (left/right), verify record in `training_breakdown_local`
  - [ ] Complete rest rep, verify NO record saved
  - [ ] Verify `set_index` and `rep_index` correct
  - [ ] Verify `temporal_blob_data` is Base64 string

#### Task 4.2: Skip button saves failed rep
- **File**: `lib/features/train/presentation/pages/structured_training_session_page.dart`
- **Status**: ⏳ Pending
- **Dependencies**: Task 4.1 complete
- **Changes**:
  - [ ] Update `_handleSkip()` method (lines 436-462)
  - [ ] Check if rest phase: just move to next rep
  - [ ] Check if rep started: `repStartTime != null`
  - [ ] If started: call `_handleRepComplete(isFailed: true)`
  - [ ] If not started: call `_moveToNextRep()` (no record)
- **Test Criteria**:
  - [ ] Skip before reaching 2kg+zone: no record saved
  - [ ] Skip after reaching 2kg+zone: failed record saved
  - [ ] Skip during rest: no record saved

#### Task 4.3: Rest rep handling
- **File**: Already handled in `_handleRepComplete()`
- **Status**: ⏳ Pending
- **Dependencies**: Task 4.1 complete
- **Changes**:
  - [ ] Verify early return for rest reps
  - [ ] Ensure no HF data collection for rest
- **Test Criteria**:
  - [ ] Run session with rest periods
  - [ ] Verify only work reps have database records
  - [ ] Verify rest periods have NO records

---

## Phase 3: Session Save/Discard Flow
**Sequential after Phase 2 - Agent 5**

### Agent 5: Save Page Implementation ⏳

#### Task 5.1: Create TrainingSessionSavePage UI
- **File**: `lib/features/train/presentation/pages/training_session_save_page.dart` (new)
- **Status**: ⏳ Pending
- **Dependencies**: Phase 2 complete
- **Changes**:
  - [ ] Create new page widget
  - [ ] Show session summary (sets completed, reps completed, duration)
  - [ ] Add Save button (calls `_saveSession()`)
  - [ ] Add Discard button (calls `_discardSession()`)
  - [ ] Use `UnifiedBottomBar.saveOrDiscard()` for bottom buttons
- **Test Criteria**:
  - [ ] Navigate to save page after training complete
  - [ ] Verify summary displays correct data
  - [ ] Buttons are responsive

#### Task 5.2: Implement save transaction
- **File**: `lib/features/train/presentation/pages/training_session_save_page.dart`
- **Status**: ⏳ Pending
- **Dependencies**: Task 5.1 complete
- **Changes**:
  - [ ] Import `uuid` package and `dart:convert`
  - [ ] Implement `_saveSession()` method:
    - [ ] Calculate `completed_reps` from local table count
    - [ ] Calculate `completed_sets` using helper
    - [ ] Calculate `actual_duration_seconds`
    - [ ] Check `all_reps_completed` flag
    - [ ] Get device snapshot
    - [ ] Wrap in `db.transaction(() async { ... })`
    - [ ] Generate session UUID
    - [ ] Insert `training_session` record
    - [ ] Query `training_breakdown_local` records
    - [ ] Loop and insert to `training_breakdown` with UUIDs
    - [ ] Delete from `training_breakdown_local` INSIDE transaction
  - [ ] Clear SharedPreferences after transaction
  - [ ] Navigate back
- **Test Criteria**:
  - [ ] Save session, verify `training_session` record in Supabase
  - [ ] Verify all `training_breakdown` records in Supabase
  - [ ] Verify `training_breakdown_local` cleared
  - [ ] Verify SharedPreferences cleared
  - [ ] PowerSync automatically uploads data

#### Task 5.3: Implement discard flow
- **File**: `lib/features/train/presentation/pages/training_session_save_page.dart`
- **Status**: ⏳ Pending
- **Dependencies**: Task 5.1 complete
- **Changes**:
  - [ ] Implement `_discardSession()` method
  - [ ] Delete all `training_breakdown_local` records for session
  - [ ] Clear SharedPreferences
  - [ ] Navigate back
- **Test Criteria**:
  - [ ] Discard session, verify all local data deleted
  - [ ] Verify NO records in Supabase
  - [ ] Verify SharedPreferences cleared

---

## Phase 4: Session Recovery & Error Handling
**Sequential after Phase 3 - Agent 6**

### Agent 6: Resume Session Logic ⏳

#### Task 6.1: Implement session recovery on app restart
- **File**: `lib/features/train/presentation/pages/training_page.dart` or main navigation
- **Status**: ⏳ Pending
- **Dependencies**: Phase 3 complete
- **Changes**:
  - [ ] Check `TrainingSessionPersistence().getActiveSession()` on app launch
  - [ ] If session found, show dialog: "Resume session?" / "Discard?"
  - [ ] If Resume: load profile, navigate to training page
  - [ ] If Discard: delete local records, clear preferences
- **Test Criteria**:
  - [ ] Start session, kill app mid-session
  - [ ] Restart app, verify recovery dialog shown
  - [ ] Choose Resume: verify session continues
  - [ ] Choose Discard: verify data cleaned up

#### Task 6.2: Handle timeout and disconnect exit flows
- **File**: `lib/features/train/presentation/pages/structured_training_session_page.dart`
- **Status**: ⏳ Pending
- **Dependencies**: Task 6.1 complete
- **Changes**:
  - [ ] Update `_handleSessionTimeout()` to clear local data and preferences
  - [ ] Update disconnect exit handler to clear local data and preferences
- **Test Criteria**:
  - [ ] Trigger 10-minute timeout, verify cleanup
  - [ ] Disconnect device and exit, verify cleanup

---

## Phase 5: Metrics Calculation & Polish
**Sequential after Phase 4 - Agent 7**

### Agent 7: Metrics Implementation ⏳

#### Task 7.1: Implement actual force metrics calculation
- **File**: `lib/features/train/domain/services/training_metrics_calculation_service.dart` (new)
- **Status**: ⏳ Pending
- **Dependencies**: Phase 4 complete
- **Changes**:
  - [ ] Create service class
  - [ ] Implement `calculateMaxForce(Uint8List blob)`
  - [ ] Implement `calculateAvgForce(Uint8List blob)`
  - [ ] Implement `calculateTimeAboveTarget(Uint8List blob, double lowerBound)`
  - [ ] Decompress blob, analyze force data
  - [ ] Replace placeholder values in `structured_training_session_page.dart`
- **Test Criteria**:
  - [ ] Complete rep with varying force
  - [ ] Verify max force matches peak value
  - [ ] Verify avg force calculated correctly
  - [ ] Verify time in zone accurate

#### Task 7.2: Completed sets calculation
- **File**: `lib/features/train/presentation/pages/training_session_save_page.dart`
- **Status**: ⏳ Pending
- **Dependencies**: Task 7.1 complete
- **Changes**:
  - [ ] Implement `_calculateCompletedSets(TrainingProfileEntity profile, int finalRepIndex)` helper
  - [ ] Count only fully completed sets (all reps in set done)
  - [ ] Use in `_saveSession()`
- **Test Criteria**:
  - [ ] Complete full set: count = 1
  - [ ] Stop mid-set: count = 0 for that set
  - [ ] Complete 2.5 sets: count = 2

---

## Testing Checklist

### Unit Tests
- [ ] **Phase 1**: Schema tables created correctly
- [ ] **Phase 1**: HF service per-rep collection works
- [ ] **Phase 1**: Session state timestamps correct
- [ ] **Phase 2**: Breakdown records structure valid
- [ ] **Phase 2**: Skip logic saves correct records
- [ ] **Phase 3**: Save transaction is atomic
- [ ] **Phase 3**: Discard cleans up completely
- [ ] **Phase 4**: Recovery dialog shows correctly
- [ ] **Phase 5**: Metrics calculated accurately

### Integration Tests
- [ ] **Full save flow**: Start → Complete reps → Save → Verify Supabase sync
- [ ] **Discard flow**: Start → Complete reps → Discard → Verify cleanup
- [ ] **Recovery flow**: Start → Kill app → Restart → Resume successfully
- [ ] **Recovery discard**: Start → Kill app → Restart → Discard successfully
- [ ] **Background pause/resume**: Background mid-rep → Resume → No data corruption
- [ ] **Disconnect/reconnect**: Disconnect → Reconnect → Continue session
- [ ] **Timeout handling**: Wait 10 minutes → Verify session ended

### Manual Testing on Device
- [ ] Test with real BLE device
- [ ] Test with actual training session (15+ reps)
- [ ] Verify PowerSync uploads to Supabase
- [ ] Test offline mode (save without internet)
- [ ] Verify data integrity after sync

---

## File Inventory

### New Files Created
1. `lib/features/train/data/services/training_session_persistence_service.dart`
2. `lib/features/train/presentation/pages/training_session_save_page.dart`
3. `lib/features/train/domain/services/training_metrics_calculation_service.dart`
4. `docs/training_session_implementation_tracker.md` (this file)

### Modified Files
1. `lib/models/schema.dart`
2. `lib/features/train/data/services/high_frequency_data_collection_service.dart`
3. `lib/features/device/domain/services/training_pause_resume_service.dart`
4. `lib/features/device/presentation/controllers/training_mode_controller.dart`
5. `lib/features/train/domain/entities/training_session_state_entity.dart`
6. `lib/features/train/presentation/controllers/training_session_controller.dart`
7. `lib/features/train/presentation/pages/structured_training_session_page.dart`
8. `lib/features/train/presentation/pages/training_page.dart` (or main navigation)

---

## Notes & Decisions

### Architectural Decisions
- **PowerSync stays active**: No need to pause sync during training (local-only table never syncs)
- **Transaction required**: All save operations wrapped in transaction for atomicity
- **UUIDs via Flutter**: Using `Uuid().v4()` not SQL `randomblob()` for proper format
- **Per-rep HF collection**: Each work rep gets its own compressed blob
- **No fallback mechanisms**: Fail fast with clear errors (per CLAUDE.md)

### Known Issues/Risks
- Need to test PowerSync schema migration in dev environment
- Database reset required in dev (acceptable per CLAUDE.md)
- Manual testing required with real BLE device

### Future Enhancements (Out of Scope)
- Analytics dashboard for session data
- Export session data to CSV
- Session comparison features
- Progressive session difficulty recommendations

---

## Completion Criteria

### Phase 1 Done When:
✅ All 3 agents complete tasks
✅ Schema tables exist in SQLite
✅ HF service refactored for per-rep collection
✅ Session state has both timestamps

### Phase 2 Done When:
✅ Agent 4 completes all tasks
✅ Breakdown records save for work reps
✅ Skip button logic correct
✅ Rest reps filtered out

### Phase 3 Done When:
✅ Agent 5 completes all tasks
✅ Save page UI functional
✅ Save transaction works atomically
✅ Discard flow cleans up completely

### Phase 4 Done When:
✅ Agent 6 completes all tasks
✅ Session recovery dialog works
✅ Timeout/disconnect cleanup works

### Phase 5 Done When:
✅ Agent 7 completes all tasks
✅ Metrics calculated accurately
✅ Completed sets counted correctly

### Project Done When:
✅ All phases complete
✅ All tests pass
✅ Manual device testing successful
✅ PowerSync syncs to Supabase
✅ No data corruption issues

---

**Last Updated**: 2025-10-08
**Next Review**: After Phase 1 completion
