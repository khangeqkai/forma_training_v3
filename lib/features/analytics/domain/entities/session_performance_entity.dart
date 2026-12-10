import '../services/rep_hand_resolver.dart';

/// One work rep of a session, as it was recorded.
class RepPerformance {
  const RepPerformance({
    required this.setNumber,
    required this.repNumber,
    required this.hand,
    required this.avgForceKg,
    required this.durationSeconds,
    required this.timeAboveTargetSeconds,
    required this.outcome,
  });

  /// 1-based set number.
  final int setNumber;

  /// 1-based position among the work reps of its set (rests not counted).
  final int repNumber;
  final TrainingHand hand;

  /// Null when the rep has no force reading (skipped before it started).
  final double? avgForceKg;
  final double durationSeconds;
  final double timeAboveTargetSeconds;

  /// 'success', 'failed_low_force', 'skipped' or 'abandoned'.
  final String outcome;

  bool get isSuccess => outcome == 'success';
  bool get isFailed => outcome.contains('failed');
  /// Abandoned (ended mid-rep) counts as skipped, as in the saved summary.
  bool get isSkipped => outcome == 'skipped' || outcome == 'abandoned';
}

/// How one hand did in a session.
class HandPerformance {
  const HandPerformance({
    required this.avgForceKg,
    required this.repsDone,
    required this.repsPlanned,
    required this.failedReps,
    required this.secondsUnderLoad,
  });

  /// Mean of the hand's rep averages; null when no rep has a force reading.
  final double? avgForceKg;

  /// Reps that reached the target.
  final int repsDone;

  /// Work reps for this hand in the session's plan.
  final int repsPlanned;
  final List<RepPerformance> failedReps;

  /// Time spent hanging on this hand (skipped reps not counted).
  final double secondsUnderLoad;
}

/// One set of a session.
class SetPerformance {
  const SetPerformance({
    required this.setNumber,
    required this.reps,
  });

  final int setNumber;
  final List<RepPerformance> reps;

  /// Mean force of the set's reps that have a reading; null when none do.
  double? get avgForceKg {
    final forces = reps
        .where((rep) => !rep.isSkipped)
        .map((rep) => rep.avgForceKg)
        .whereType<double>()
        .toList();
    if (forces.isEmpty) return null;
    return forces.reduce((a, b) => a + b) / forces.length;
  }
}

/// What a structured training session achieved, worked out from its
/// recorded reps and its plan snapshot.
class SessionPerformanceEntity {
  const SessionPerformanceEntity({
    required this.sessionId,
    required this.profileId,
    required this.profileName,
    required this.deviceId,
    required this.completedAt,
    required this.rating,
    required this.onTargetPct,
    required this.left,
    required this.right,
    required this.sets,
    required this.restBetweenSetsSeconds,
    required this.planSignature,
  });

  final String sessionId;

  /// Training profile the session ran; null for sessions saved before the
  /// id was stored. Such sessions cannot be matched to other runs.
  final String? profileId;
  final String profileName;

  /// Device picked when the session was saved; null when none was.
  final String? deviceId;
  final DateTime completedAt;

  /// 'very_easy', 'easy', 'moderate', 'hard' or 'very_hard'.
  final String rating;

  /// Share of work time spent at or above target, 0–100.
  final double onTargetPct;
  final HandPerformance left;
  final HandPerformance right;
  final List<SetPerformance> sets;

  /// Planned rest after the first set; null for a one-set session.
  final int? restBetweenSetsSeconds;

  /// The plan the session ran (see WorkoutPlanSignature).
  final String planSignature;

  HandPerformance hand(TrainingHand hand) =>
      hand == TrainingHand.left ? left : right;

  List<RepPerformance> get reps => sets.expand((set) => set.reps).toList();

  List<RepPerformance> get failedReps =>
      reps.where((rep) => rep.isFailed).toList();

  double get secondsUnderLoad => left.secondsUnderLoad + right.secondsUnderLoad;
}
