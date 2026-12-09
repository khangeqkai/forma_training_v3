import 'session_performance_entity.dart';

/// Whether a session could be matched to earlier runs of the same workout.
enum WorkoutHistoryStatus {
  /// Matched by workout and edge; [WorkoutHistoryEntity.earlier] holds the
  /// earlier runs (possibly none).
  matched,

  /// Saved before sessions recorded which workout they ran.
  noWorkoutId,

  /// No edge was picked when the session was saved.
  noDevice,
}

/// A session together with earlier runs of the same workout on the same edge.
class WorkoutHistoryEntity {
  const WorkoutHistoryEntity({
    required this.current,
    required this.earlier,
    required this.status,
    this.unreadableEarlierCount = 0,
  });

  final SessionPerformanceEntity current;

  /// Earlier runs, newest first. Empty unless [status] is matched.
  final List<SessionPerformanceEntity> earlier;
  final WorkoutHistoryStatus status;

  /// Earlier runs left out because their data can't be read.
  final int unreadableEarlierCount;

  /// The run just before [current], if there is one.
  SessionPerformanceEntity? get previous =>
      earlier.isEmpty ? null : earlier.first;

  /// Oldest to newest, ending with [current].
  List<SessionPerformanceEntity> get chronological =>
      [...earlier.reversed, current];
}
