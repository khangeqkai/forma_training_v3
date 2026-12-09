import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../entities/training_profile_entity.dart';
import '../services/training_completion_service.dart';
import '../services/training_snapshot_service.dart';
import '../repositories/training_session_save_repository.dart';
import '../../../../core/utils/stored_time.dart';

/// Persists a completed structured training session.
///
/// Builds the completion map, session summary and compact snapshots from the
/// local breakdown records, then delegates all database access to the
/// repository. Device max-pull statistics (which require Riverpod) are gathered
/// by the caller and passed in via [params].
class SaveTrainingSessionUseCase {
  final TrainingSessionSaveRepository repository;

  SaveTrainingSessionUseCase(this.repository);

  /// Saves the session and returns its new id.
  Future<Either<Failure, String>> call(SaveTrainingSessionParams params) async {
    debugPrint('💾 [SaveSession] Starting save transaction...');

    final profile = params.profile;

    // Query local records to get session data
    final recordsResult =
        await repository.getLocalBreakdownRecords(params.sessionTempId);
    if (recordsResult.isLeft) {
      return Left(recordsResult.left);
    }
    final localRecords = recordsResult.right;

    try {
      return await _buildAndPersist(params, profile, localRecords);
    } catch (e) {
      debugPrint('❌ [SaveSession] Failed to save session: $e');
      return Left(DatabaseFailure(
        'Failed to save session: $e',
        'save_session_failed',
      ));
    }
  }

  Future<Either<Failure, String>> _buildAndPersist(
    SaveTrainingSessionParams params,
    TrainingProfileEntity profile,
    List<Map<String, dynamic>> localRecords,
  ) async {
    // Build completion_map for detailed rep-by-rep tracking
    final completionMapJson = TrainingCompletionService.createCompletionMap(
      profile: profile,
      breakdownRecords: localRecords,
    );

    // Calculate session summary from completion_map
    final completedReps = TrainingCompletionService.calculateCompletedReps(
      completionMapJson: completionMapJson,
      profile: profile,
    );
    final totalWorkReps = profile.workRepCount;
    final allRepsCompleted = completedReps >= totalWorkReps;

    // Calculate actual session duration from first rep start to last rep end
    // with 1 decimal precision.
    double sessionDuration = 0.0;
    DateTime? sessionStartTime;
    DateTime? sessionEndTime;

    if (localRecords.isNotEmpty) {
      // Breakdown times are device wall-clock time (see StoredTime).
      final firstRepStart =
          StoredTime.parseWallClock(localRecords.first['started_at'] as String);
      final lastRepEnd = StoredTime.parseWallClock(
          localRecords.last['completed_at'] as String);
      final sessionDurationMillis =
          lastRepEnd.difference(firstRepStart).inMilliseconds;
      sessionDuration =
          double.parse((sessionDurationMillis / 1000).toStringAsFixed(1));
      sessionStartTime = firstRepStart;
      sessionEndTime = lastRepEnd;
      debugPrint(
          '⏱️ [SaveSession] Actual session duration: ${sessionDuration}s (from ${localRecords.length} reps)');
      debugPrint(
          '⏱️ [SaveSession] Session times: start=$sessionStartTime, end=$sessionEndTime');
    } else {
      debugPrint(
          '⚠️ [SaveSession] No breakdown records found - using 0 duration');
    }

    final sessionId = const Uuid().v4();

    debugPrint(
        '📊 [SaveSession] Session summary: completedReps=$completedReps, allRepsCompleted=$allRepsCompleted, duration=${sessionDuration}s, completionMap=$completionMapJson');

    // Build compact array-based device snapshot using pre-fetched max pull stats
    String? deviceSnapshotJson;
    final device = params.device;
    if (device != null) {
      if (params.hasDeviceMaxPullData) {
        debugPrint(
            '📊 [SaveSession] Max pull data for device ${device.nickname}: L=${params.maxLeftKg}, R=${params.maxRightKg}');
      } else {
        debugPrint(
            '⚠️ [SaveSession] No max pull data found for device ${device.nickname}');
      }
      deviceSnapshotJson = TrainingSnapshotService.createDeviceSnapshot(
        device,
        maxLeftKg: params.maxLeftKg,
        maxRightKg: params.maxRightKg,
      );
    }

    // Build compact climbing metrics snapshot (array format)
    final String? climbingMetricsSnapshotJson =
        TrainingSnapshotService.createClimbingMetricsSnapshot(
      weightKg: params.currentWeight,
      boulderingScale: params.boulderingScale,
      boulderingGrade: params.boulderingGrade,
      sportClimbingScale: params.sportClimbingScale,
      sportClimbingGrade: params.sportClimbingGrade,
    );

    // Build compact training profile snapshot (abbreviated keys)
    final trainingProfileSnapshotJson =
        TrainingSnapshotService.createTrainingProfileSnapshot(profile);

    final nowIso = DateTime.now().toIso8601String();

    final persistResult = await repository.persistSession(
      sessionId: sessionId,
      userId: params.userId,
      sessionTempId: params.sessionTempId,
      trainingProfileSnapshotJson: trainingProfileSnapshotJson,
      sessionRating: params.sessionRating,
      deviceSnapshotJson: deviceSnapshotJson,
      notes: params.notes,
      climbingMetricsSnapshotJson: climbingMetricsSnapshotJson,
      completionMapJson: completionMapJson,
      sessionDuration: sessionDuration,
      allRepsCompleted: allRepsCompleted,
      startedAt: sessionStartTime?.toIso8601String() ?? nowIso,
      completedAt: sessionEndTime?.toIso8601String() ?? nowIso,
      breakdownRecords: localRecords,
    );

    return persistResult.fold(
      (failure) {
        debugPrint(
            '❌ [SaveSession] Failed to save session: ${failure.message}');
        return Left(failure);
      },
      (_) {
        debugPrint(
            '✅ [SaveSession] Session saved successfully! PowerSync will auto-upload.');
        return Right(sessionId);
      },
    );
  }
}

class SaveTrainingSessionParams {
  final String userId;
  final String sessionTempId;
  final TrainingProfileEntity profile;
  final TrainingDeviceEntity? device;

  /// Device max-pull stats at save time (gathered by the controller via
  /// Riverpod). When [hasDeviceMaxPullData] is false these are null and the
  /// device snapshot is saved without historical context.
  final double? maxLeftKg;
  final double? maxRightKg;
  final bool hasDeviceMaxPullData;

  final String? sessionRating;
  final String? notes;
  final double? currentWeight;
  final String? boulderingScale;
  final String? boulderingGrade;
  final String? sportClimbingScale;
  final String? sportClimbingGrade;

  SaveTrainingSessionParams({
    required this.userId,
    required this.sessionTempId,
    required this.profile,
    this.device,
    this.maxLeftKg,
    this.maxRightKg,
    this.hasDeviceMaxPullData = false,
    this.sessionRating,
    this.notes,
    this.currentWeight,
    this.boulderingScale,
    this.boulderingGrade,
    this.sportClimbingScale,
    this.sportClimbingGrade,
  });
}
