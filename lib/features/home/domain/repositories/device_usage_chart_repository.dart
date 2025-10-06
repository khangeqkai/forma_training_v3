import '../entities/device_usage_chart_data_entity.dart';

abstract class DeviceUsageChartRepository {
  Future<DeviceUsageChartDataEntity> getDeviceUsageDistribution({
    required String userId,
    required DeviceUsageDateRange dateRange,
  });
}
