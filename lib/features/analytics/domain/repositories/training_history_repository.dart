import '../entities/training_history_read_entity.dart';

/// The user's structured training history, for views that compare sessions.
/// Rows that can't be read are counted, not allowed to fail the rest.
abstract class TrainingHistoryRepository {
  /// All sessions, newest first, re-emitted whenever one changes.
  Stream<SessionsRead> watchSessions(String userId);

  /// All sessions, newest first.
  Future<SessionsRead> getSessions(String userId);

  /// One page of the user's sessions, newest first, filtered in the query.
  Future<SessionsPage> getSessionsPage(String userId, SessionsPageQuery query);

  /// Recorded reps of the given sessions, without force samples.
  Future<BreakdownsRead> getBreakdowns(
    String userId,
    List<String> sessionIds,
  );
}
