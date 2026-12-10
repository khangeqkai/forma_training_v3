import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/entities/training_breakdown_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/training_history_read_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/training_session_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/workout_history_entity.dart';
import 'package:forma_training/features/analytics/domain/repositories/training_history_repository.dart';
import 'package:forma_training/features/analytics/domain/services/fade_analysis_service.dart';
import 'package:forma_training/features/analytics/domain/services/session_performance_calculator.dart';
import 'package:forma_training/features/analytics/domain/usecases/get_workout_history_usecase.dart';

import 'insight_fixtures.dart';

class _FakeRepository implements TrainingHistoryRepository {
  _FakeRepository(this.sessions, this.breakdowns, {this.unreadable = const {}});

  final List<TrainingSessionAnalyticsEntity> sessions;
  final List<TrainingBreakdownAnalyticsEntity> breakdowns;

  /// Sessions whose reps can't be read.
  final Set<String> unreadable;
  List<String>? requestedIds;

  @override
  Future<SessionsPage> getSessionsPage(
          String userId, SessionsPageQuery query) =>
      throw UnimplementedError();

  @override
  Future<SessionsRead> getSessions(String userId) async => SessionsRead(
        sessions: [...sessions]
          ..sort((a, b) => b.completedAt.compareTo(a.completedAt)),
        unreadableCount: 0,
      );

  @override
  Future<BreakdownsRead> getBreakdowns(
      String userId, List<String> sessionIds) async {
    requestedIds = sessionIds;
    return BreakdownsRead(
      reps: breakdowns
          .where((b) =>
              sessionIds.contains(b.sessionId) &&
              !unreadable.contains(b.sessionId))
          .toList(),
      unreadableSessionIds:
          unreadable.where(sessionIds.contains).toSet(),
    );
  }

  @override
  Stream<SessionsRead> watchSessions(String userId) =>
      throw UnimplementedError();
}

DateTime _day(int day) => DateTime(2026, 11, day, 18);

void main() {
  final plan = powerPlan();

  GetWorkoutHistoryUseCase useCase(_FakeRepository repo) =>
      GetWorkoutHistoryUseCase(repo, const SessionPerformanceCalculator());

  group('GetWorkoutHistoryUseCase', () {
    test('finds earlier runs of the same workout on the same edge', () async {
      final sessions = [
        powerSession(id: 'now', completedAt: _day(20)),
        powerSession(id: 'before-1', completedAt: _day(18)),
        powerSession(id: 'before-2', completedAt: _day(10)),
        powerSession(id: 'later', completedAt: _day(25)),
        powerSession(id: 'other-edge', completedAt: _day(19), deviceId: 'd-2'),
        powerSession(
            id: 'other-workout', completedAt: _day(19), profileId: 'p-other'),
      ];
      final repo = _FakeRepository(sessions, [
        for (final s in sessions) ...powerBreakdowns(s.id, plan),
      ]);

      final history = await useCase(repo)(userId: 'u-1', sessionId: 'now');

      expect(history.status, WorkoutHistoryStatus.matched);
      expect(history.earlier.map((r) => r.sessionId), ['before-1', 'before-2']);
      expect(history.previous!.sessionId, 'before-1');
      expect(history.chronological.last.sessionId, 'now');
      expect(repo.requestedIds, ['now', 'before-1', 'before-2']);
    });

    test('an unreadable earlier run is left out and counted', () async {
      final sessions = [
        powerSession(id: 'now', completedAt: _day(20)),
        powerSession(id: 'broken', completedAt: _day(18)),
        powerSession(id: 'before', completedAt: _day(10)),
      ];
      final repo = _FakeRepository(
        sessions,
        [for (final s in sessions) ...powerBreakdowns(s.id, plan)],
        unreadable: {'broken'},
      );

      final history = await useCase(repo)(userId: 'u-1', sessionId: 'now');

      expect(history.earlier.map((r) => r.sessionId), ['before']);
      expect(history.unreadableEarlierCount, 1);
    });

    test('an unreadable current session fails', () async {
      final sessions = [powerSession(id: 'now', completedAt: _day(20))];
      final repo = _FakeRepository(
        sessions,
        powerBreakdowns('now', plan),
        unreadable: {'now'},
      );

      expect(useCase(repo)(userId: 'u-1', sessionId: 'now'),
          throwsFormatException);
    });

    test('keeps at most 5 earlier runs, the latest ones', () async {
      final sessions = [
        powerSession(id: 'now', completedAt: _day(29)),
        for (var d = 1; d <= 8; d++)
          powerSession(id: 'run-$d', completedAt: _day(d)),
      ];
      final repo = _FakeRepository(sessions, [
        for (final s in sessions) ...powerBreakdowns(s.id, plan),
      ]);

      final history = await useCase(repo)(userId: 'u-1', sessionId: 'now');

      expect(history.earlier.map((r) => r.sessionId),
          ['run-8', 'run-7', 'run-6', 'run-5', 'run-4']);
    });

    test('a session without a workout id is not matched by name', () async {
      final sessions = [
        powerSession(id: 'now', completedAt: _day(20), profileId: null),
        powerSession(id: 'same-name', completedAt: _day(18), profileId: null),
      ];
      final repo = _FakeRepository(sessions, [
        for (final s in sessions) ...powerBreakdowns(s.id, plan),
      ]);

      final history = await useCase(repo)(userId: 'u-1', sessionId: 'now');

      expect(history.status, WorkoutHistoryStatus.noWorkoutId);
      expect(history.earlier, isEmpty);
    });

    test('a session saved without an edge is not matched', () async {
      final sessions = [
        powerSession(id: 'now', completedAt: _day(20), deviceId: null),
        powerSession(id: 'before', completedAt: _day(18), deviceId: null),
      ];
      final repo = _FakeRepository(sessions, [
        for (final s in sessions) ...powerBreakdowns(s.id, plan),
      ]);

      final history = await useCase(repo)(userId: 'u-1', sessionId: 'now');

      expect(history.status, WorkoutHistoryStatus.noDevice);
      expect(history.earlier, isEmpty);
    });

    test('a missing session is an error', () async {
      final repo = _FakeRepository(const [], const []);
      expect(useCase(repo)(userId: 'u-1', sessionId: 'gone'), throwsStateError);
    });
  });

  group('FadeAnalysisService', () {
    const calculator = SessionPerformanceCalculator();
    const service = FadeAnalysisService();

    test('measures the drop and spots failures late in the last set', () {
      final session = calculator.calculate(
        powerSession(id: 'now', completedAt: _day(20)),
        powerBreakdowns('now', plan,
            force: (set, _) => set == 3 ? 30.6 : (set == 1 ? 34 : 33),
            failed: {(3, 4), (3, 5), (3, 6)}),
      );
      final sameEarlier = calculator.calculate(
        powerSession(id: 'a', completedAt: _day(15)),
        powerBreakdowns('a', plan, failed: {(3, 6)}),
      );
      final cleanEarlier = calculator.calculate(
        powerSession(id: 'b', completedAt: _day(10)),
        powerBreakdowns('b', plan),
      );

      final fade = service.analyse(session, [sameEarlier, cleanEarlier]);

      expect(fade.forceChangePct, closeTo(-10, 0.01));
      expect(fade.firstSetNumber, 1);
      expect(fade.lastSetNumber, 3);
      expect(fade.failuresInLastSet, isTrue);
      expect(fade.leftFailed.map((r) => r.repNumber), [5]);
      expect(fade.rightFailed.map((r) => r.repNumber), [4, 6]);
      expect(fade.recentRunsCompared, 2);
      expect(fade.recentRunsWithSamePattern, 1);
      expect(fade.restBetweenSetsSeconds, 120);
      expect(fade.heldForce, isFalse);
    });

    test('failures spread over sets are not "in the last set"', () {
      final session = calculator.calculate(
        powerSession(id: 'now', completedAt: _day(20)),
        powerBreakdowns('now', plan, failed: {(1, 2), (3, 1)}),
      );
      expect(service.analyse(session, const []).failuresInLastSet, isFalse);
    });

    test('steady force and no failures counts as held', () {
      final session = calculator.calculate(
        powerSession(id: 'now', completedAt: _day(20)),
        powerBreakdowns('now', plan, force: (set, _) => 34 - set * 0.5),
      );
      final fade = service.analyse(session, const []);
      expect(fade.hasFailures, isFalse);
      expect(fade.heldForce, isTrue);
    });

    test('one set has no set-to-set change', () {
      final onePlan = powerPlan(sets: 1);
      final session = calculator.calculate(
        powerSession(id: 'now', completedAt: _day(20), plan: onePlan),
        powerBreakdowns('now', onePlan, failed: {(1, 6)}),
      );
      final fade = service.analyse(session, const []);
      expect(fade.forceChangePct, isNull);
      expect(fade.failuresInLastSet, isFalse);
      expect(fade.restBetweenSetsSeconds, isNull);
    });

    test('one set without failures is not called held', () {
      final onePlan = powerPlan(sets: 1);
      final session = calculator.calculate(
        powerSession(id: 'now', completedAt: _day(20), plan: onePlan),
        powerBreakdowns('now', onePlan),
      );
      final fade = service.analyse(session, const []);
      expect(fade.hasFailures, isFalse);
      expect(fade.heldForce, isFalse);
    });

    test('a first set averaging 0 kg gives no change', () {
      final session = calculator.calculate(
        powerSession(id: 'now', completedAt: _day(20)),
        powerBreakdowns('now', plan,
            force: (set, _) => set == 1 ? 0 : 30),
      );
      final fade = service.analyse(session, const []);
      expect(fade.forceChangePct, isNotNull);
      expect(fade.forceChangePct!.isFinite, isTrue);
      expect(fade.firstSetNumber, 2);
    });
  });
}
