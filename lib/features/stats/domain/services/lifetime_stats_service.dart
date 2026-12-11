import '../../../analytics/domain/entities/session_performance_entity.dart';
import '../../../analytics/domain/services/rep_hand_resolver.dart';
import '../entities/stats_entities.dart';

/// Adds up every training session's work reps. Skipped reps are left out,
/// the same rule as the hands' time under load.
class LifetimeStatsService {
  const LifetimeStatsService();

  LifetimeTotals calculate(List<SessionPerformanceEntity> performances) {
    var seconds = 0.0;
    var load = 0.0;
    var left = 0;
    var right = 0;
    for (final performance in performances) {
      for (final rep in performance.reps) {
        if (rep.isSkipped) continue;
        seconds += rep.durationSeconds;
        if (rep.hand == TrainingHand.left) {
          left++;
        } else {
          right++;
        }
        final force = rep.avgForceKg;
        if (force != null) load += force * rep.durationSeconds;
      }
    }
    return LifetimeTotals(
      secondsUnderLoad: seconds,
      workoutCount: performances.length,
      leftReps: left,
      rightReps: right,
      loadKgSeconds: load,
    );
  }
}
