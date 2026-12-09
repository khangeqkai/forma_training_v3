import 'package:flutter/material.dart';
import '../../../../core/utils/stored_time.dart';
import '../../../../powersync.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import '../../domain/services/max_pull_chart_day_merge_service.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';

class MaxPullChartRemoteDatasource {
  MaxPullChartRemoteDatasource();

  static const _dayMerge = MaxPullChartDayMergeService();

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
    final deviceIdsPlaceholder =
        List.generate(deviceIds.length, (index) => '?').join(', ');

    // Sessions in range for the chosen devices. They are grouped by day in
    // Dart, not with SQL DATE(): created_at is UTC (see StoredTime), and the
    // chart's days are the user's local days, which SQLite cannot work out
    // reliably (its 'localtime' is UTC in the browser build).
    final query = '''
      SELECT id, created_at, device_id, device_name, device_color_hex,
             max_pull_left, max_pull_right, current_weight, notes
      FROM maxpull_sessions
      WHERE user_id = ?
        AND datetime(created_at) >= datetime(?)
        AND datetime(created_at) <= datetime(?)
        AND device_id IN ($deviceIdsPlaceholder)
    ''';

    final params = [
      userId,
      StoredTime.formatUtcInstant(startDate),
      StoredTime.formatUtcInstant(endDate),
      ...deviceIds,
    ];

    final rows = await db.execute(query, params);
    final tests = <MaxPullChartTestRow>[
      for (final row in rows)
        if (row['device_id'] != null)
          MaxPullChartTestRow(
            sessionId: row['id'] as String,
            takenAt: StoredTime.parseUtcInstant(row['created_at'] as String),
            deviceId: row['device_id'] as String,
            deviceName: row['device_name'] as String? ?? 'Unknown Device',
            deviceColor: _parseColorFromHex(row['device_color_hex'] as String?),
            maxPullLeft: (row['max_pull_left'] as num?)?.toDouble(),
            maxPullRight: (row['max_pull_right'] as num?)?.toDouble(),
            bodyWeightKg: (row['current_weight'] as num?)?.toDouble(),
            notes: row['notes'] as String?,
          ),
    ];
    final dataPoints = _dayMerge.mergeByLocalDay(tests);

    // Group points by device, in order of first appearance
    final deviceGroupsMap = <String, List<MaxPullChartPointEntity>>{};
    for (final point in dataPoints) {
      deviceGroupsMap.putIfAbsent(point.deviceId, () => []).add(point);
    }
    final deviceGroups = deviceGroupsMap.entries.map((entry) {
      final first = entry.value.first;
      return MaxPullDeviceGroupEntity(
        deviceId: entry.key,
        deviceName: first.deviceName,
        deviceColor: first.deviceColor,
        points: entry.value,
      );
    }).toList();

    return MaxPullChartDataEntity(
      dataPoints: dataPoints,
      deviceGroups: deviceGroups,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<List<TrainingDeviceEntity>> getUserTrainingDevices(
      String userId) async {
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
        final colorHex =
            row['color_hex'] as String?; // Fixed: column name is color_hex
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
