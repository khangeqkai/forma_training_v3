import '../../../../core/services/local_sync_status.dart';
import '../../domain/entities/session_rating_chart_data_entity.dart';
import '../../domain/repositories/session_rating_chart_repository.dart';
import '../datasources/session_rating_chart_local_datasource.dart';

class SessionRatingChartRepositoryImpl
    implements SessionRatingChartRepository {
  final SessionRatingChartLocalDataSource _localDataSource;
  final LocalSyncStatus _syncStatus;

  const SessionRatingChartRepositoryImpl({
    required SessionRatingChartLocalDataSource localDataSource,
    LocalSyncStatus syncStatus = const LocalSyncStatus(),
  })  : _localDataSource = localDataSource,
        _syncStatus = syncStatus;

  /// Throws [LocalSyncStatus.notSyncedYet] when nothing is found before the
  /// first sync: no sessions yet is not the same as none.
  @override
  Future<SessionRatingChartDataEntity> getSessionRatingDistribution({
    required String userId,
    required SessionRatingDateRange dateRange,
  }) async {
    final data = await _localDataSource.getSessionRatingDistribution(
      userId: userId,
      dateRange: dateRange,
    );
    if (!data.hasData && !_syncStatus.hasSynced) {
      throw LocalSyncStatus.notSyncedYet;
    }
    return data;
  }
}
