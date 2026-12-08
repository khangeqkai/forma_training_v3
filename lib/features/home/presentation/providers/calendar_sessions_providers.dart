import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/calendar_sessions_local_datasource.dart';
import '../../data/repositories/calendar_sessions_repository_impl.dart';
import '../../domain/entities/calendar_session_entity.dart';
import '../../domain/repositories/calendar_sessions_repository.dart';
import '../../domain/usecases/watch_calendar_sessions_by_day_usecase.dart';

part 'calendar_sessions_providers.g.dart';

@riverpod
CalendarSessionsLocalDataSource calendarSessionsLocalDataSource(Ref ref) {
  return CalendarSessionsLocalDataSource();
}

@riverpod
CalendarSessionsRepository calendarSessionsRepository(Ref ref) {
  return CalendarSessionsRepositoryImpl(
    ref.watch(calendarSessionsLocalDataSourceProvider),
  );
}

@riverpod
WatchCalendarSessionsByDayUseCase watchCalendarSessionsByDayUseCase(Ref ref) {
  return WatchCalendarSessionsByDayUseCase(
    ref.watch(calendarSessionsRepositoryProvider),
  );
}

/// The signed-in user's saved sessions grouped by local calendar day.
/// Updates when a session is saved or deleted.
@riverpod
Stream<Map<DateTime, List<CalendarSessionEntity>>> calendarSessionsByDay(
    Ref ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const {});

  return ref.watch(watchCalendarSessionsByDayUseCaseProvider)(user.id);
}
