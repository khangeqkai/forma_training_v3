import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/entities/training_breakdown_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/training_session_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/workout_history_entity.dart';
import 'package:forma_training/features/analytics/domain/repositories/training_history_repository.dart';
import 'package:forma_training/features/analytics/domain/services/fade_analysis_service.dart';
import 'package:forma_training/features/analytics/domain/services/session_performance_calculator.dart';
import 'package:forma_training/features/analytics/domain/usecases/get_workout_history_usecase.dart';

import 'insight_fixtures.dart';

class _FakeRepository implements TrainingHistoryRepository {
  _FakeRepository(this.sessions, this.breakdowns);

  final List<TrainingSessionAnalyticsEntity> sessions;
  final List<TrainingBreakdownAnalyticsEntity> breakdowns;
  List<String>? requestedIds;

  @override
  Future<List<TrainingSessionAnalyticsEntity>> getSessions(
          String userId) async =>
      [...sessions]..sort((a, b) => b.completedAt.compareTo(a.completedAt));

  @override
  Future<List<TrainingBreakdownAnalyticsEntity>> getBreakdowns(
      String userId, List<String> sessionIds) async {
    requestedIds = sessionIds;
    return breakdowns.where((b) => sessionIds.contains(b.sessionId)).toList();
  }

  @override
  Stream<List<TrainingSessionAnalyticsEntity>> watchSessions(String userId) =>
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
  });
}
