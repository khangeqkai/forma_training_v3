import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/core/services/local_sync_status.dart';
import 'package:forma_training/features/home/data/datasources/device_usage_chart_remote_datasource.dart';
import 'package:forma_training/features/home/data/repositories/device_usage_chart_repository_impl.dart';
import 'package:forma_training/features/home/domain/entities/device_usage_chart_data_entity.dart';

class _Synced extends LocalSyncStatus {
  const _Synced(this._synced);
  final bool _synced;

  @override
  bool get hasSynced => _synced;
}

class _Source implements DeviceUsageChartRemoteDataSource {
  _Source(this.distribution);
  final List<DeviceUsageDistribution> distribution;

  @override
  Future<DeviceUsageChartDataEntity> getDeviceUsageDistribution({
    required String userId,
    required DeviceUsageDateRange dateRange,
  }) async =>
      DeviceUsageChartDataEntity(
        distribution: distribution,
        totalSessions: distribution.length,
        startDate: DateTime(2026),
        endDate: DateTime(2026),
        dateRange: dateRange,
      );
}

void main() {
  Future<DeviceUsageChartDataEntity> read(bool synced) =>
      DeviceUsageChartRepositoryImpl(_Source(const []),
              syncStatus: _Synced(synced))
          .getDeviceUsageDistribution(
        userId: 'u',
        dateRange: DeviceUsageDateRange.values.first,
      );

  test('empty before the first sync is "not synced yet", not "none"', () {
    expect(read(false), throwsA(LocalSyncStatus.notSyncedYet));
  });

  test('empty after the first sync is a real empty answer', () async {
    final data = await read(true);
    expect(data.distribution, isEmpty);
  });

  test('the not-synced failure is a Failure the controller can show', () {
    expect(LocalSyncStatus.notSyncedYet, isA<Failure>());
  });
}
