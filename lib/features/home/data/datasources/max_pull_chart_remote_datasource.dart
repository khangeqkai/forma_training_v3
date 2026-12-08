import 'package:flutter/material.dart';
import '../../../../core/utils/stored_time.dart';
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
    final deviceIdsPlaceholder =
        List.generate(deviceIds.length, (index) => '?').join(', ');

    // Sessions in range for the chosen devices. They are grouped by day in
    // Dart, not with SQL DATE(): created_at is UTC (see StoredTime), and the
    // chart's days are the user's local days, which SQLite cannot work out
    // reliably (its 'localtime' is UTC in the browser build).
    final query = '''
      SELECT created_at, device_id, device_name, device_color_hex,
             max_pull_left, max_pull_right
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

    final results = _bestPerLocalDayAndDevice(await db.execute(query, params));

    // Process results into chart data points
    final dataPoints = <MaxPullChartPointEntity>[];
    final deviceGroupsMap = <String, List<MaxPullChartPointEntity>>{};
    final deviceInfoMap = <String, Map<String, dynamic>>{};

    for (final row in results) {
      final sessionDate = row['session_date'] as DateTime;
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

  /// For each device on each local day, the highest left and right max pull,
  /// ordered by day then device (what the chart plots).
  static List<Map<String, Object?>> _bestPerLocalDayAndDevice(
      Iterable<Map<String, Object?>> rows) {
    final best = <(DateTime, String), Map<String, Object?>>{};
    for (final row in rows) {
      final deviceId = row['device_id'] as String?;
      if (deviceId == null) continue;
      final at = StoredTime.parseUtcInstant(row['created_at'] as String);
      final day = DateTime(at.year, at.month, at.day);
      final left = (row['max_pull_left'] as num?)?.toDouble();
      final right = (row['max_pull_right'] as num?)?.toDouble();
      final current = best[(day, deviceId)];
      if (current == null) {
        best[(day, deviceId)] = {
          'session_date': day,
          'device_id': deviceId,
          'device_name': row['device_name'],
          'device_color_hex': row['device_color_hex'],
          'max_pull_left': left,
          'max_pull_right': right,
        };
      } else {
        current['max_pull_left'] =
            _max(current['max_pull_left'] as double?, left);
        current['max_pull_right'] =
            _max(current['max_pull_right'] as double?, right);
      }
    }
    return best.values.toList()
      ..sort((a, b) {
        final byDay = (a['session_date'] as DateTime)
            .compareTo(b['session_date'] as DateTime);
        return byDay != 0
            ? byDay
            : (a['device_id'] as String).compareTo(b['device_id'] as String);
      });
  }

  /// SQL MAX semantics: nulls are ignored.
  static double? _max(double? a, double? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a > b ? a : b;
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
