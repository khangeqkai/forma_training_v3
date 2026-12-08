import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/home/domain/entities/calendar_session_entity.dart';
import 'package:forma_training/features/home/domain/repositories/calendar_sessions_repository.dart';
import 'package:forma_training/features/home/domain/usecases/watch_calendar_sessions_by_day_usecase.dart';

class _FakeRepository implements CalendarSessionsRepository {
  final controller = StreamController<List<CalendarSessionEntity>>();
  String? watchedUserId;

  @override
  Stream<List<CalendarSessionEntity>> watchSessions(String userId) {
    watchedUserId = userId;
    return controller.stream;
  }
}

void main() {
  test('groups sessions by local day and re-emits on change', () async {
    final repository = _FakeRepository();
    final emitted = <Map<DateTime, List<CalendarSessionEntity>>>[];
    final subscription = WatchCalendarSessionsByDayUseCase(repository)('user-1')
        .listen(emitted.add);

    final morning =
        CalendarSessionEntity(completedAt: DateTime(2026, 12, 7, 8));
    final evening =
        CalendarSessionEntity(completedAt: DateTime(2026, 12, 7, 23));
    final nextDay =
        CalendarSessionEntity(completedAt: DateTime(2026, 12, 8, 0, 5));

    repository.controller.add([morning, evening, nextDay]);
    repository.controller.add([]);
    await pumpEventQueue();

    expect(repository.watchedUserId, 'user-1');
    expect(emitted, hasLength(2));
    expect(emitted.first[DateTime(2026, 12, 7)], [morning, evening]);
    expect(emitted.first[DateTime(2026, 12, 8)], [nextDay]);
    expect(emitted.last, isEmpty);

    await subscription.cancel();
  });
}
