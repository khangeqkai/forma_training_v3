import '../entities/max_pull_trend_entity.dart';

/// Recent max pull tests and the strength numbers in their force samples.
abstract class MaxPullTrendRepository {
  /// The latest [limit] tests on [deviceId] (or on the device of the latest
  /// test when null), newest first. Re-emits when a test changes.
  Stream<List<MaxPullTrendTestRow>> watchRecentTests(
    String userId,
    String? deviceId,
    int limit,
  );

  /// One test's strength numbers. Throws when its samples can't be read.
  Future<MaxPullSessionMetrics> getSessionMetrics(
    String userId,
    String sessionId,
  );
}
