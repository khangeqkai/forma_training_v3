import 'package:flutter/material.dart';
import '../../../../powersync.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';

class MaxPullChartRemoteDatasource {
  MaxPullChartRemoteDatasource();

  Future<MaxPullChartDataEntity> getMaxPullChartData({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
    required List<String> deviceIds,
  }) async {
    if (deviceIds.isEmpty) {
      return MaxPullChartDataEntity(
        dataPoints: [],
        deviceGroups: [],
        startDate: startDate,
        endDate: endDate,
      );
    }

    // Build device IDs placeholder
    final deviceIdsPlaceholder = List.generate(deviceIds.length, (index) => '?').join(', ');

    // Query to get max pull data grouped by date and device
    // For each device on each date, get the max values for both left and right hands
    final query = '''
      SELECT
        DATE(created_at) as session_date,
        device_id,
        device_name,
        device_color_hex,
        MAX(max_pull_left) as max_pull_left,
        MAX(max_pull_right) as max_pull_right
      FROM maxpull_sessions
      WHERE user_id = ?
        AND created_at >= ?
        AND created_at <= ?
        AND device_id IN ($deviceIdsPlaceholder)
      GROUP BY DATE(created_at), device_id, device_name, device_color_hex
      ORDER BY session_date ASC, device_id ASC
    ''';

    final params = [
      userId,
      startDate.toIso8601String(),
      endDate.toIso8601String(),
      ...deviceIds,
    ];

    final results = await db.execute(query, params);

    // Process results into chart data points
    final dataPoints = <MaxPullChartPointEntity>[];
    final deviceGroupsMap = <String, List<MaxPullChartPointEntity>>{};
    final deviceInfoMap = <String, Map<String, dynamic>>{};

    for (final row in results) {
      final sessionDate = DateTime.parse(row['session_date'] as String);
      final deviceId = row['device_id'] as String?;
      if (deviceId == null) continue;

      final deviceName = row['device_name'] as String? ?? 'Unknown Device';
      final deviceColorHex = row['device_color_hex'] as String?;
      final maxPullLeft = (row['max_pull_left'] as num?)?.toDouble() ?? 0.0;
      final maxPullRight = (row['max_pull_right'] as num?)?.toDouble() ?? 0.0;

      // Parse color from hex or use default
      final deviceColor = _parseColorFromHex(deviceColorHex);

      // Store device info for later
      if (!deviceInfoMap.containsKey(deviceId)) {
        deviceInfoMap[deviceId] = {
          'name': deviceName,
          'color': deviceColor,
        };
      }

      final point = MaxPullChartPointEntity(
        date: sessionDate,
        deviceId: deviceId,
        deviceName: deviceName,
        maxPullLeft: maxPullLeft,
        maxPullRight: maxPullRight,
        deviceColor: deviceColor,
      );

      dataPoints.add(point);

      // Group points by device
      if (!deviceGroupsMap.containsKey(deviceId)) {
        deviceGroupsMap[deviceId] = [];
      }
      deviceGroupsMap[deviceId]!.add(point);
    }

    // Create device groups
    final deviceGroups = deviceGroupsMap.entries.map((entry) {
      final deviceId = entry.key;
      final points = entry.value;
      final deviceInfo = deviceInfoMap[deviceId]!;

      return MaxPullDeviceGroupEntity(
        deviceId: deviceId,
        deviceName: deviceInfo['name'] as String,
        deviceColor: deviceInfo['color'] as Color,
        points: points,
      );
    }).toList();

    return MaxPullChartDataEntity(
      dataPoints: dataPoints,
      deviceGroups: deviceGroups,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<List<TrainingDeviceEntity>> getUserTrainingDevices(String userId) async {

    // Get all user devices
    const query = '''
      SELECT * FROM training_devices
      WHERE user_id = ?
      ORDER BY nickname ASC
    ''';

    final results = await db.execute(query, [userId]);

    final devices = <TrainingDeviceEntity>[];
    for (final row in results) {
      try {
        // Parse device data from row
        final id = row['id'] as String;
        final userId = row['user_id'] as String;
        final sizeMm = (row['size_mm'] as num).toDouble();
        final nickname = row['nickname'] as String;
        final colorHex = row['color_hex'] as String?; // Fixed: column name is color_hex
        final createdAt = DateTime.parse(row['created_at'] as String);
        final updatedAt = DateTime.parse(row['updated_at'] as String);

        final parsedColor = _parseColorFromHex(colorHex);

        final device = TrainingDeviceEntity(
          id: id,
          userId: userId,
          sizeMm: sizeMm,
          nickname: nickname,
          color: parsedColor,
          createdAt: createdAt,
          updatedAt: updatedAt,
        );
        devices.add(device);
      } catch (e) {
        // Skip invalid devices
        continue;
      }
    }

    return devices;
  }

  Color _parseColorFromHex(String? hex) {
    if (hex == null || hex.isEmpty) {
      return const Color(0xFF4CAF50); // Default green
    }
    try {
      // Remove # and any whitespace, convert to uppercase
      String cleanHex = hex.replaceFirst('#', '').trim().toUpperCase();

      // Handle different hex formats
      if (cleanHex.length == 6) {
        // RGB format - add full opacity
        cleanHex = 'FF$cleanHex';
      } else if (cleanHex.length == 8) {
        // ARGB format - already complete
        // Do nothing
      } else {
        // Invalid format - return default
        return const Color(0xFF4CAF50);
      }

      return Color(int.parse(cleanHex, radix: 16));
    } catch (e) {
      return const Color(0xFF4CAF50); // Default green on error
    }
  }
}