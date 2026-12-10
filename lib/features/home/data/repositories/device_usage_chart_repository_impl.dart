import '../../../../core/services/local_sync_status.dart';
import '../../domain/entities/device_usage_chart_data_entity.dart';
import '../../domain/repositories/device_usage_chart_repository.dart';
import '../datasources/device_usage_chart_remote_datasource.dart';

class DeviceUsageChartRepositoryImpl implements DeviceUsageChartRepository {
  final DeviceUsageChartRemoteDataSource _remoteDataSource;

  final LocalSyncStatus _syncStatus;

  DeviceUsageChartRepositoryImpl(
    this._remoteDataSource, {
    LocalSyncStatus syncStatus = const LocalSyncStatus(),
  }) : _syncStatus = syncStatus;

  /// Throws [LocalSyncStatus.notSyncedYet] when nothing is found before the
  /// first sync: no sessions yet is not the same as none.
  @override
  Future<DeviceUsageChartDataEntity> getDeviceUsageDistribution({
    required String userId,
    required DeviceUsageDateRange dateRange,
  }) async {
    final data = await _remoteDataSource.getDeviceUsageDistribution(
      userId: userId,
      dateRange: dateRange,
    );
    if (data.distribution.isEmpty && !_syncStatus.hasSynced) {
      throw LocalSyncStatus.notSyncedYet;
    }
    return data;
  }
}
