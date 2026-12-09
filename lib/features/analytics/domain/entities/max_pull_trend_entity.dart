/// Strength numbers of one hand's strongest pull in a max pull test.
class HandPullMetrics {
  const HandPullMetrics({
    required this.peakKg,
    required this.rfd100,
    required this.rfd200,
  });

  final double peakKg;

  /// Rate of force development 100 ms after onset, kg/s; null when the
  /// pull has no contact-strength result.
  final double? rfd100;

  /// Rate of force development 200 ms after onset, kg/s.
  final double? rfd200;
}

/// Per-hand strength numbers of one max pull test. A hand that was not
/// tested is null.
class MaxPullSessionMetrics {
  const MaxPullSessionMetrics({required this.left, required this.right});

  final HandPullMetrics? left;
  final HandPullMetrics? right;

  bool get hasAnyPull => left != null || right != null;
}

/// One readable test in a trend.
class MaxPullTrendPoint {
  const MaxPullTrendPoint({
    required this.sessionId,
    required this.createdAt,
    required this.metrics,
  });

  final String sessionId;
  final DateTime createdAt;
  final MaxPullSessionMetrics metrics;
}

/// Recent max pull tests on one device, oldest first.
class MaxPullTrendEntity {
  const MaxPullTrendEntity({
    required this.deviceId,
    required this.deviceName,
    required this.testCount,
    required this.points,
    required this.unreadableCount,
  });

  final String deviceId;

  /// Name kept with the newest test; null when it kept none.
  final String? deviceName;

  /// Tests looked at, readable or not.
  final int testCount;

  /// Readable tests, oldest first.
  final List<MaxPullTrendPoint> points;

  /// Tests whose force samples could not be read or held no pull.
  final int unreadableCount;
}

/// A stored max pull test as listed for a trend (no force samples).
class MaxPullTrendTestRow {
  const MaxPullTrendTestRow({
    required this.id,
    required this.createdAt,
    required this.deviceId,
    required this.deviceName,
  });

  final String id;
  final DateTime createdAt;
  final String deviceId;
  final String? deviceName;
}
