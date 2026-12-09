import '../../../../core/utils/color_hex.dart';
import '../../../../core/utils/stored_time.dart';
import '../../../../powersync.dart';
import '../../domain/entities/device_usage_chart_data_entity.dart';

abstract class DeviceUsageChartRemoteDataSource {
  Future<DeviceUsageChartDataEntity> getDeviceUsageDistribution({
    required String userId,
    required DeviceUsageDateRange dateRange,
  });
}

class DeviceUsageChartRemoteDataSourceImpl
    implements DeviceUsageChartRemoteDataSource {
  DeviceUsageChartRemoteDataSourceImpl();

  @override
  Future<DeviceUsageChartDataEntity> getDeviceUsageDistribution({
    required String userId,
    required DeviceUsageDateRange dateRange,
  }) async {
    try {
      // Calculate date range (max 90 days)
      final endDate = DateTime.now();
      final startDate = endDate.subtract(Duration(days: dateRange.days));

      // Max pull sessions grouped by device. A session keeps a snapshot of
      // its device's name and colour; sessions saved before snapshots
      // existed take them from the device itself.
      const query = '''
        SELECT
          s.device_id,
          COALESCE(s.device_name, d.nickname) AS device_name,
          COALESCE(s.device_color_hex, d.color_hex) AS device_color_hex,
          COUNT(*) as session_count
        FROM maxpull_sessions s
        LEFT JOIN training_devices d ON d.id = s.device_id
        WHERE s.user_id = ?
          AND datetime(s.created_at) >= datetime(?)
          AND datetime(s.created_at) <= datetime(?)
          AND s.device_id IS NOT NULL
        GROUP BY 1, 2, 3
        ORDER BY session_count DESC
      ''';

      final params = [
        userId,
        StoredTime.formatUtcInstant(startDate),
        StoredTime.formatUtcInstant(endDate),
      ];

      final results = await db.execute(query, params);

      // Build distribution list
      final distribution = <DeviceUsageDistribution>[];
      int totalSessions = 0;

      for (final row in results) {
        final deviceId = row['device_id'] as String?;
        if (deviceId == null) continue;

        final deviceName = row['device_name'] as String?;
        final deviceColorHex = row['device_color_hex'] as String?;
        if (deviceName == null || deviceColorHex == null) {
          throw StateError(
              'Max pull sessions on device $deviceId have no saved device '
              'name or colour, and the device no longer exists');
        }
        final sessionCount = (row['session_count'] as num).toInt();

        totalSessions += sessionCount;

        final deviceColor = ColorHex.parse(deviceColorHex);

        distribution.add(DeviceUsageDistribution(
          deviceId: deviceId,
          deviceName: deviceName,
          deviceColor: deviceColor,
          sessionCount: sessionCount,
        ));
      }

      return DeviceUsageChartDataEntity(
        distribution: distribution,
        totalSessions: totalSessions,
        startDate: startDate,
        endDate: endDate,
        dateRange: dateRange,
      );
    } catch (e) {
      throw Exception('Failed to get device usage distribution: $e');
    }
  }
}
