import '../entities/device_usage_chart_data_entity.dart';
import '../repositories/device_usage_chart_repository.dart';

class GetDeviceUsageDistributionUseCase {
  final DeviceUsageChartRepository _repository;

  GetDeviceUsageDistributionUseCase(this._repository);

  Future<DeviceUsageChartDataEntity> call({
    required String userId,
    required DeviceUsageDateRange dateRange,
  }) async {
    return await _repository.getDeviceUsageDistribution(
      userId: userId,
      dateRange: dateRange,
    );
  }
}
