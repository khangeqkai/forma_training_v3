import '../../../../core/utils/color_hex.dart';
import '../../../../core/utils/stored_time.dart';
import '../../../../powersync.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import '../../domain/services/max_pull_chart_day_merge_service.dart';
import '../../../training_devices/data/models/training_device_model.dart';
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
    // A session keeps a snapshot of its device's name and colour; sessions
    // saved before snapshots existed take them from the device itself.
    final query = '''
      SELECT s.id, s.created_at, s.device_id,
             COALESCE(s.device_name, d.nickname) AS device_name,
             COALESCE(s.device_color_hex, d.color_hex) AS device_color_hex,
             s.max_pull_left, s.max_pull_right, s.current_weight, s.notes
      FROM maxpull_sessions s
      LEFT JOIN training_devices d ON d.id = s.device_id
      WHERE s.user_id = ?
        AND datetime(s.created_at) >= datetime(?)
        AND datetime(s.created_at) <= datetime(?)
        AND s.device_id IN ($deviceIdsPlaceholder)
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
            deviceName: _snapshot(row, 'device_name'),
            deviceColor: ColorHex.parse(_snapshot(row, 'device_color_hex')),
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

    return [
      for (final row in results) TrainingDeviceModelX.fromRow(row).toEntity(),
    ];
  }

  /// A device name or colour saved with a session (or taken from its device).
  static String _snapshot(Map<String, Object?> row, String column) {
    final value = row[column];
    if (value is! String) {
      throw StateError(
          'Max pull session ${row['id']} has no $column, and its device '
          '${row['device_id']} no longer exists');
    }
    return value;
  }
}
