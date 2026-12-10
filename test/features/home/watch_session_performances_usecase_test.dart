import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/entities/training_breakdown_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/training_history_read_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/training_session_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/repositories/training_history_repository.dart';
import 'package:forma_training/features/analytics/domain/services/session_performance_calculator.dart';
import 'package:forma_training/features/home/domain/usecases/watch_session_performances_usecase.dart';

import '../analytics/insight_fixtures.dart';

class _Repository implements TrainingHistoryRepository {
  _Repository(
      this.sessions, this.reps, this.unreadableReps, this.unreadableSessions);

  final List<TrainingSessionAnalyticsEntity> sessions;
  final List<TrainingBreakdownAnalyticsEntity> reps;
  final Set<String> unreadableReps;
  final int unreadableSessions;

  @override
  Stream<SessionsRead> watchSessions(String userId) => Stream.value(
      SessionsRead(sessions: sessions, unreadableCount: unreadableSessions));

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

void main() {
  test('a session that can\'t be read is counted, the rest still show',
      () async {
    final plan = powerPlan();
    final now = DateTime(2026, 12, 5, 20);
    final sessions = [
      powerSession(id: 'good', completedAt: DateTime(2026, 12, 5, 18)),
      powerSession(id: 'bad', completedAt: DateTime(2026, 12, 3, 18)),
    ];
    final useCase = WatchSessionPerformancesUseCase(
      _Repository(
        sessions,
        [for (final s in sessions) ...powerBreakdowns(s.id, plan)],
        {'bad'},
        1,
      ),
      const SessionPerformanceCalculator(),
    );

    final recent = await useCase('u1', () => now).first;

    expect(recent.performances.map((p) => p.sessionId), ['good']);
    // One session row unreadable, plus one session with unreadable reps.
    expect(recent.unreadableCount, 2);
  });
}
