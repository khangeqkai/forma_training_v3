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
import '../utils/rep_outcome.dart';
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

  /// The target zone of [currentRep] for saving it. Waits for the max pull
  /// statistics when they are still loading, and throws when the target
  /// can't be worked out: a saved "time above target" must be measured
  /// against the real target, never against 0 kg.
  Future<StructuredTrainingTargetZone> requireTargetZone(
      RepetitionEntity currentRep) async {
    MaxPullStatistics? maxPullStats;
    if (profile.targetPowerMode == TargetPowerMode.percentMaxPull ||
        profile.targetPowerMode == TargetPowerMode.percentTodaysMaxPull) {
      maxPullStats = await ref
          .read(maxPullStatisticsByDeviceProvider(profile.deviceId).future);
    }
    final zone = _targetService.calculateTargetZone(
      repetition: currentRep,
      targetPowerMode: profile.targetPowerMode,
      maxPullStats: maxPullStats,
      currentHandType: currentRep.type,
    );
    if (zone == null) {
      throw StateError('This rep has no target load, so it was not saved');
    }
    return zone;
  }

  /// Saves a finished work rep. Throws when it could not be saved,
  /// including when no force data was collected (a finished rep always has
  /// some); the rep's force data is cleared either way.
  Future<void> saveCompletedRep({
    required RepOutcome outcome,
    required TrainingSessionStateEntity sessionState,
    required RepetitionEntity currentRep,
  }) async {
    final trainingController =
        ref.read(trainingModeControllerProvider.notifier);
    try {
      // ✅ CRITICAL: Calculate set/rep indices BEFORE incrementing currentRepIndex
      final (setIndex, repIndex) = StructuredSessionRows.setAndRepIndices(
        sessionState.currentRepIndex,
        profile,
      );

      // Convert to 1-based indexing for database (user-friendly)
      final setIndexDB = setIndex + 1;
      final repIndexDB = repIndex + 1;

      final targetZone = await requireTargetZone(currentRep);

      // Force metrics come from the HF buffer, which stopping clears.
      final maxForce = trainingController.getRepMaxForce();
      final avgForce = trainingController.getRepAvgForce();
      // Time spent above the lower bound (target - 10%), not the target.
      final timeAboveLowerBound =
          trainingController.getTimeAboveTarget(targetZone.lowerBound);
      // Duration from the sample count (60 Hz): only actual pulling time.
      final sampleCount = trainingController.getRepSampleCount();
      final repDuration =
          double.parse((sampleCount / 60.0).toStringAsFixed(1));

      final compressedBytes = await trainingController.stopRepDataCollection();
      if (compressedBytes == null) {
        throw StateError(
            'No force data was recorded for this rep, so it was not saved');
      }

      // Storage pipeline: RLE-Delta → Zstd → Base64
      final base64Blob =
          await TemporalBlobStorageService.prepareForStorage(compressedBytes);

      await _insertWorkRep(
        setIndexDB: setIndexDB,
        repIndexDB: repIndexDB,
        duration: repDuration,
        maxForce: maxForce,
        avgForce: avgForce,
        timeAboveTarget: timeAboveLowerBound,
        outcome: outcome.storedCode!,
        base64Blob: base64Blob,
        startedAt: sessionState.repStartTime!,
      );
    } finally {
      trainingController.resetForNextRep();
    }
  }

  /// Saves the rep or rest in progress when the user leaves the workout.
  /// Throws when it can't be written.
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

    // Only a rep the user actually pulled is saved. repStartTime is set
    // when the rep is created, not when the pull begins, so the force read
    // from the HF buffer is what says whether it started. A rep never
    // pulled leaves no row: the session just ends before it.
    if (currentRep == null || currentRep.type == RepetitionType.rest) {
      debugPrint('⏭️ [BackPress] No work rep in progress - nothing to save');
      return;
    }
    final trainingController =
        ref.read(trainingModeControllerProvider.notifier);
    final outcome = decideRepOutcome(
      session: sessionState,
      maxForceKg: trainingController.getRepMaxForce(),
      end: RepEnd.workoutEnded,
    );
    if (sessionState.repStartTime == null ||
        outcome == RepOutcome.notRecorded) {
      debugPrint('⏭️ [BackPress] Rep never started - nothing to save');
      trainingController.resetForNextRep();
      return;
    }

    debugPrint('💾 [BackPress] Saving rep as ${outcome.storedCode}');

    // Calculate set/rep indices
    final (setIndex, repIndex) = StructuredSessionRows.setAndRepIndices(
      sessionState.currentRepIndex,
      profile,
    );

    // Convert to 1-based indexing for database
    final setIndexDB = setIndex + 1;
    final repIndexDB = repIndex + 1;

    try {
      final targetZone = await requireTargetZone(currentRep);

      // Force metrics come from the HF buffer, which stopping clears.
      final maxForce = trainingController.getRepMaxForce();
      final avgForce = trainingController.getRepAvgForce();
      // Time spent above the lower bound (target - 10%), not the target.
      final timeAboveLowerBound =
          trainingController.getTimeAboveTarget(targetZone.lowerBound);
      // Duration from the sample count (60 Hz), as completed reps do.
      final repDuration = double.parse(
          (trainingController.getRepSampleCount() / 60.0).toStringAsFixed(1));

      final compressedBytes = await trainingController.stopRepDataCollection();

      // Storage pipeline: RLE-Delta → Zstd → Base64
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
        outcome: outcome.storedCode!,
        base64Blob: base64Blob,
        startedAt: sessionState.repStartTime!,
      );
    } finally {
      trainingController.resetForNextRep();
    }
  }

  /// Saves the rest in progress. Throws when it can't be written.
  Future<void> saveRest() async {
    await StructuredSessionRows.saveCurrentRest(
      sessionTempId: sessionTempId,
      profile: profile,
      state: ref.read(trainingSessionControllerProvider(profile.id)),
    );
  }

  Future<void> saveSkippedWorkRep() async {
    final sessionState =
        ref.read(trainingSessionControllerProvider(profile.id));
    final currentRep = sessionState.currentRepetition;
    if (currentRep == null || currentRep.type == RepetitionType.rest) return;

    final (setIndex, repIndex) = StructuredSessionRows.setAndRepIndices(
        sessionState.currentRepIndex, profile);
    await StructuredSessionRows.saveSkippedWorkRep(
      sessionTempId: sessionTempId,
      setIndexDB: setIndex + 1,
      repIndexDB: repIndex + 1,
    );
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
