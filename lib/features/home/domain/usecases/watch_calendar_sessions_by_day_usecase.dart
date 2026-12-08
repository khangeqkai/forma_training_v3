import '../entities/calendar_session_entity.dart';
import '../repositories/calendar_sessions_repository.dart';

/// The user's saved sessions grouped by local calendar day.
class WatchCalendarSessionsByDayUseCase {
  WatchCalendarSessionsByDayUseCase(this._repository);

  final CalendarSessionsRepository _repository;

  /// Emits again whenever a session is saved or deleted.
  Stream<Map<DateTime, List<CalendarSessionEntity>>> call(String userId) {
    return _repository.watchSessions(userId).map((sessions) {
      final byDay = <DateTime, List<CalendarSessionEntity>>{};
      for (final session in sessions) {
        byDay.putIfAbsent(session.day, () => []).add(session);
      }
      return byDay;
    });
  }
}
