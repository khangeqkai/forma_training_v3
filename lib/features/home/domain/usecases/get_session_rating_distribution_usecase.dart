import '../entities/session_rating_chart_data_entity.dart';
import '../repositories/session_rating_chart_repository.dart';

class GetSessionRatingDistributionUseCase {
  final SessionRatingChartRepository _repository;

  const GetSessionRatingDistributionUseCase(this._repository);

  Future<SessionRatingChartDataEntity> call({
    required String userId,
    required SessionRatingDateRange dateRange,
  }) async {
    return await _repository.getSessionRatingDistribution(
      userId: userId,
      dateRange: dateRange,
    );
  }
}
