import '../entities/training_breakdown_analytics_entity.dart';
import '../entities/training_session_analytics_entity.dart';

/// The user's structured training history, for views that compare sessions.
abstract class TrainingHistoryRepository {
  /// All sessions, newest first, re-emitted whenever one changes.
  Stream<List<TrainingSessionAnalyticsEntity>> watchSessions(String userId);

  /// All sessions, newest first.
  Future<List<TrainingSessionAnalyticsEntity>> getSessions(String userId);

  /// Recorded reps of the given sessions, without force samples.
  Future<List<TrainingBreakdownAnalyticsEntity>> getBreakdowns(
    String userId,
    List<String> sessionIds,
  );
}
