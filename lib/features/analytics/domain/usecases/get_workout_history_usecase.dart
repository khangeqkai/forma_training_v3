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
    final sessions = await _repository.getSessions(userId);
    final matches = sessions.where((s) => s.id == sessionId);
    if (matches.isEmpty) {
      throw StateError('Session $sessionId was not found');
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

    final breakdowns = await _repository.getBreakdowns(
      userId,
      [current.id, ...earlier.map((s) => s.id)],
    );

    return WorkoutHistoryEntity(
      current: _calculator.calculate(current, breakdowns),
      earlier: [for (final s in earlier) _calculator.calculate(s, breakdowns)],
      status: status,
    );
  }
}
