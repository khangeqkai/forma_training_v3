import '../entities/calendar_session_entity.dart';

/// When the user's saved sessions took place, for the home calendar.
abstract class CalendarSessionsRepository {
  /// Emits the user's sessions, and again whenever one is saved or deleted.
  Stream<List<CalendarSessionEntity>> watchSessions(String userId);
}
