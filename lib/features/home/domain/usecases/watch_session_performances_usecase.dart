import '../../../analytics/domain/entities/session_performance_entity.dart';
import '../../../analytics/domain/entities/training_session_analytics_entity.dart';
import '../../../analytics/domain/repositories/training_history_repository.dart';
import '../../../analytics/domain/services/session_performance_calculator.dart';
import '../entities/recent_performances_entity.dart';
import '../services/effort_signal_service.dart';
import '../services/training_load_service.dart';

/// Streams what each recent structured training session achieved, for the
/// Home load and effort cards. Re-emits whenever a session is saved, edited
/// or deleted.
///
/// Only the sessions the cards need are worked out: those inside the load
/// window, plus each workout's latest runs for the effort signal.
class WatchSessionPerformancesUseCase {
  const WatchSessionPerformancesUseCase(this._repository, this._calculator);

  final TrainingHistoryRepository _repository;
  final SessionPerformanceCalculator _calculator;

  Stream<RecentPerformancesEntity> call(
    String userId,
    DateTime Function() now,
  ) {
    return _repository.watchSessions(userId).asyncMap((read) async {
      final needed = selectSessions(read.sessions, now());
      if (needed.isEmpty) {
        return RecentPerformancesEntity(
          performances: const [],
          unreadableCount: read.unreadableCount,
        );
      }
      final reps = await _repository.getBreakdowns(
        userId,
        needed.map((session) => session.id).toList(),
      );
      // One session that can't be read must not take the cards down: it is
      // left out and counted.
      final performances = <SessionPerformanceEntity>[];
      var unreadable = read.unreadableCount;
      for (final session in needed) {
        if (reps.unreadableSessionIds.contains(session.id)) {
          unreadable++;
          continue;
        }
        try {
          performances.add(_calculator.calculate(session, reps.reps));
        } on FormatException {
          unreadable++;
        }
      }
      return RecentPerformancesEntity(
        performances: performances,
        unreadableCount: unreadable,
      );
    });
  }

  /// Sessions inside the load window, plus the latest runs of every
  /// workout. [sessions] are newest first.
  static List<TrainingSessionAnalyticsEntity> selectSessions(
    List<TrainingSessionAnalyticsEntity> sessions,
    DateTime now,
  ) {
    final since = now.subtract(TrainingLoadService.lookback);
    final runsPerProfile = <String, int>{};
    final selected = <TrainingSessionAnalyticsEntity>[];
    for (final session in sessions) {
      final profileId = session.trainingProfileSnapshot.profileId;
      var take = session.completedAt.isAfter(since);
      if (profileId != null) {
        final runs = runsPerProfile[profileId] ?? 0;
        if (runs < EffortSignalService.runsNeeded) take = true;
        runsPerProfile[profileId] = runs + 1;
      }
      if (take) selected.add(session);
    }
    return selected;
  }
}
