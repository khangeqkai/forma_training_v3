import '../entities/max_pull_trend_entity.dart';
import '../repositories/max_pull_trend_repository.dart';

/// Streams the trend of recent max pull tests on one device. Updates when a
/// test is saved, edited or deleted.
class WatchMaxPullTrendUseCase {
  const WatchMaxPullTrendUseCase(this._repository);

  /// Tests shown in the Analytics trends header.
  static const int testCount = 8;

  final MaxPullTrendRepository _repository;

  /// Emits null when there are no tests on the device (or on any device
  /// when [deviceId] is null).
  Stream<MaxPullTrendEntity?> call(String userId, String? deviceId) {
    return _repository
        .watchRecentTests(userId, deviceId, testCount)
        .asyncMap((rows) async {
      if (rows.isEmpty) return null;
      final points = <MaxPullTrendPoint>[];
      var unreadable = 0;
      for (final row in rows.reversed) {
        try {
          points.add(MaxPullTrendPoint(
            sessionId: row.id,
            createdAt: row.createdAt,
            metrics: await _repository.getSessionMetrics(userId, row.id),
          ));
        } on Object {
          // Counted and shown to the user, never dropped silently.
          unreadable++;
        }
      }
      return MaxPullTrendEntity(
        deviceId: rows.first.deviceId,
        deviceName: rows.first.deviceName,
        testCount: rows.length,
        points: points,
        unreadableCount: unreadable,
      );
    });
  }
}
