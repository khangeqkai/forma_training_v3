import '../../../../core/utils/stored_time.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../../domain/entities/stats_inputs.dart';

/// Reads max pull tests for the stats, without their force samples.
class StatsLocalDataSource {
  Stream<MaxPullTestsRead> watchMaxPullTests(String userId) {
    return db.watch(
      '''
      SELECT id, created_at, device_id, device_name, max_pull_left,
             max_pull_right
      FROM $maxPullSessionsTable
      WHERE user_id = ?
      ORDER BY datetime(created_at) DESC, id DESC
      ''',
      parameters: [userId],
    ).map((rows) {
      final tests = <MaxPullStatTest>[];
      var unreadable = 0;
      for (final row in rows) {
        try {
          tests.add(_test(row));
        } on Object {
          unreadable++;
        }
      }
      return MaxPullTestsRead(tests: tests, unreadableCount: unreadable);
    });
  }

  MaxPullStatTest _test(Map<String, dynamic> row) {
    final deviceName = row['device_name'] as String?;
    return MaxPullStatTest(
      id: row['id'] as String,
      testedAt: StoredTime.parseUtcInstant(row['created_at'] as String),
      deviceId: row['device_id'] as String?,
      // An empty stored name means the test kept no device name.
      deviceName:
          (deviceName == null || deviceName.isEmpty) ? null : deviceName,
      // An empty hand column is a hand that was not tested, which the app
      // records as 0 (see MaxPullSessionModelX.fromRow).
      leftKg: (row['max_pull_left'] as num?)?.toDouble() ?? 0,
      rightKg: (row['max_pull_right'] as num?)?.toDouble() ?? 0,
    );
  }
}
