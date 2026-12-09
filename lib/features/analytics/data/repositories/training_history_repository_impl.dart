import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/repositories/training_history_repository.dart';
import '../datasources/training_history_local_datasource.dart';

class TrainingHistoryRepositoryImpl implements TrainingHistoryRepository {
  TrainingHistoryRepositoryImpl(this._localDataSource);

  final TrainingHistoryLocalDataSource _localDataSource;

  @override
  Stream<List<TrainingSessionAnalyticsEntity>> watchSessions(String userId) =>
      _localDataSource.watchSessions(userId);

  @override
  Future<List<TrainingSessionAnalyticsEntity>> getSessions(String userId) =>
      _localDataSource.getSessions(userId);

  @override
  Future<List<TrainingBreakdownAnalyticsEntity>> getBreakdowns(
    String userId,
    List<String> sessionIds,
  ) =>
      _localDataSource.getBreakdowns(userId, sessionIds);
}
