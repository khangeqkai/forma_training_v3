import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../../domain/entities/calendar_session_entity.dart';

/// Reads when every saved session (max pull and structured training) took
/// place, from the local database, for the home calendar.
class CalendarSessionsLocalDataSource {
  /// Emits the user's sessions, and again whenever one is saved or deleted.
  Stream<List<CalendarSessionEntity>> watchSessions(String userId) {
    return db.watch(
      '''
      SELECT created_at AS completed_at
      FROM $maxPullSessionsTable
      WHERE user_id = ?
      UNION ALL
      SELECT completed_at
      FROM $trainingSessionTable
      WHERE user_id = ?
      ''',
      parameters: [userId, userId],
    ).map((rows) => rows
        .map((row) => CalendarSessionEntity(
              completedAt:
                  DateTime.parse(row['completed_at'] as String).toLocal(),
            ))
        .toList());
  }
}
