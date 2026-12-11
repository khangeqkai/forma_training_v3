import '../../../analytics/domain/services/rep_hand_resolver.dart';
import '../entities/stats_entities.dart';
import '../entities/stats_inputs.dart';

/// How the user's sessions go against their plan, and which max pull
/// attempt tends to be the strongest.
class SessionHabitsService {
  const SessionHabitsService(
      {RepHandResolver resolver = const RepHandResolver()})
      : _resolver = resolver;

  final RepHandResolver _resolver;

  static const int minRests = 3;
  static const int minFullSessions = 2;

  /// Hands that pulled once say nothing about order, so they are not
  /// counted; this many counted hands are needed.
  static const int minHands = 3;

  SessionHabitsEntity calculate(List<TrainingRun> runs) {
    return SessionHabitsEntity(rests: _rests(runs), length: _length(runs));
  }

  /// [orders]: one per readable test. [leftOut]: tests whose samples could
  /// not be read.
  PullOrderStat? pullOrder(List<PullOrder> orders, int leftOut) {
    final counts = List.filled(4, 0);
    for (final order in orders) {
      for (final (pulls, best) in [
        (order.leftPulls, order.leftBest),
        (order.rightPulls, order.rightBest),
      ]) {
        if (pulls < 2 || best == null) continue;
        counts[(best < 4 ? best : 4) - 1]++;
      }
    }
    final stat = PullOrderStat(counts: counts, leftOut: leftOut);
    return stat.total < minHands ? null : stat;
  }

  /// A skipped rest counts with the time actually rested: cutting rests
  /// short is what this measures. Rests the workout ended during
  /// ("abandoned") are not rests taken.
  RestHabit? _rests(List<TrainingRun> runs) {
    var planned = 0.0;
    var taken = 0.0;
    var count = 0;
    for (final run in runs) {
      final plan = run.session.trainingProfileSnapshot;
      for (final rep in run.reps) {
        if (!rep.isRestRep || rep.repOutcome == 'abandoned') continue;
        final plannedSeconds = _resolver.plannedRep(plan, rep).durationSeconds;
        if (plannedSeconds <= 0) continue;
        planned += plannedSeconds;
        taken += rep.actualDurationSeconds;
        count++;
      }
    }
    if (count < minRests) return null;
    return RestHabit(
      plannedSeconds: planned / count,
      takenSeconds: taken / count,
      rests: count,
    );
  }

  /// Only sessions where every rep was done: one ended early is short for
  /// another reason.
  SessionLengthHabit? _length(List<TrainingRun> runs) {
    final full = runs.where((run) => run.session.allRepsCompleted).toList();
    if (full.length < minFullSessions) return null;
    var planned = 0.0;
    var real = 0.0;
    for (final run in full) {
      planned += run.session.trainingProfileSnapshot.sets
          .expand((set) => set.repetitions)
          .fold<int>(0, (sum, rep) => sum + rep.durationSeconds);
      real += run.session.actualDurationSeconds;
    }
    return SessionLengthHabit(
      plannedSeconds: planned / full.length,
      realSeconds: real / full.length,
      sessions: full.length,
    );
  }
}
