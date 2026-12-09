import '../entities/session_performance_entity.dart';
import '../entities/training_breakdown_analytics_entity.dart';
import '../entities/training_session_analytics_entity.dart';
import 'rep_hand_resolver.dart';
import 'training_adherence_calculator_service.dart';
import 'workout_plan_signature.dart';

/// Turns a session and its recorded reps into a [SessionPerformanceEntity].
///
/// Works in kg the athlete actually pulled and in time above target, both of
/// which were measured live, so it holds for every target mode.
class SessionPerformanceCalculator {
  const SessionPerformanceCalculator({
    RepHandResolver resolver = const RepHandResolver(),
  }) : _resolver = resolver;

  final RepHandResolver _resolver;

  SessionPerformanceEntity calculate(
    TrainingSessionAnalyticsEntity session,
    List<TrainingBreakdownAnalyticsEntity> breakdowns,
  ) {
    final profile = session.trainingProfileSnapshot;
    final work = breakdowns.where((b) => b.sessionId == session.id).toList()
      ..sort((a, b) {
        final bySet = a.setIndex.compareTo(b.setIndex);
        return bySet != 0 ? bySet : a.repIndex.compareTo(b.repIndex);
      });
    final workReps = work.where((b) => b.isWorkRep).toList();

    final reps = <RepPerformance>[];
    for (final rep in workReps) {
      final planned = _resolver.plannedRep(profile, rep);
      reps.add(RepPerformance(
        setNumber: rep.setIndex,
        repNumber: _workOrdinal(profile, rep.setIndex, rep.repIndex),
        hand: _resolver.handOfPlanned(planned),
        avgForceKg: rep.actualAvgForce,
        durationSeconds: rep.actualDurationSeconds,
        timeAboveTargetSeconds: rep.timeAboveTargetSeconds,
        outcome: rep.repOutcome,
      ));
    }

    final sets = <SetPerformance>[
      for (var i = 0; i < profile.sets.length; i++)
        SetPerformance(
          setNumber: i + 1,
          reps: reps.where((rep) => rep.setNumber == i + 1).toList(),
        ),
    ];

    return SessionPerformanceEntity(
      sessionId: session.id,
      profileId: profile.profileId,
      profileName: profile.name,
      deviceId: session.deviceSnapshot?.deviceId,
      completedAt: session.completedAt,
      rating: session.sessionRating,
      onTargetPct:
          TrainingAdherenceCalculatorService().calculateOverallAdherence(work),
      left: _hand(profile, reps, TrainingHand.left),
      right: _hand(profile, reps, TrainingHand.right),
      sets: sets,
      restBetweenSetsSeconds: _restBetweenSets(profile),
      planSignature: WorkoutPlanSignature.ofSnapshot(profile),
    );
  }

  HandPerformance _hand(
    TrainingProfileSnapshot profile,
    List<RepPerformance> reps,
    TrainingHand hand,
  ) {
    final own = reps.where((rep) => rep.hand == hand).toList();
    final forces = own
        .where((rep) => !rep.isSkipped)
        .map((rep) => rep.avgForceKg)
        .whereType<double>()
        .toList();
    final planned = profile.sets
        .expand((set) => set.repetitions)
        .where(
            (rep) => rep.type == (hand == TrainingHand.left ? 'left' : 'right'))
        .length;
    return HandPerformance(
      avgForceKg: forces.isEmpty
          ? null
          : forces.reduce((a, b) => a + b) / forces.length,
      repsDone: own.where((rep) => rep.isSuccess).length,
      repsPlanned: planned,
      failedReps: own.where((rep) => rep.isFailed).toList(),
      secondsUnderLoad: own
          .where((rep) => !rep.isSkipped)
          .fold<double>(0, (sum, rep) => sum + rep.durationSeconds),
    );
  }

  /// Position of a rep among the work reps of its set, 1-based.
  int _workOrdinal(
      TrainingProfileSnapshot profile, int setIndex, int repIndex) {
    final repetitions = profile.sets[setIndex - 1].repetitions;
    var ordinal = 0;
    for (var i = 0; i < repIndex; i++) {
      if (repetitions[i].type != 'rest') ordinal++;
    }
    return ordinal;
  }

  int? _restBetweenSets(TrainingProfileSnapshot profile) {
    if (profile.sets.length < 2) return null;
    final first = profile.sets.first.repetitions;
    if (first.isEmpty || first.last.type != 'rest') return null;
    return first.last.durationSeconds;
  }
}
