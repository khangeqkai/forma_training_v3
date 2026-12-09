import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/temporal_blob_storage_service.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/training_session_state_entity.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import '../../domain/services/structured_training_target_service.dart';
import '../controllers/training_session_controller.dart';
import '../providers/max_pull_data_provider.dart';
import '../utils/structured_session_skip.dart';

/// Writes the breakdown rows of a live structured session and finds the target
/// zone of the rep in progress.
class StructuredRepRecorder {
  StructuredRepRecorder({
    required this.ref,
    required this.profile,
    required this.sessionTempId,
  });

  final WidgetRef ref;
  final TrainingProfileEntity profile;
  final String sessionTempId;
  final StructuredTrainingTargetService _targetService =
      StructuredTrainingTargetService();

  /// The target zone of [currentRep], or null when none can be worked out yet.
  StructuredTrainingTargetZone? targetZoneFor(RepetitionEntity currentRep) {
    // Get max pull statistics if needed for percentage-based modes
    MaxPullStatistics? maxPullStats;
    if (profile.targetPowerMode == TargetPowerMode.percentMaxPull ||
        profile.targetPowerMode == TargetPowerMode.percentTodaysMaxPull) {
      final maxPullStatsAsync =
          ref.read(maxPullStatisticsByDeviceProvider(profile.deviceId));

      // NO-FALLBACK: never substitute a fabricated default max pull. The entry
      // gate (training_page.dart) already blocks the no-data case with an
      // explicit "Max Pull Required" dialog. On a transient fetch error or
      // while loading, leave stats null → no target zone (handled below)
      // instead of training against a fake 40 kg target.
      maxPullStats = maxPullStatsAsync.when(
        data: (stats) => stats,
        loading: () => null,
        error: (_, __) => null,
      );
    }

    return _targetService.calculateTargetZone(
      repetition: currentRep,
      targetPowerMode: profile.targetPowerMode,
      maxPullStats: maxPullStats,
      currentHandType: currentRep.type,
    );
  }

  /// Saves a finished work rep. Returns false when no force data was
  /// collected, in which case nothing is written.
  Future<bool> saveCompletedRep({
    required bool isFailed,
    required TrainingSessionStateEntity sessionState,
    required RepetitionEntity currentRep,
  }) async {
    // ✅ CRITICAL: Calculate set/rep indices BEFORE incrementing currentRepIndex
    final (setIndex, repIndex) = StructuredSessionRows.setAndRepIndices(
      sessionState.currentRepIndex,
      profile,
    );

    // Convert to 1-based indexing for database (user-friendly)
    final setIndexDB = setIndex + 1;
    final repIndexDB = repIndex + 1;

    debugPrint(
        '✅ [RepComplete] Saving breakdown: set=$setIndexDB, rep=$repIndexDB, outcome=${isFailed ? "failed" : "success"}');

    // ✅ CRITICAL: Stop HF data collection and get metrics BEFORE getting compressed blob
    final trainingController =
        ref.read(trainingModeControllerProvider.notifier);

    // Calculate force metrics from HF data BEFORE stopping collection (which clears the buffer)
    final maxForce = trainingController.getRepMaxForce();
    final avgForce = trainingController.getRepAvgForce();

    // Calculate target zone to get lower bound (target - 10%)
    final targetZone = targetZoneFor(currentRep);

    // Calculate time spent above lower bound (not target value!)
    final lowerBoundKg = targetZone?.lowerBound ?? 0.0;
    final timeAboveLowerBound =
        trainingController.getTimeAboveTarget(lowerBoundKg);

    debugPrint(
        '📊 [RepComplete] Metrics: max=${maxForce.toStringAsFixed(1)} kg, avg=${avgForce.toStringAsFixed(1)} kg, timeAboveLowerBound=$timeAboveLowerBound s (lowerBound=${lowerBoundKg.toStringAsFixed(1)} kg)');

    // Now get compressed blob (this will clear the buffer)
    final compressedBytes = await trainingController.stopRepDataCollection();

    if (compressedBytes == null) {
      debugPrint('❌ [RepComplete] No HF data collected - skipping save');
      return false;
    }

    // ✅ CRITICAL: Apply complete storage pipeline: RLE-Delta → Zstd → Base64
    final base64Blob =
        await TemporalBlobStorageService.prepareForStorage(compressedBytes);

    // Calculate rep duration from sample count (60Hz sample rate)
    // This is more accurate than wall-clock time as it only counts actual pulling time
    final sampleCount = trainingController.getRepSampleCount();
    final repDuration = double.parse((sampleCount / 60.0).toStringAsFixed(1));

    debugPrint(
        '⏱️ [RepComplete] Duration calculation: $sampleCount samples ÷ 60Hz = ${repDuration}s');

    // ✅ Save to training_breakdown_local
    try {
      await _insertWorkRep(
        setIndexDB: setIndexDB,
        repIndexDB: repIndexDB,
        duration: repDuration,
        maxForce: maxForce,
        avgForce: avgForce,
        timeAboveTarget: timeAboveLowerBound,
        outcome: isFailed ? 'failed_low_force' : 'success',
        base64Blob: base64Blob,
        startedAt: sessionState.repStartTime!,
      );

      debugPrint('✅ [RepComplete] Breakdown saved successfully to local table');
    } catch (e) {
      debugPrint('❌ [RepComplete] Failed to save breakdown: $e');
    }

    // ✅ Reset HF service for next rep
    trainingController.resetForNextRep();
    return true;
  }

  /// Saves the rep or rest in progress when the user leaves the workout.
  Future<void> saveAbandonedRepIfNeeded() async {
    final sessionState =
        ref.read(trainingSessionControllerProvider(profile.id));
    final currentRep = sessionState.currentRepetition;

    // Handle rest period abandonment
    if (sessionState.isInRestPhase && currentRep?.type == RepetitionType.rest) {
      debugPrint(
          '💤 [BackPress] Rest period abandoned - saving partial rest record');
      await saveRest();
      return;
    }

    // Only save work rep if:
    // 1. There's a current rep
    // 2. It's not a rest rep
    // 3. The rep has started (repStartTime is not null)
    if (currentRep == null ||
        currentRep.type == RepetitionType.rest ||
        sessionState.repStartTime == null) {
      debugPrint('⏭️ [BackPress] No work rep in progress - nothing to save');
      return;
    }

    debugPrint('💾 [BackPress] Saving abandoned rep');

    // Calculate set/rep indices
    final (setIndex, repIndex) = StructuredSessionRows.setAndRepIndices(
      sessionState.currentRepIndex,
      profile,
    );

    // Convert to 1-based indexing for database
    final setIndexDB = setIndex + 1;
    final repIndexDB = repIndex + 1;

    // Get HF data if available
    final trainingController =
        ref.read(trainingModeControllerProvider.notifier);

    // Calculate force metrics from HF data BEFORE stopping collection
    final maxForce = trainingController.getRepMaxForce();
    final avgForce = trainingController.getRepAvgForce();

    // Calculate target zone to get lower bound (target - 10%)
    final targetZone = targetZoneFor(currentRep);

    // Calculate time spent above lower bound (not target value!)
    final lowerBoundKg = targetZone?.lowerBound ?? 0.0;
    final timeAboveLowerBound =
        trainingController.getTimeAboveTarget(lowerBoundKg);

    // Get compressed blob
    final compressedBytes = await trainingController.stopRepDataCollection();

    // Calculate rep duration with 1 decimal precision
    final repDurationMillis =
        DateTime.now().difference(sessionState.repStartTime!).inMilliseconds;
    final repDuration =
        double.parse((repDurationMillis / 1000).toStringAsFixed(1));

    // Save to database with 'abandoned' status
    try {
      // Apply complete storage pipeline: RLE-Delta → Zstd → Base64
      final base64Blob = compressedBytes != null
          ? await TemporalBlobStorageService.prepareForStorage(compressedBytes)
          : null;

      await _insertWorkRep(
        setIndexDB: setIndexDB,
        repIndexDB: repIndexDB,
        duration: repDuration,
        maxForce: maxForce,
        avgForce: avgForce,
        timeAboveTarget: timeAboveLowerBound,
        outcome: 'abandoned', // New status for abandoned reps
        base64Blob: base64Blob,
        startedAt: sessionState.repStartTime!,
      );

      debugPrint(
          '✅ [BackPress] Abandoned rep saved: set=$setIndexDB, rep=$repIndexDB, duration=${repDuration}s');
    } catch (e) {
      debugPrint('❌ [BackPress] Failed to save abandoned rep: $e');
    }
  }

  Future<void> saveRest() async {
    try {
      await StructuredSessionRows.saveCurrentRest(
        sessionTempId: sessionTempId,
        profile: profile,
        state: ref.read(trainingSessionControllerProvider(profile.id)),
      );
    } catch (e) {
      debugPrint('❌ [RestBreakdown] Failed to save rest record: $e');
    }
  }

  Future<void> saveSkippedWorkRep() async {
    final sessionState =
        ref.read(trainingSessionControllerProvider(profile.id));
    final currentRep = sessionState.currentRepetition;
    if (currentRep == null || currentRep.type == RepetitionType.rest) return;

    final (setIndex, repIndex) = StructuredSessionRows.setAndRepIndices(
        sessionState.currentRepIndex, profile);
    try {
      await StructuredSessionRows.saveSkippedWorkRep(
        sessionTempId: sessionTempId,
        setIndexDB: setIndex + 1,
        repIndexDB: repIndex + 1,
      );
    } catch (e) {
      debugPrint('❌ [SkippedWorkRep] Failed to save skipped work rep: $e');
    }
  }

  Future<void> _insertWorkRep({
    required int setIndexDB,
    required int repIndexDB,
    required double duration,
    required double maxForce,
    required double avgForce,
    required double timeAboveTarget,
    required String outcome,
    required String? base64Blob,
    required DateTime startedAt,
  }) async {
    final breakdownId = const Uuid().v4(); // Generate UUID for id column
    await db.execute('''
        INSERT INTO $trainingBreakdownLocalTable
        (id, session_temp_id, set_index, rep_index, rep_type, actual_duration_seconds,
         actual_max_force, actual_avg_force, time_above_target_seconds,
         rep_outcome, temporal_blob_data, started_at, completed_at, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''', [
      breakdownId,
      sessionTempId,
      setIndexDB,
      repIndexDB,
      'work', // rep_type
      duration,
      maxForce,
      avgForce,
      timeAboveTarget,
      outcome,
      base64Blob,
      startedAt.toIso8601String(),
      DateTime.now().toIso8601String(),
      DateTime.now().toIso8601String(),
    ]);
  }
}
