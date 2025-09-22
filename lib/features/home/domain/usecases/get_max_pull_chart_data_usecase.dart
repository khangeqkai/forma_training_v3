import '../entities/max_pull_chart_data_entity.dart';
import '../repositories/max_pull_chart_repository.dart';

class GetMaxPullChartDataUseCase {
  final MaxPullChartRepository _repository;

  GetMaxPullChartDataUseCase(this._repository);

  Future<MaxPullChartDataEntity> execute({
    required String userId,
    required MaxPullDateRange dateRange,
    required List<String> deviceIds,
  }) async {
    if (deviceIds.isEmpty) {
      return MaxPullChartDataEntity(
        dataPoints: [],
        deviceGroups: [],
        startDate: dateRange.startDate,
        endDate: dateRange.endDate,
      );
    }

    return await _repository.getMaxPullChartData(
      userId: userId,
      startDate: dateRange.startDate,
      endDate: dateRange.endDate,
      deviceIds: deviceIds,
    );
  }
}