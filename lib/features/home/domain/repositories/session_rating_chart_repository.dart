import '../entities/session_rating_chart_data_entity.dart';

/// Repository interface for session rating chart data
abstract class SessionRatingChartRepository {
  /// Fetches session rating distribution for a user within a date range
  Future<SessionRatingChartDataEntity> getSessionRatingDistribution({
    required String userId,
    required SessionRatingDateRange dateRange,
  });
}
