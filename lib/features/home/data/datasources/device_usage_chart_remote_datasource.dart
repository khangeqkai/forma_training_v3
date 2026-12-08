import '../../../../core/utils/stored_time.dart';
import 'package:flutter/material.dart';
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

      // Query max pull sessions grouped by device
      const query = '''
        SELECT
          device_id,
          device_name,
          device_color_hex,
          COUNT(*) as session_count
        FROM maxpull_sessions
        WHERE user_id = ?
          AND datetime(created_at) >= datetime(?)
          AND datetime(created_at) <= datetime(?)
          AND device_id IS NOT NULL
        GROUP BY device_id, device_name, device_color_hex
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

        final deviceName = row['device_name'] as String? ?? 'Unknown Device';
        final deviceColorHex = row['device_color_hex'] as String?;
        final sessionCount = (row['session_count'] as num).toInt();

        totalSessions += sessionCount;

        final deviceColor = _parseColorFromHex(deviceColorHex);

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

  Color _parseColorFromHex(String? hex) {
    if (hex == null || hex.isEmpty) {
      return const Color(0xFF4CAF50); // Default green
    }
    try {
      String cleanHex = hex.replaceFirst('#', '').trim().toUpperCase();

      if (cleanHex.length == 6) {
        cleanHex = 'FF$cleanHex';
      } else if (cleanHex.length != 8) {
        return const Color(0xFF4CAF50);
      }

      return Color(int.parse(cleanHex, radix: 16));
    } catch (e) {
      return const Color(0xFF4CAF50);
    }
  }
}
