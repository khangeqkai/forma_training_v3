# Phase 1 Testing Guide

**Status**: Phase 1 Complete - Ready for Testing
**Date**: 2025-10-08

---

## 🎯 What Was Implemented in Phase 1

### Agent 1: Schema & Database Setup
- ✅ Added 3 new PowerSync tables to schema
- ✅ Created TrainingSessionPersistence service

### Agent 2: HF Service Refactoring
- ✅ Refactored HF service for per-rep data collection
- ✅ Fixed pause/resume data corruption bug
- ✅ Added wrapper methods to TrainingModeController

### Agent 3: Session State Updates
- ✅ Added `sessionStartTime` field to track when session starts
- ✅ Preserved `sessionStartTime` across rep completions

---

## 🧪 Testing Strategy

### Level 1: Build Verification (Quick Smoke Test)
**Estimated Time**: 2-3 minutes

1. **Verify Code Compiles**
   ```bash
   /mnt/c/Windows/System32/cmd.exe /c "flutter analyze"
   ```
   - **Expected**: No errors (warnings OK)
   - **If Failed**: Check error messages, likely missing imports

2. **Run App Without Crashing**
   ```bash
   /mnt/c/Windows/System32/cmd.exe /c "flutter run"
   ```
   - **Expected**: App launches successfully
   - **If Failed**: Check console for runtime errors

---

### Level 2: Database Schema Verification
**Estimated Time**: 5 minutes

#### Test 2.1: PowerSync Tables Created

1. **Launch the app** on your device/emulator
2. **Navigate through the app** (login, home screen)
3. **Check PowerSync logs** in console for table creation messages
4. **Use SQLite browser** (optional):
   - Find app's SQLite database file
   - Open with DB Browser for SQLite
   - Verify these tables exist:
     - `training_breakdown_local`
     - `training_session`
     - `training_breakdown`

**Expected Results**:
```
✅ All 3 tables exist in local SQLite
✅ training_breakdown_local has id, session_temp_id, set_index, rep_index columns
✅ training_session has user_id, training_profile_snapshot, completed_sets columns
✅ training_breakdown has session_id, set_index, rep_index columns
```

#### Test 2.2: Local-Only Table Behavior

1. **Insert test data** into `training_breakdown_local` (via code or SQL):
   ```dart
   await db.execute('''
     INSERT INTO training_breakdown_local
     (session_temp_id, set_index, rep_index, actual_duration_seconds,
      actual_max_force, actual_avg_force, time_above_target_seconds,
      rep_outcome, temporal_blob_data, started_at, completed_at, created_at)
     VALUES
     ('test-session-123', 0, 0, 10, 35.0, 32.5, 10, 'success',
      'dGVzdA==', '2025-01-15T10:00:00', '2025-01-15T10:00:10', '2025-01-15T10:00:10')
   ''');
   ```

2. **Wait 30 seconds** for PowerSync to sync

3. **Check Supabase** (via dashboard or SQL):
   ```sql
   SELECT * FROM training_breakdown_local;
   ```

**Expected Results**:
```
✅ Local SQLite has the record
❌ Supabase does NOT have the record (local-only table)
```

**Why This Matters**: Confirms local-only table never syncs to cloud (critical for privacy during training).

---

### Level 3: TrainingSessionPersistence Service Test
**Estimated Time**: 3 minutes

#### Test 3.1: Save and Retrieve Session Metadata

1. **Add test code** to any page (e.g., training page):
   ```dart
   import '../../../train/data/services/training_session_persistence_service.dart';

   Future<void> _testPersistence() async {
     final persistence = TrainingSessionPersistence();

     // Test save
     await persistence.saveActiveSession(
       sessionTempId: 'test-abc-123',
       profileId: 'profile-456',
       startTime: DateTime.now(),
     );

     // Test retrieve
     final session = await persistence.getActiveSession();
     print('✅ Retrieved session: $session');

     // Test clear
     await persistence.clearActiveSession();
     final cleared = await persistence.getActiveSession();
     print('✅ Cleared session (should be null): $cleared');
   }
   ```

2. **Call `_testPersistence()`** in initState or button press

3. **Check console logs**

**Expected Results**:
```
💾 [TrainingSessionPersistence] Saving active session: tempId=test-abc-123, profileId=profile-456
✅ [TrainingSessionPersistence] Active session saved successfully
📬 [TrainingSessionPersistence] Active session found: tempId=test-abc-123, profileId=profile-456
✅ Retrieved session: {sessionTempId: test-abc-123, profileId: profile-456, startTime: 2025-01-15...}
🧹 [TrainingSessionPersistence] Clearing active session
✅ [TrainingSessionPersistence] Active session cleared
📭 [TrainingSessionPersistence] No active session found
✅ Cleared session (should be null): null
```

#### Test 3.2: Persistence Across App Restarts

1. **Save session** using code above
2. **Kill the app** (force stop)
3. **Restart the app**
4. **Retrieve session** immediately on startup

**Expected Results**:
```
✅ Session data still exists after app restart
✅ SharedPreferences preserved the metadata
```

---

### Level 4: HF Service Per-Rep Collection Test
**Estimated Time**: 5 minutes

#### Test 4.1: Per-Rep Collection Lifecycle

1. **Add test code** to training mode controller or any page:
   ```dart
   import '../../../train/data/services/high_frequency_data_collection_service.dart';

   Future<void> _testPerRepCollection() async {
     final hfService = HighFrequencyDataCollectionService();

     // Initialize
     hfService.initialize(trainingMode: 'structured_training');

     // Simulate Rep 1
     print('🎬 Starting Rep 1 collection');
     hfService.startCollectingForRep();

     // Add some fake data points
     for (int i = 0; i < 100; i++) {
       hfService.addDataPoint(30.0 + i * 0.1, HandSelection.left);
     }

     // Stop and get blob
     final blob1 = await hfService.stopCollectingForRep();
     print('✅ Rep 1 blob size: ${blob1?.length ?? 0} bytes');

     // Reset for Rep 2
     hfService.resetForNextRep();

     // Simulate Rep 2
     print('🎬 Starting Rep 2 collection');
     hfService.startCollectingForRep();

     for (int i = 0; i < 150; i++) {
       hfService.addDataPoint(35.0 + i * 0.05, HandSelection.right);
     }

     final blob2 = await hfService.stopCollectingForRep();
     print('✅ Rep 2 blob size: ${blob2?.length ?? 0} bytes');

     // Verify blobs are different
     print('✅ Rep 1 and Rep 2 are independent: ${blob1 != blob2}');
   }
   ```

2. **Run the test** and check console

**Expected Results**:
```
🎯 [HFDataService] initialize() called with trainingMode: structured_training
✅ [HFDataService] Initialized successfully - trainingMode: structured_training, isInitialized: true
🎬 [HFDataService] Starting per-rep data collection
🎬 Starting Rep 1 collection
🗜️ [HFDataService] Stopping per-rep collection - dataPoints: 100
✅ [HFDataService] Rep data compressed successfully - size: XXX bytes
✅ Rep 1 blob size: XXX bytes
🔄 [HFDataService] Resetting for next rep
🎬 [HFDataService] Starting per-rep data collection
🎬 Starting Rep 2 collection
🗜️ [HFDataService] Stopping per-rep collection - dataPoints: 150
✅ [HFDataService] Rep data compressed successfully - size: YYY bytes
✅ Rep 2 blob size: YYY bytes
✅ Rep 1 and Rep 2 are independent: true
```

**Why This Matters**: Confirms each rep gets its own isolated compressed blob (no data mixing).

---

### Level 5: Pause/Resume Bug Fix Verification
**Estimated Time**: 10 minutes (requires BLE device)

#### Test 5.1: Background Pause Mid-Rep (Data Corruption Fix)

**Setup**:
1. Connect BLE training device
2. Start a structured training session
3. Navigate to a work rep (left or right hand)

**Test Steps**:
1. **Pull the device** to enter target zone (rep starts)
2. **Hold for ~3 seconds** (partial rep completion)
3. **Background the app** (home button or app switcher)
4. **Wait 2 seconds**
5. **Resume the app**

**Expected Results**:
```
⏸️ [TrainingPauseResumeService] Structured training paused at index XXX
📱 [StructuredTraining] App resuming after N seconds
🔄 [StructuredTraining] Resetting current rep to PULL state
▶️ [TrainingPauseResumeService] Structured training resumed with fresh data collection
```

**Visual Verification**:
- ✅ Rep resets to "PULL" state (not mid-hold)
- ✅ Timer resets to 0
- ✅ User must start rep fresh (reach 2kg+zone again)
- ✅ No mixed data from previous attempt

**Previous Bug Behavior** (should NOT happen anymore):
- ❌ Rep continues from where it paused
- ❌ Temporal blob contains mixed data from both attempts

---

### Level 6: Session Start Time Test
**Estimated Time**: 5 minutes (requires BLE device)

#### Test 6.1: Session vs Rep Start Times

1. **Start a structured training session**
2. **Add debug prints** in `structured_training_session_page.dart` after line 96:
   ```dart
   void _startTrainingSession() {
     ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .initialize(widget.profile);

     ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .startTraining();

     // DEBUG: Print timestamps
     final state = ref.read(trainingSessionControllerProvider(widget.profile.id));
     print('🕐 SESSION START TIME: ${state.sessionStartTime}');
     print('🕐 REP START TIME: ${state.repStartTime}');
   }
   ```

3. **After completing 2-3 reps**, add debug print in `_moveToNextRep()`:
   ```dart
   void _moveToNextRep() {
     setState(() {
       _hasReachedThreshold = false;
     });

     ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .completeCurrentRep();

     // DEBUG: Print timestamps after completing rep
     final state = ref.read(trainingSessionControllerProvider(widget.profile.id));
     print('🕐 AFTER REP ${state.currentRepIndex}: SESSION=${state.sessionStartTime}, REP=${state.repStartTime}');

     // ... rest of method
   }
   ```

4. **Run the session** and complete 3 reps

**Expected Results**:
```
🕐 SESSION START TIME: 2025-01-15 10:00:00.123
🕐 REP START TIME: 2025-01-15 10:00:00.123
[Complete Rep 1]
🕐 AFTER REP 1: SESSION=2025-01-15 10:00:00.123, REP=2025-01-15 10:00:15.456
[Complete Rep 2]
🕐 AFTER REP 2: SESSION=2025-01-15 10:00:00.123, REP=2025-01-15 10:00:30.789
[Complete Rep 3]
🕐 AFTER REP 3: SESSION=2025-01-15 10:00:00.123, REP=2025-01-15 10:00:45.012
```

**Verification**:
- ✅ `sessionStartTime` NEVER changes (always original start time)
- ✅ `repStartTime` updates for each new rep
- ✅ Session duration = `DateTime.now() - sessionStartTime` is accurate

---

### Level 7: Controller Wrapper Methods Test
**Estimated Time**: 3 minutes

#### Test 7.1: TrainingModeController HF Wrapper Methods

1. **Add test code** in training page or session page:
   ```dart
   Future<void> _testControllerWrappers() async {
     final trainingController = ref.read(trainingModeControllerProvider.notifier);

     // Test start collection
     print('🎬 Starting rep data collection via controller');
     trainingController.startRepDataCollection();

     // Simulate some time passing with data collection
     await Future.delayed(Duration(seconds: 1));

     // Test stop collection
     print('🛑 Stopping rep data collection via controller');
     final blob = await trainingController.stopRepDataCollection();
     print('✅ Got blob from controller: ${blob?.length ?? 0} bytes');

     // Test reset
     print('🔄 Resetting for next rep via controller');
     trainingController.resetForNextRep();
     print('✅ Controller wrapper methods working');
   }
   ```

2. **Run the test** and check console

**Expected Results**:
```
🎬 Starting rep data collection via controller
🎬 [HFDataService] Starting per-rep data collection
🛑 Stopping rep data collection via controller
🗜️ [HFDataService] Stopping per-rep collection - dataPoints: XXX
✅ [HFDataService] Rep data compressed successfully - size: XXX bytes
✅ Got blob from controller: XXX bytes
🔄 Resetting for next rep via controller
🔄 [HFDataService] Resetting for next rep
✅ Controller wrapper methods working
```

**Why This Matters**: Confirms structured training page can access HF service through controller (needed for Phase 2).

---

## 🚨 Common Issues & Troubleshooting

### Issue 1: Build Runner Errors
**Symptom**: Freezed code generation fails
**Solution**:
```bash
/mnt/c/Windows/System32/cmd.exe /c "dart run build_runner clean"
/mnt/c/Windows/System32/cmd.exe /c "dart run build_runner build --delete-conflicting-outputs"
```

### Issue 2: Tables Not Created
**Symptom**: PowerSync doesn't create new tables
**Solution**:
- Clear app data (Settings → Apps → Your App → Clear Data)
- Restart app
- PowerSync will recreate all tables from schema

### Issue 3: SharedPreferences Not Persisting
**Symptom**: Session metadata lost on app restart
**Solution**:
- Check permissions (Android: WRITE_EXTERNAL_STORAGE)
- Verify SharedPreferences initialization
- Use `await` when saving/loading

### Issue 4: HF Service Not Collecting Data
**Symptom**: `stopCollectingForRep()` returns null
**Solution**:
- Verify `initialize()` called with `trainingMode: 'structured_training'`
- Verify `startCollectingForRep()` called before adding data points
- Check that `_isCollectingForRep` flag is true

---

## ✅ Phase 1 Test Completion Checklist

Before proceeding to Phase 2, verify:

- [ ] **Build**: App compiles without errors
- [ ] **Schema**: All 3 tables exist in SQLite
- [ ] **Local-Only**: `training_breakdown_local` does NOT sync to Supabase
- [ ] **Persistence**: Session metadata survives app restart
- [ ] **Per-Rep Collection**: Each rep gets independent compressed blob
- [ ] **Pause/Resume**: Background pause → resume resets rep cleanly (no data mixing)
- [ ] **Timestamps**: `sessionStartTime` preserved, `repStartTime` resets per-rep
- [ ] **Controller Wrappers**: `startRepDataCollection()`, `stopRepDataCollection()`, `resetForNextRep()` work

---

## 📊 Success Criteria

**Phase 1 is ready for Phase 2 when**:
- ✅ All Level 1-7 tests pass
- ✅ No console errors related to new code
- ✅ App doesn't crash during structured training
- ✅ Database schema matches documentation
- ✅ HF service collects data per-rep (not session-wide)

---

## 🔜 Next Steps After Phase 1 Testing

Once all tests pass:
1. **Commit Phase 1 changes** with message:
   ```
   feat: implement training session data architecture Phase 1

   - Add PowerSync schema for training session tables
   - Create TrainingSessionPersistence service
   - Refactor HF service for per-rep data collection
   - Fix pause/resume data corruption bug
   - Add sessionStartTime to session state

   Phase 1/5 complete - foundation ready for data collection
   ```

2. **Proceed to Phase 2**: Implement breakdown record saving on rep complete

---

**Last Updated**: 2025-10-08
**Next Review**: After Phase 1 testing complete
