import '../entities/session_performance_entity.dart';
import '../entities/workout_history_entity.dart';
import '../repositories/training_history_repository.dart';
import '../services/session_performance_calculator.dart';

/// Finds a session and the earlier runs of the same workout on the same edge.
///
/// Runs are matched on the workout's id only, never on its name: a renamed
/// or re-created workout with the same name is a different workout.
class GetWorkoutHistoryUseCase {
  const GetWorkoutHistoryUseCase(this._repository, this._calculator);

  /// Earlier runs to compare with (with the session itself, a line of 6).
  static const maxEarlierRuns = 5;

  final TrainingHistoryRepository _repository;
  final SessionPerformanceCalculator _calculator;

  Future<WorkoutHistoryEntity> call({
    required String userId,
    required String sessionId,
  }) async {
    final sessions = (await _repository.getSessions(userId)).sessions;
    final matches = sessions.where((s) => s.id == sessionId);
    if (matches.isEmpty) {
      throw StateError('Session $sessionId was not found or can\'t be read');
    }
    final current = matches.first;
    final profileId = current.trainingProfileSnapshot.profileId;
    final deviceId = current.deviceSnapshot?.deviceId;

    final status = profileId == null
        ? WorkoutHistoryStatus.noWorkoutId
        : deviceId == null
            ? WorkoutHistoryStatus.noDevice
            : WorkoutHistoryStatus.matched;

    // Sessions come newest first, so the first matches are the latest runs.
    final earlier = status != WorkoutHistoryStatus.matched
        ? const []
        : sessions
            .where((s) =>
                s.id != current.id &&
                s.trainingProfileSnapshot.profileId == profileId &&
                s.deviceSnapshot?.deviceId == deviceId &&
                s.completedAt.isBefore(current.completedAt))
            .take(maxEarlierRuns)
            .toList();

    final read = await _repository.getBreakdowns(
      userId,
      [current.id, ...earlier.map((s) => s.id)],
    );
    if (read.unreadableSessionIds.contains(current.id)) {
      throw const FormatException('Some reps of this session can\'t be read');
    }

    // One unreadable earlier run must not block the comparison: it is left
    // out and counted, and the card says so.
    final readable = <SessionPerformanceEntity>[];
    var unreadable = 0;
    for (final run in earlier) {
      if (read.unreadableSessionIds.contains(run.id)) {
        unreadable++;
        continue;
      }
      try {
        readable.add(_calculator.calculate(run, read.reps));
      } on FormatException {
        unreadable++;
      }
    }

    return WorkoutHistoryEntity(
      current: _calculator.calculate(current, read.reps),
      earlier: readable,
      unreadableEarlierCount: unreadable,
      status: status,
    );
  }
}
