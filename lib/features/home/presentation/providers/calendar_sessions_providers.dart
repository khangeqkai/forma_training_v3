import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/calendar_sessions_local_datasource.dart';
import '../../domain/entities/calendar_session_entity.dart';

part 'calendar_sessions_providers.g.dart';

@riverpod
CalendarSessionsLocalDataSource calendarSessionsLocalDataSource(Ref ref) {
  return CalendarSessionsLocalDataSource();
}

/// The signed-in user's saved sessions grouped by local calendar day.
/// Updates when a session is saved or deleted.
@riverpod
Stream<Map<DateTime, List<CalendarSessionEntity>>> calendarSessionsByDay(
    Ref ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const {});

  return ref
      .watch(calendarSessionsLocalDataSourceProvider)
      .watchSessions(user.id)
      .map((sessions) {
    final byDay = <DateTime, List<CalendarSessionEntity>>{};
    for (final session in sessions) {
      byDay.putIfAbsent(session.day, () => []).add(session);
    }
    return byDay;
  });
}
