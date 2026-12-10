import '../../domain/entities/training_history_read_entity.dart';
import '../../domain/repositories/training_history_repository.dart';
import '../datasources/training_history_local_datasource.dart';

class TrainingHistoryRepositoryImpl implements TrainingHistoryRepository {
  TrainingHistoryRepositoryImpl(this._localDataSource);

  final TrainingHistoryLocalDataSource _localDataSource;

  @override
  Stream<SessionsRead> watchSessions(String userId) =>
      _localDataSource.watchSessions(userId);

  @override
  Future<SessionsRead> getSessions(String userId) =>
      _localDataSource.getSessions(userId);

  @override
  Future<SessionsPage> getSessionsPage(
    String userId,
    SessionsPageQuery query,
  ) =>
      _localDataSource.getSessionsPage(userId, query);

  @override
  Future<BreakdownsRead> getBreakdowns(
    String userId,
    List<String> sessionIds,
  ) =>
      _localDataSource.getBreakdowns(userId, sessionIds);
}
