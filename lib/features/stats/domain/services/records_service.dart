import '../../../analytics/domain/services/rep_hand_resolver.dart';
import '../entities/stats_entities.dart';
import '../entities/stats_inputs.dart';

/// The user's all-time bests, from training sessions and max pull tests.
class RecordsService {
  const RecordsService({RepHandResolver resolver = const RepHandResolver()})
      : _resolver = resolver;

  final RepHandResolver _resolver;

  /// A workout run once is not "most repeated".
  static const int minRuns = 2;

  /// Fewer sessions say little about how often every rep gets done.
  static const int minSessionsForClean = 3;

  /// [runs] newest first.
  RecordsEntity calculate(List<TrainingRun> runs, List<MaxPullStatTest> tests) {
    return RecordsEntity(
      highestForce: _highestForce(runs, tests),
      longestOnTarget: _longestOnTarget(runs),
      mostRepeated: _mostRepeated(runs),
      cleanSessions: _clean(runs),
    );
  }

  ForceRecord? _highestForce(
      List<TrainingRun> runs, List<MaxPullStatTest> tests) {
    ForceRecord? best;
    void consider(ForceRecord candidate) {
      // On a tie the earlier one set the record.
      if (best == null ||
          candidate.kg > best!.kg ||
          (candidate.kg == best!.kg && candidate.at.isBefore(best!.at))) {
        best = candidate;
      }
    }

    for (final test in tests) {
      for (final (hand, kg) in [
        (TrainingHand.left, test.leftKg),
        (TrainingHand.right, test.rightKg),
      ]) {
        if (kg <= 0) continue;
        consider(ForceRecord(
            kg: kg,
            hand: hand,
            deviceName: test.deviceName,
            at: test.testedAt));
      }
    }
    for (final run in runs) {
      for (final rep in run.reps) {
        final kg = rep.actualMaxForce;
        if (!rep.isWorkRep || rep.isSkipped || kg == null || kg <= 0) continue;
        consider(ForceRecord(
          kg: kg,
          hand: _resolver.handOf(run.session.trainingProfileSnapshot, rep),
          deviceName: run.session.deviceSnapshot?.name,
          at: run.session.completedAt,
        ));
      }
    }
    return best;
  }

  OnTargetRecord? _longestOnTarget(List<TrainingRun> runs) {
    OnTargetRecord? best;
    // Oldest first, so a tie keeps the rep that set it.
    for (final run in runs.reversed) {
      for (final rep in run.reps) {
        if (!rep.isWorkRep || rep.isSkipped) continue;
        final seconds = rep.timeAboveTargetSeconds;
        if (seconds <= 0 || (best != null && seconds <= best.seconds)) {
          continue;
        }
        best = OnTargetRecord(
          seconds: seconds,
          workoutName: run.session.trainingProfileSnapshot.name,
          at: run.session.completedAt,
        );
      }
    }
    return best;
  }

  RepeatedWorkout? _mostRepeated(List<TrainingRun> runs) {
    // Runs are newest first: the first run seen of a workout is its latest.
    final byWorkout = <String, List<TrainingRun>>{};
    for (final run in runs) {
      final id = run.session.trainingProfileSnapshot.profileId;
      if (id == null) continue;
      byWorkout.putIfAbsent(id, () => []).add(run);
    }
    List<TrainingRun>? most;
    for (final workoutRuns in byWorkout.values) {
      // Map order is first-seen order, so a tie goes to the workout run
      // most recently.
      if (most == null || workoutRuns.length > most.length) most = workoutRuns;
    }
    if (most == null || most.length < minRuns) return null;
    return RepeatedWorkout(
      name: most.first.session.trainingProfileSnapshot.name,
      runs: most.length,
      firstRunAt: most.last.session.completedAt,
    );
  }

  CleanSessions? _clean(List<TrainingRun> runs) {
    if (runs.length < minSessionsForClean) return null;
    var clean = 0;
    var streak = 0;
    var bestRun = 0;
    for (final run in runs.reversed) {
      if (run.session.allRepsCompleted) {
        clean++;
        streak++;
        if (streak > bestRun) bestRun = streak;
      } else {
        streak = 0;
      }
    }
    return CleanSessions(clean: clean, total: runs.length, bestRun: bestRun);
  }
}
