import '../entities/session_performance_entity.dart';
import 'rep_hand_resolver.dart';

/// Where in a session force dropped and reps failed.
class FadeAnalysisEntity {
  const FadeAnalysisEntity({
    required this.forceChangePct,
    required this.firstSetNumber,
    required this.lastSetNumber,
    required this.leftFailed,
    required this.rightFailed,
    required this.failuresInLastSet,
    required this.lastSetNumberPlanned,
    required this.recentRunsCompared,
    required this.recentRunsWithSamePattern,
    required this.restBetweenSetsSeconds,
  });

  /// Average force of the last set with readings against the first, in %.
  /// Null when fewer than two sets have usable force readings.
  final double? forceChangePct;
  final int firstSetNumber;
  final int lastSetNumber;
  final List<RepPerformance> leftFailed;
  final List<RepPerformance> rightFailed;

  /// True when the session has failed reps and every one is in the planned
  /// last set (needs at least two sets).
  final bool failuresInLastSet;
  final int lastSetNumberPlanned;

  /// How many earlier runs were checked for the same pattern (up to 3).
  final int recentRunsCompared;

  /// Of those, how many also had all their failed reps in the last set.
  final int recentRunsWithSamePattern;
  final int? restBetweenSetsSeconds;

  List<RepPerformance> failedFor(TrainingHand hand) =>
      hand == TrainingHand.left ? leftFailed : rightFailed;

  int get failedCount => leftFailed.length + rightFailed.length;

  bool get hasFailures => failedCount > 0;

  /// No failed reps and force held within [FadeAnalysisService.heldThresholdPct]
  /// from the first set to the last. False when there is no change to judge
  /// (one set, or no usable readings).
  bool get heldForce =>
      !hasFailures &&
      forceChangePct != null &&
      forceChangePct! > -FadeAnalysisService.heldThresholdPct;
}

/// Works out where a session faded, and whether earlier runs did the same.
class FadeAnalysisService {
  const FadeAnalysisService();

  /// A drop smaller than this (in %) counts as holding force.
  static const heldThresholdPct = 5.0;

  /// Earlier runs checked for the same failure pattern.
  static const recentRunsToCompare = 3;

  /// [earlier] is newest first, as in the workout history.
  FadeAnalysisEntity analyse(
    SessionPerformanceEntity session,
    List<SessionPerformanceEntity> earlier,
  ) {
    // A set with no force, or an average of 0, can't be the base of a %.
    final withForce = session.sets.where((set) {
      final kg = set.avgForceKg;
      return kg != null && kg.isFinite && kg > 0;
    }).toList();
    double? change;
    var first = 0;
    var last = 0;
    if (withForce.length >= 2) {
      final a = withForce.first;
      final b = withForce.last;
      first = a.setNumber;
      last = b.setNumber;
      change = (b.avgForceKg! - a.avgForceKg!) / a.avgForceKg! * 100;
    }

    final recent = earlier.take(recentRunsToCompare).toList();
    return FadeAnalysisEntity(
      forceChangePct: change,
      firstSetNumber: first,
      lastSetNumber: last,
      leftFailed: session.left.failedReps,
      rightFailed: session.right.failedReps,
      failuresInLastSet: _failuresInLastSet(session),
      lastSetNumberPlanned: session.sets.length,
      recentRunsCompared: recent.length,
      recentRunsWithSamePattern: recent.where(_failuresInLastSet).length,
      restBetweenSetsSeconds: session.restBetweenSetsSeconds,
    );
  }

  bool _failuresInLastSet(SessionPerformanceEntity run) {
    final failed = run.failedReps;
    if (run.sets.length < 2 || failed.isEmpty) return false;
    return failed.every((rep) => rep.setNumber == run.sets.length);
  }
}
