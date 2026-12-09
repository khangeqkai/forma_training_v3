import '../../../analytics/domain/entities/session_performance_entity.dart';
import '../entities/training_load_entity.dart';

/// Adds up time under load per hand over rolling 7-day windows.
///
/// Session times are device wall-clock times, so windows are measured on
/// the same clock: the last 7 days are `(now − 7 days, now]`, the window
/// before that `(now − 14 days, now − 7 days]`, and so on. Skipped reps do
/// not count (the foundation leaves them out of `secondsUnderLoad`).
class TrainingLoadService {
  const TrainingLoadService();

  /// Number of earlier 7-day windows shown next to the last 7 days.
  static const int previousWeeks = 6;

  /// How far back [calculate] needs sessions.
  static const Duration lookback = Duration(days: 7 * (previousWeeks + 1));

  TrainingLoadEntity calculate(
    List<SessionPerformanceEntity> sessions,
    DateTime now,
  ) {
    final weekly = List<double>.filled(previousWeeks + 1, 0);
    var left = 0.0;
    var right = 0.0;
    var count = 0;

    for (final session in sessions) {
      final week = _weeksAgo(session.completedAt, now);
      if (week == null) continue;
      weekly[previousWeeks - week] += session.secondsUnderLoad;
      if (week == 0) {
        left += session.left.secondsUnderLoad;
        right += session.right.secondsUnderLoad;
        count++;
      }
    }

    return TrainingLoadEntity(
      leftSeconds: left,
      rightSeconds: right,
      sessionCount: count,
      weeklySeconds: weekly,
    );
  }

  /// 0 for the last 7 days, 1 for the 7 days before, ...; null when outside
  /// the shown windows (or in the future).
  int? _weeksAgo(DateTime completedAt, DateTime now) {
    if (completedAt.isAfter(now)) return null;
    final age = now.difference(completedAt);
    if (age >= lookback) return null;
    // A session exactly 7 days old belongs to the earlier window.
    return age.inMicroseconds ~/ const Duration(days: 7).inMicroseconds;
  }
}
