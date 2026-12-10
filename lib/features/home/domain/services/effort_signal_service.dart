import '../../../analytics/domain/entities/session_performance_entity.dart';
import '../entities/effort_signal_entity.dart';

/// Looks for a workout whose last few runs all felt the same and went the
/// same way, so the user can decide whether to change its load.
///
/// Runs are matched by training profile id and saved device: the same
/// workout on another device feels different. Sessions saved without either
/// cannot be matched and are left out.
class EffortSignalService {
  const EffortSignalService();

  /// Runs in a row needed for a signal.
  static const int runsNeeded = 3;

  /// On-target share every "easy" run must reach.
  static const double easyOnTargetPct = 95;

  /// A "hard" run counts when on-target falls below this or a rep failed.
  static const double hardOnTargetPct = 75;

  /// The latest run must be this recent: older runs say little about how
  /// the workout feels now.
  static const Duration maxAge = Duration(days: 28);

  static const _easyRatings = {'very_easy', 'easy'};
  static const _hardRatings = {'hard', 'very_hard'};

  /// The signal for the workout trained most recently, or null when no
  /// workout's last [runsNeeded] runs agree. The runs must share one plan
  /// (an edit in between starts over) and the latest must be within
  /// [maxAge] of [now].
  EffortSignalEntity? evaluate(
    List<SessionPerformanceEntity> sessions, {
    required DateTime now,
  }) {
    final byWorkout =
        <(String, String), List<SessionPerformanceEntity>>{};
    for (final session in sessions) {
      final id = session.profileId;
      final deviceId = session.deviceId;
      if (id == null || deviceId == null) continue;
      byWorkout.putIfAbsent((id, deviceId), () => []).add(session);
    }

    EffortSignalEntity? best;
    for (final entry in byWorkout.entries) {
      final runs = entry.value
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
      if (runs.length < runsNeeded) continue;
      final latest = runs.take(runsNeeded).toList();
      if (now.difference(latest.first.completedAt) > maxAge) continue;
      final plan = latest.first.planSignature;
      if (latest.any((run) => run.planSignature != plan)) continue;
      final kind = _kindOf(latest);
      if (kind == null) continue;
      if (best == null ||
          latest.first.completedAt.isAfter(best.runs.first.completedAt)) {
        best = EffortSignalEntity(
          kind: kind,
          profileId: entry.key.$1,
          profileName: latest.first.profileName,
          runs: latest,
        );
      }
    }
    return best;
  }

  EffortSignalKind? _kindOf(List<SessionPerformanceEntity> runs) {
    final allEasy = runs.every((run) =>
        _easyRatings.contains(run.rating) &&
        run.onTargetPct >= easyOnTargetPct);
    if (allEasy) return EffortSignalKind.readyForMore;

    final allHard = runs.every((run) =>
        _hardRatings.contains(run.rating) &&
        (run.onTargetPct < hardOnTargetPct || run.failedReps.isNotEmpty));
    if (allHard) return EffortSignalKind.backOff;

    return null;
  }
}
