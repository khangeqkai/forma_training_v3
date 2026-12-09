import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/entities/training_history_read_entity.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../models/training_session_row_parser.dart';

/// Reads the user's structured training history from the local database,
/// without the force-sample blobs, for views that compare sessions.
class TrainingHistoryLocalDataSource {
  static const _sessionColumns = '''
    id, user_id, training_profile_snapshot, session_rating, device_snapshot,
    notes, climbing_metrics_snapshot, completion_map, actual_duration_seconds,
    all_reps_completed, started_at, completed_at, created_at''';

  static const _breakdownColumns = '''
    id, user_id, session_id, set_index, rep_index, rep_type,
    actual_duration_seconds, actual_max_force, actual_avg_force,
    time_above_target_seconds, rep_outcome, started_at, completed_at,
    created_at''';

  /// SQLite allows a limited number of bound values per statement.
  static const _idsPerQuery = 400;

  /// Emits all of the user's sessions, newest first, and again whenever one
  /// is saved, edited or deleted.
  Stream<SessionsRead> watchSessions(String userId) {
    return db.watch(
      'SELECT $_sessionColumns FROM $trainingSessionTable WHERE user_id = ?',
      parameters: [userId],
    ).map(_readSessions);
  }

  /// All of the user's sessions, newest first.
  Future<SessionsRead> getSessions(String userId) async {
    final rows = await db.getAll(
      'SELECT $_sessionColumns FROM $trainingSessionTable WHERE user_id = ?',
      [userId],
    );
    return _readSessions(rows);
  }

  /// Every recorded rep (work and rest) of the given sessions.
  Future<BreakdownsRead> getBreakdowns(
    String userId,
    List<String> sessionIds,
  ) async {
    final result = <TrainingBreakdownAnalyticsEntity>[];
    final unreadable = <String>{};
    for (var start = 0; start < sessionIds.length; start += _idsPerQuery) {
      final ids = sessionIds.sublist(
        start,
        (start + _idsPerQuery).clamp(0, sessionIds.length),
      );
      final marks = List.filled(ids.length, '?').join(', ');
      final rows = await db.getAll(
        '''
        SELECT $_breakdownColumns FROM $trainingBreakdownTable
        WHERE user_id = ? AND session_id IN ($marks)
        ''',
        [userId, ...ids],
      );
      for (final row in rows) {
        try {
          result.add(parseTrainingBreakdownRow(row));
        } on Object {
          unreadable.add(row['session_id'] as String);
        }
      }
    }
    return BreakdownsRead(
      reps: result.where((rep) => !unreadable.contains(rep.sessionId)).toList(),
      unreadableSessionIds: unreadable,
    );
  }

  SessionsRead _readSessions(Iterable<Map<String, dynamic>> rows) {
    final sessions = <TrainingSessionAnalyticsEntity>[];
    var unreadable = 0;
    for (final row in rows) {
      try {
        sessions.add(parseTrainingSessionRow(row));
      } on Object {
        unreadable++;
      }
    }
    return SessionsRead(
      sessions: _newestFirst(sessions),
      unreadableCount: unreadable,
    );
  }

  // Sorted in Dart: stored times mix forms with and without a trailing Z,
  // so text order in SQL is not reliable (see StoredTime).
  List<TrainingSessionAnalyticsEntity> _newestFirst(
      Iterable<TrainingSessionAnalyticsEntity> sessions) {
    return sessions.toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
  }
}
