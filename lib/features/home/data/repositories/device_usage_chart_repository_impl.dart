import '../../domain/entities/device_usage_chart_data_entity.dart';
import '../../domain/repositories/device_usage_chart_repository.dart';
import '../datasources/device_usage_chart_remote_datasource.dart';

class DeviceUsageChartRepositoryImpl implements DeviceUsageChartRepository {
  final DeviceUsageChartRemoteDataSource _remoteDataSource;

  DeviceUsageChartRepositoryImpl(this._remoteDataSource);

  @override
  Future<DeviceUsageChartDataEntity> getDeviceUsageDistribution({
    required String userId,
    required DeviceUsageDateRange dateRange,
  }) async {
    return await _remoteDataSource.getDeviceUsageDistribution(
      userId: userId,
      dateRange: dateRange,
    );
  }
}
