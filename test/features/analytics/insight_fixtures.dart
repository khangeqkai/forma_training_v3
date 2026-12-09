import 'package:forma_training/features/analytics/domain/entities/training_breakdown_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/training_session_analytics_entity.dart';

// A plan shaped like the built-in Power template: each set alternates
// left/right work reps (7 s) with 25 s rests, and a 120 s rest closes every
// set but the last.
TrainingProfileSnapshot powerPlan({
  String? profileId = 'p-power',
  int sets = 3,
  int repsPerSet = 6,
}) {
  return TrainingProfileSnapshot(
    profileId: profileId,
    name: 'Power',
    deviceId: 'd-1',
    targetPowerMode: 'percentMaxPull',
    sets: [
      for (var s = 0; s < sets; s++)
        SetSnapshot(
          id: 'set-$s',
          name: 'Set ${s + 1}',
          orderIndex: s,
          repetitions: [
            for (var r = 0; r < repsPerSet; r++) ...[
              RepSnapshot(
                id: 'w-$s-$r',
                type: r.isEven ? 'left' : 'right',
                durationSeconds: 7,
                targetLoad: 80,
              ),
              if (r < repsPerSet - 1)
                RepSnapshot(id: 'r-$s-$r', type: 'rest', durationSeconds: 25),
            ],
            if (s < sets - 1)
              RepSnapshot(id: 'sr-$s', type: 'rest', durationSeconds: 120),
          ],
        ),
    ],
  );
}

TrainingSessionAnalyticsEntity powerSession({
  required String id,
  required DateTime completedAt,
  String? profileId = 'p-power',
  String? deviceId = 'd-1',
  String rating = 'moderate',
  TrainingProfileSnapshot? plan,
}) {
  return TrainingSessionAnalyticsEntity(
    id: id,
    userId: 'u-1',
    trainingProfileSnapshot: plan ?? powerPlan(profileId: profileId),
    sessionRating: rating,
    deviceSnapshot: deviceId == null
        ? null
        : DeviceSnapshot(
            deviceId: deviceId,
            name: 'Edge 20',
            sizeMm: 20,
            colorHex: '#FFFFFF',
          ),
    completionMap: const [],
    actualDurationSeconds: 600,
    allRepsCompleted: true,
    startedAt: completedAt.subtract(const Duration(minutes: 10)),
    completedAt: completedAt,
    createdAt: completedAt,
  );
}

/// Recorded reps for [plan]: every work rep pulls [force] (set and
/// work-rep number, both 1-based) and succeeds unless listed in [failed] or
/// [skipped] as (set, work-rep number).
List<TrainingBreakdownAnalyticsEntity> powerBreakdowns(
  String sessionId,
  TrainingProfileSnapshot plan, {
  double Function(int set, int rep)? force,
  Set<(int, int)> failed = const {},
  Set<(int, int)> skipped = const {},
}) {
  final at = DateTime(2026, 12, 1, 18);
  final rows = <TrainingBreakdownAnalyticsEntity>[];
  for (var s = 0; s < plan.sets.length; s++) {
    var workNumber = 0;
    final reps = plan.sets[s].repetitions;
    for (var r = 0; r < reps.length; r++) {
      final planned = reps[r];
      final isRest = planned.type == 'rest';
      String outcome = 'completed';
      double? avg;
      var above = 0.0;
      if (!isRest) {
        workNumber++;
        final key = (s + 1, workNumber);
        avg = skipped.contains(key)
            ? null
            : (force?.call(s + 1, workNumber) ?? 30);
        outcome = skipped.contains(key)
            ? 'skipped'
            : failed.contains(key)
                ? 'failed_low_force'
                : 'success';
        above = outcome == 'success' ? 7 : (outcome == 'skipped' ? 0 : 3);
      }
      rows.add(TrainingBreakdownAnalyticsEntity(
        id: '$sessionId-$s-$r',
        userId: 'u-1',
        sessionId: sessionId,
        setIndex: s + 1,
        repIndex: r + 1,
        repType: isRest ? 'rest' : 'work',
        actualDurationSeconds: isRest
            ? planned.durationSeconds.toDouble()
            : (outcome == 'skipped' ? 0 : 7),
        actualMaxForce: avg == null ? null : avg + 2,
        actualAvgForce: avg,
        timeAboveTargetSeconds: above,
        repOutcome: outcome,
        startedAt: at,
        completedAt: at,
        createdAt: at,
      ));
    }
  }
  return rows;
}
