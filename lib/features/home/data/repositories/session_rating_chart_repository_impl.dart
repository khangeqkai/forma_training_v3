import '../../domain/entities/session_rating_chart_data_entity.dart';
import '../../domain/repositories/session_rating_chart_repository.dart';
import '../datasources/session_rating_chart_remote_datasource.dart';

class SessionRatingChartRepositoryImpl
    implements SessionRatingChartRepository {
  final SessionRatingChartRemoteDataSource _remoteDataSource;

  const SessionRatingChartRepositoryImpl({
    required SessionRatingChartRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<SessionRatingChartDataEntity> getSessionRatingDistribution({
    required String userId,
    required SessionRatingDateRange dateRange,
  }) async {
    return await _remoteDataSource.getSessionRatingDistribution(
      userId: userId,
      dateRange: dateRange,
    );
  }
}
