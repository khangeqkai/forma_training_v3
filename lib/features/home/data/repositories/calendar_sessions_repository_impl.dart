import '../../domain/entities/calendar_session_entity.dart';
import '../../domain/repositories/calendar_sessions_repository.dart';
import '../datasources/calendar_sessions_local_datasource.dart';

class CalendarSessionsRepositoryImpl implements CalendarSessionsRepository {
  CalendarSessionsRepositoryImpl(this._localDataSource);

  final CalendarSessionsLocalDataSource _localDataSource;

  @override
  Stream<List<CalendarSessionEntity>> watchSessions(String userId) =>
      _localDataSource.watchSessions(userId);
}
