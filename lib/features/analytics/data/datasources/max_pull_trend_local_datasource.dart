import '../../../../core/utils/stored_time.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../../domain/entities/max_pull_trend_entity.dart';

/// Reads recent max pull tests for the Analytics trends header. Listing
/// leaves the force samples out; [getStoredBlob] reads one test's samples.
class MaxPullTrendLocalDataSource {
  /// The latest [limit] tests on [deviceId], newest first, or on the
  /// device of the user's latest test when [deviceId] is null. Re-emits
  /// whenever a max pull test is saved, edited or deleted.
  Stream<List<MaxPullTrendTestRow>> watchRecentTests(
    String userId,
    String? deviceId,
    int limit,
  ) {
    return db.watch(
      '''
      SELECT id, created_at, device_id, device_name FROM $maxPullSessionsTable
      WHERE user_id = ? AND device_id = COALESCE(?, (
        SELECT device_id FROM $maxPullSessionsTable
        WHERE user_id = ? AND device_id IS NOT NULL
        ORDER BY datetime(created_at) DESC, id DESC
        LIMIT 1
      ))
      ORDER BY datetime(created_at) DESC, id DESC
      LIMIT ?
      ''',
      parameters: [userId, deviceId, userId, limit],
    ).map((rows) => rows.map(_row).toList());
  }

  /// The stored (Base64 text) force samples of one test; null or empty when
  /// the test has none.
  Future<String?> getStoredBlob(String userId, String sessionId) async {
    final rows = await db.getAll(
      '''
      SELECT temporal_data_blob FROM $maxPullSessionsTable
      WHERE user_id = ? AND id = ?
      ''',
      [userId, sessionId],
    );
    if (rows.isEmpty) {
      throw StateError('Max pull test $sessionId not found');
    }
    return rows.first['temporal_data_blob'] as String?;
  }

  MaxPullTrendTestRow _row(Map<String, dynamic> row) {
    final deviceName = row['device_name'] as String?;
    // An empty stored name means the test kept no device name.
    return MaxPullTrendTestRow(
      id: row['id'] as String,
      createdAt: StoredTime.parseUtcInstant(row['created_at'] as String),
      deviceId: row['device_id'] as String,
      deviceName:
          (deviceName == null || deviceName.isEmpty) ? null : deviceName,
    );
  }
}
