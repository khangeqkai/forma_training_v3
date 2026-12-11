import '../../../analytics/domain/entities/training_breakdown_analytics_entity.dart';
import '../../../analytics/domain/repositories/training_history_repository.dart';
import '../../../analytics/domain/services/rep_hand_resolver.dart';
import '../../../analytics/domain/services/session_performance_calculator.dart';
import '../entities/stats_inputs.dart';

/// Streams every training session with its reps and what it achieved.
/// Re-emits whenever a session is saved, edited or deleted.
class WatchTrainingRunsUseCase {
  const WatchTrainingRunsUseCase(
    this._repository,
    this._calculator, {
    RepHandResolver resolver = const RepHandResolver(),
  }) : _resolver = resolver;

  final TrainingHistoryRepository _repository;
  final SessionPerformanceCalculator _calculator;
  final RepHandResolver _resolver;

  Stream<TrainingRuns> call(String userId) {
    return _repository.watchSessions(userId).asyncMap((read) async {
      if (read.sessions.isEmpty) {
        return TrainingRuns(
            runs: const [], unreadableCount: read.unreadableCount);
      }
      final reps = await _repository.getBreakdowns(
        userId,
        read.sessions.map((session) => session.id).toList(),
      );
      final bySession = <String, List<TrainingBreakdownAnalyticsEntity>>{};
      for (final rep in reps.reps) {
        bySession.putIfAbsent(rep.sessionId, () => []).add(rep);
      }
      // One session that can't be read must not take the stats down: it is
      // left out and counted.
      final runs = <TrainingRun>[];
      var unreadable = read.unreadableCount;
      for (final session in read.sessions) {
        if (reps.unreadableSessionIds.contains(session.id)) {
          unreadable++;
          continue;
        }
        final own = (bySession[session.id] ?? [])
          ..sort((a, b) {
            final bySet = a.setIndex.compareTo(b.setIndex);
            return bySet != 0 ? bySet : a.repIndex.compareTo(b.repIndex);
          });
        try {
          // Every rep, rests too, must line up with the plan.
          for (final rep in own) {
            _resolver.plannedRep(session.trainingProfileSnapshot, rep);
          }
          runs.add(TrainingRun(
            session: session,
            performance: _calculator.calculate(session, own),
            reps: own,
          ));
        } on FormatException {
          unreadable++;
        }
      }
      return TrainingRuns(runs: runs, unreadableCount: unreadable);
    });
  }
}
