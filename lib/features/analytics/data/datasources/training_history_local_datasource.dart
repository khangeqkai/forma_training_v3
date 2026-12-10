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

  /// Completion time as `YYYY-MM-DD HH:MM:SS` wall-clock text, whatever
  /// form it was stored in (any zone marker ignored, as
  /// [StoredTime.parseWallClock] does): fixed width, so it orders and
  /// compares as time.
  static const _wallClockCompletedAt =
      "substr(replace(completed_at, 'T', ' '), 1, 19)";

  /// The device id from `device_snapshot` (`[id, name, size, colour]`),
  /// stored as JSON text or as JSON text inside a JSON string. Null when
  /// it can't be read, so such a session never matches a device filter.
  static const _snapshotDeviceId = '''
    CASE WHEN json_valid(device_snapshot) THEN
      CASE json_type(device_snapshot)
        WHEN 'array' THEN json_extract(device_snapshot, '\$[0]')
        WHEN 'text' THEN
          CASE WHEN json_valid(json_extract(device_snapshot, '\$'))
            THEN json_extract(json_extract(device_snapshot, '\$'), '\$[0]')
          END
      END
    END''';

  /// One page of the user's sessions, newest first (ties by id, so pages
  /// never repeat or skip one), filtered in SQL.
  Future<SessionsPage> getSessionsPage(
    String userId,
    SessionsPageQuery query,
  ) async {
    final where = <String>['user_id = ?'];
    final args = <Object?>[userId];
    if (query.sessionRating case final rating?) {
      where.add('session_rating = ?');
      args.add(rating);
    }
    if (query.deviceId case final deviceId?) {
      where.add('($_snapshotDeviceId) = ?');
      args.add(deviceId);
    }
    if (query.start case final start?) {
      where.add('$_wallClockCompletedAt >= ?');
      args.add(_wallClockText(start));
    }
    if (query.endExclusive case final end?) {
      where.add('$_wallClockCompletedAt < ?');
      args.add(_wallClockText(end));
    }
    final rows = await db.getAll(
      '''
      SELECT $_sessionColumns FROM $trainingSessionTable
      WHERE ${where.join(' AND ')}
      ORDER BY $_wallClockCompletedAt DESC, id DESC
      LIMIT ? OFFSET ?
      ''',
      [...args, query.limit, query.offset],
    );
    final sessions = <TrainingSessionAnalyticsEntity>[];
    var unreadable = 0;
    for (final row in rows) {
      try {
        sessions.add(parseTrainingSessionRow(row));
      } on Object {
        unreadable++;
      }
    }
    return SessionsPage(
      sessions: sessions,
      unreadableCount: unreadable,
      rowCount: rows.length,
    );
  }

  static String _wallClockText(DateTime time) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${time.year.toString().padLeft(4, '0')}-${two(time.month)}-'
        '${two(time.day)} ${two(time.hour)}:${two(time.minute)}:'
        '${two(time.second)}';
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
