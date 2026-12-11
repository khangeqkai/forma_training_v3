import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/entities/pull_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/training_breakdown_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/training_session_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/models/temporal_force_data.dart';
import 'package:forma_training/features/analytics/domain/entities/training_history_read_entity.dart';
import 'package:forma_training/features/analytics/domain/repositories/training_history_repository.dart';
import 'package:forma_training/features/analytics/domain/services/rep_hand_resolver.dart';
import 'package:forma_training/features/analytics/domain/services/session_performance_calculator.dart';
import 'package:forma_training/features/stats/domain/entities/stats_entities.dart';
import 'package:forma_training/features/stats/domain/entities/stats_inputs.dart';
import 'package:forma_training/features/stats/domain/services/best_times_service.dart';
import 'package:forma_training/features/stats/domain/services/lifetime_stats_service.dart';
import 'package:forma_training/features/stats/domain/services/pull_order_extractor.dart';
import 'package:forma_training/features/stats/domain/services/records_service.dart';
import 'package:forma_training/features/stats/domain/services/session_habits_service.dart';
import 'package:forma_training/features/stats/domain/usecases/watch_training_runs_usecase.dart';

import '../analytics/insight_fixtures.dart';

TrainingRun run(
  String id,
  DateTime completedAt, {
  String? profileId = 'p-power',
  bool allRepsCompleted = true,
  double actualDurationSeconds = 600,
  double Function(int set, int rep)? force,
  Set<(int, int)> skipped = const {},
  List<TrainingBreakdownAnalyticsEntity> Function(
          List<TrainingBreakdownAnalyticsEntity> reps)?
      editReps,
}) {
  final session = powerSession(
    id: id,
    completedAt: completedAt,
    profileId: profileId,
  ).copyWith(
    allRepsCompleted: allRepsCompleted,
    actualDurationSeconds: actualDurationSeconds,
  );
  var reps = powerBreakdowns(id, session.trainingProfileSnapshot,
      force: force, skipped: skipped);
  if (editReps != null) reps = editReps(reps);
  return TrainingRun(
    session: session,
    performance: const SessionPerformanceCalculator().calculate(session, reps),
    reps: reps,
  );
}

MaxPullStatTest maxPull(
  String id,
  DateTime at, {
  String? deviceId = 'd-1',
  double left = 40,
  double right = 40,
}) =>
    MaxPullStatTest(
      id: id,
      testedAt: at,
      deviceId: deviceId,
      deviceName: deviceId == null ? null : 'Edge 20',
      leftKg: left,
      rightKg: right,
    );

PullEntity pull(int number, HandSelection hand, double maxForce) => PullEntity(
      pullNumber: number,
      hand: hand,
      dataPoints: const [],
      maxForce: maxForce,
      avgForce: maxForce / 2,
      durationMs: 3000,
      startTimestampMs: number * 10000.0,
      endTimestampMs: number * 10000.0 + 3000,
    );

void main() {
  group('LifetimeStatsService', () {
    test('adds up work reps per hand, leaving skipped reps out', () {
      // Power 3×6: 18 work reps of 7 s, alternating left and right.
      final totals = const LifetimeStatsService().calculate([
        run('a', DateTime(2026, 12, 1)).performance,
        run('b', DateTime(2026, 12, 3), skipped: {(1, 2)}).performance,
      ]);
      expect(totals.workoutCount, 2);
      expect(totals.leftReps, 18);
      expect(totals.rightReps, 17);
      expect(totals.secondsUnderLoad, 35 * 7);
      expect(totals.loadKgSeconds, 35 * 7 * 30);
      expect(totals.hasTraining, isTrue);
    });

    test('no sessions is no training', () {
      expect(const LifetimeStatsService().calculate([]).hasTraining, isFalse);
    });
  });

  group('RecordsService', () {
    const service = RecordsService();

    test('highest force comes from tests and reps, with its hand', () {
      final records = service.calculate(
        [
          run('a', DateTime(2026, 12, 1),
              force: (s, r) => s == 2 && r == 2 ? 60 : 30)
        ],
        [maxPull('t', DateTime(2026, 11, 1), left: 55, right: 50)],
      );
      // Rep max force is the fixture's average + 2; set 2 rep 2 is right.
      expect(records.highestForce!.kg, 62);
      expect(records.highestForce!.hand, TrainingHand.right);
      expect(records.highestForce!.at, DateTime(2026, 12, 1));
    });

    test('a tie keeps the earlier record', () {
      final records = service.calculate([], [
        maxPull('new', DateTime(2026, 12, 1), left: 50, right: 0),
        maxPull('old', DateTime(2026, 11, 1), left: 0, right: 50),
      ]);
      expect(records.highestForce!.at, DateTime(2026, 11, 1));
      expect(records.highestForce!.hand, TrainingHand.right);
    });

    test('most repeated needs two runs and names the latest run', () {
      final records = service.calculate([
        run('c', DateTime(2026, 12, 5)),
        run('other', DateTime(2026, 12, 4), profileId: 'p-other'),
        run('b', DateTime(2026, 12, 3)),
        run('a', DateTime(2026, 12, 1)),
      ], []);
      expect(records.mostRepeated!.runs, 3);
      expect(records.mostRepeated!.firstRunAt, DateTime(2026, 12, 1));

      final once = service.calculate([run('a', DateTime(2026, 12, 1))], []);
      expect(once.mostRepeated, isNull);
    });

    test('clean sessions count every-rep-done runs and the best run', () {
      final records = service.calculate([
        run('e', DateTime(2026, 12, 5)),
        run('d', DateTime(2026, 12, 4)),
        run('c', DateTime(2026, 12, 3), allRepsCompleted: false),
        run('b', DateTime(2026, 12, 2)),
        run('a', DateTime(2026, 12, 1)),
      ], []);
      final clean = records.cleanSessions!;
      expect(clean.clean, 4);
      expect(clean.total, 5);
      expect(clean.percent, 80);
      expect(clean.bestRun, 2);
    });

    test('clean sessions wait for three sessions', () {
      final records = service.calculate([
        run('b', DateTime(2026, 12, 2)),
        run('a', DateTime(2026, 12, 1)),
      ], []);
      expect(records.cleanSessions, isNull);
    });

    test('longest on target is the best single rep', () {
      final records = service.calculate([
        run('a', DateTime(2026, 12, 1)),
      ], []);
      expect(records.longestOnTarget!.seconds, 7);
      expect(records.longestOnTarget!.workoutName, 'Power');
    });
  });

  group('BestTimesService', () {
    const service = BestTimesService();
    final now = DateTime(2026, 12, 11, 12);

    test('compares parts of the day against the usual on each edge', () {
      final tests = [
        // Edge 1: evenings strong.
        maxPull('m1', DateTime(2026, 12, 1, 8), left: 40, right: 0),
        maxPull('m2', DateTime(2026, 12, 2, 8), left: 40, right: 0),
        maxPull('e1', DateTime(2026, 12, 1, 19), left: 44, right: 0),
        maxPull('e2', DateTime(2026, 12, 2, 19), left: 44, right: 0),
        // Edge 2 is much stronger, but its tests sit at its own usual.
        maxPull('x1', DateTime(2026, 12, 3, 8), deviceId: 'd-2', left: 80),
        maxPull('x2', DateTime(2026, 12, 4, 19), deviceId: 'd-2', left: 80),
      ];
      final best = service.calculate(tests: tests, activity: [], now: now);
      final timeOfDay = best.timeOfDay!;
      expect(timeOfDay.best, DayPart.evening);
      // Evening: edge 1's 44s against its mean of 42, and edge 2 at its mean.
      expect(timeOfDay.bestPercent,
          closeTo(((2 * 44 / 42 + 1) / 3 - 1) * 100, 0.001));
      expect(timeOfDay.percentBySlot[DayPart.morning],
          closeTo(((2 * 40 / 42 + 1) / 3 - 1) * 100, 0.001));
      expect(timeOfDay.percentBySlot.containsKey(DayPart.morning), isTrue);
    });

    test('needs two slots with two tests each', () {
      final best = service.calculate(tests: [
        maxPull('a', DateTime(2026, 12, 1, 8)),
        maxPull('b', DateTime(2026, 12, 2, 8)),
        maxPull('c', DateTime(2026, 12, 2, 19)),
      ], activity: [], now: now);
      expect(best.timeOfDay, isNull);
    });

    test('tests with no edge, or alone on their edge, are left out', () {
      final best = service.calculate(tests: [
        maxPull('a', DateTime(2026, 12, 1, 8), deviceId: null),
        maxPull('b', DateTime(2026, 12, 2, 8), deviceId: null),
        maxPull('c', DateTime(2026, 12, 2, 19), deviceId: 'd-3'),
      ], activity: [], now: now);
      expect(best.timeOfDay, isNull);
      expect(best.weekday, isNull);
    });

    test('rest days before records are the most common gap', () {
      final tests = [
        maxPull('first', DateTime(2026, 12, 1, 18), left: 40),
        maxPull('r1', DateTime(2026, 12, 4, 18), left: 42), // 2 days off
        maxPull('flat', DateTime(2026, 12, 5, 18), left: 41),
        maxPull('r2', DateTime(2026, 12, 8, 18), left: 43), // 2 days off
        maxPull('r3', DateTime(2026, 12, 9, 18), left: 44), // 0 days off
      ];
      final best = service.calculate(
        tests: tests,
        activity: [for (final t in tests) t.testedAt],
        now: now,
      );
      final rest = best.restBeforeRecord!;
      expect(rest.daysOff, 2);
      expect(rest.matching, 2);
      expect(rest.records, 3);
    });

    test('a training session counts as the day before a record', () {
      final tests = [
        maxPull('first', DateTime(2026, 12, 1, 18), left: 40),
        maxPull('r1', DateTime(2026, 12, 4, 18), left: 42),
        maxPull('r2', DateTime(2026, 12, 8, 18), left: 43),
      ];
      final best = service.calculate(
        tests: tests,
        activity: [
          for (final t in tests) t.testedAt,
          DateTime(2026, 12, 3, 9),
          DateTime(2026, 12, 7, 9),
        ],
        now: now,
      );
      expect(best.restBeforeRecord!.daysOff, 0);
    });

    test('streak counts weeks in a row, now and longest', () {
      final best = service.calculate(tests: [], activity: [
        // Weeks of 2 Nov, 9 Nov, 16 Nov.
        DateTime(2026, 11, 3), DateTime(2026, 11, 12), DateTime(2026, 11, 22),
        // Gap, then weeks of 30 Nov and 7 Dec (this week).
        DateTime(2026, 12, 1), DateTime(2026, 12, 8),
      ], now: now);
      expect(best.streak!.longestWeeks, 3);
      expect(best.streak!.currentWeeks, 2);
    });

    test('a streak that ended last week is still current this week', () {
      final best = service
          .calculate(tests: [], activity: [DateTime(2026, 12, 2)], now: now);
      expect(best.streak!.currentWeeks, 1);
      final lapsed = service
          .calculate(tests: [], activity: [DateTime(2026, 11, 20)], now: now);
      expect(lapsed.streak!.currentWeeks, 0);
    });

    test('most trained weekday counts every session', () {
      final best = service.calculate(tests: [], activity: [
        DateTime(2026, 12, 1), // Tuesday
        DateTime(2026, 12, 8), // Tuesday
        DateTime(2026, 12, 3), // Thursday
      ], now: now);
      expect(best.mostTrainedWeekday, DateTime.tuesday);
    });
  });

  group('SessionHabitsService', () {
    const service = SessionHabitsService();

    test('rests taken against planned, leaving abandoned rests out', () {
      final runs = [
        run('a', DateTime(2026, 12, 1),
            editReps: (reps) => [
                  for (final rep in reps)
                    rep.isRestRep && rep.setIndex == 1
                        ? rep.copyWith(
                            actualDurationSeconds: 20, repOutcome: 'skipped')
                        : rep.isRestRep && rep.setIndex == 3
                            ? rep.copyWith(repOutcome: 'abandoned')
                            : rep,
                ]),
      ];
      final rests = service.calculate(runs).rests!;
      // Set 1: five 25 s rests taken as 20 s, plus its 120 s set rest taken
      // as 20 s. Set 2: five 25 s rests and a 120 s set rest, as planned.
      expect(rests.rests, 12);
      expect(rests.plannedSeconds, (10 * 25 + 2 * 120) / 12);
      expect(rests.takenSeconds, (5 * 20 + 20 + 5 * 25 + 120) / 12);
    });

    test('length uses full workouts only', () {
      final runs = [
        run('a', DateTime(2026, 12, 1), actualDurationSeconds: 900),
        run('b', DateTime(2026, 12, 2), actualDurationSeconds: 1000),
        run('c', DateTime(2026, 12, 3),
            actualDurationSeconds: 100, allRepsCompleted: false),
      ];
      final length = service.calculate(runs).length!;
      // Power 3×6: 18 × 7 s work, 15 × 25 s rests, 2 × 120 s set rests.
      expect(length.plannedSeconds, 18 * 7 + 15 * 25 + 2 * 120);
      expect(length.realSeconds, 950);
      expect(length.sessions, 2);
    });

    test('pull order counts hands with two or more pulls', () {
      final stat = service.pullOrder(const [
        PullOrder(leftPulls: 3, rightPulls: 3, leftBest: 3, rightBest: 2),
        PullOrder(leftPulls: 4, rightPulls: 1, leftBest: 3, rightBest: 1),
        PullOrder(leftPulls: 5, rightPulls: 0, leftBest: 5),
      ], 2)!;
      expect(stat.counts, [0, 1, 2, 1]);
      expect(stat.total, 4);
      expect(stat.winner, 2);
      expect(stat.leftOut, 2);
    });

    test('pull order waits for three hands', () {
      expect(
        service.pullOrder(const [
          PullOrder(leftPulls: 3, rightPulls: 3, leftBest: 1, rightBest: 2),
        ], 0),
        isNull,
      );
    });
  });

  group('pullOrderOf', () {
    test('finds each hand\'s strongest pull among its own, in time order', () {
      final order = pullOrderOf([
        pull(4, HandSelection.right, 50),
        pull(1, HandSelection.left, 40),
        pull(2, HandSelection.right, 45),
        pull(3, HandSelection.left, 48),
        pull(5, HandSelection.left, 48),
      ]);
      expect(order.leftPulls, 3);
      expect(order.leftBest, 2); // the first of the two 48s
      expect(order.rightPulls, 2);
      expect(order.rightBest, 2);
    });

    test('a hand that did not pull has no best', () {
      final order = pullOrderOf([pull(1, HandSelection.left, 40)]);
      expect(order.rightPulls, 0);
      expect(order.rightBest, isNull);
    });
  });

  test('sessions that can\'t be read, or don\'t match their plan, are counted',
      () async {
    final sessions = [
      powerSession(id: 'good', completedAt: DateTime(2026, 12, 5)),
      powerSession(id: 'mismatch', completedAt: DateTime(2026, 12, 4)),
      powerSession(id: 'bad', completedAt: DateTime(2026, 12, 3)),
    ];
    final plan = powerPlan();
    final reps = [
      // Shuffled: each run's reps come back in set and rep order.
      ...powerBreakdowns('good', plan).reversed,
      // A rest recorded where the plan has work.
      for (final rep in powerBreakdowns('mismatch', plan))
        rep.setIndex == 1 && rep.repIndex == 1
            ? rep.copyWith(repType: 'rest')
            : rep,
      ...powerBreakdowns('bad', plan),
    ];
    final runs = await WatchTrainingRunsUseCase(
      _Repository(sessions, reps, {'bad'}, 2),
      const SessionPerformanceCalculator(),
    )('u-1')
        .first;
    expect(runs.runs.map((r) => r.session.id), ['good']);
    expect(runs.unreadableCount, 4);
    final order = [
      for (final r in runs.runs.single.reps) (r.setIndex, r.repIndex)
    ];
    final sorted = [...order]..sort(
        (a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
    expect(order, sorted);
  });
}

class _Repository implements TrainingHistoryRepository {
  _Repository(this.sessions, this.reps, this.unreadableReps, this.unreadable);

  final List<TrainingSessionAnalyticsEntity> sessions;
  final List<TrainingBreakdownAnalyticsEntity> reps;
  final Set<String> unreadableReps;
  final int unreadable;

  @override
  Stream<SessionsRead> watchSessions(String userId) => Stream.value(
      SessionsRead(sessions: sessions, unreadableCount: unreadable));

  @override
  Future<SessionsRead> getSessions(String userId) => throw UnimplementedError();

  @override
  Future<SessionsPage> getSessionsPage(
          String userId, SessionsPageQuery query) =>
      throw UnimplementedError();

  @override
  Future<BreakdownsRead> getBreakdowns(
          String userId, List<String> sessionIds) async =>
      BreakdownsRead(
        reps: reps
            .where((r) =>
                sessionIds.contains(r.sessionId) &&
                !unreadableReps.contains(r.sessionId))
            .toList(),
        unreadableSessionIds: unreadableReps,
      );
}
