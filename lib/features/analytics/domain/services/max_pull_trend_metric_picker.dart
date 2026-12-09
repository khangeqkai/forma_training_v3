import '../entities/max_pull_trend_entity.dart';
import '../entities/pull_entity.dart';
import '../models/temporal_force_data.dart';

/// Which number a trend row follows.
enum TrendMetric { peak, rfd100, rfd200 }

/// Picks the numbers a trend follows from a test's detected pulls, and
/// reads them back out as series.
class MaxPullTrendMetricPicker {
  const MaxPullTrendMetricPicker();

  /// Both hands' strongest pulls.
  MaxPullSessionMetrics pick(List<PullEntity> pulls) => MaxPullSessionMetrics(
        left: pickHand(pulls, HandSelection.left),
        right: pickHand(pulls, HandSelection.right),
      );

  /// The strongest pull of [hand], or null when that hand did not pull.
  HandPullMetrics? pickHand(List<PullEntity> pulls, HandSelection hand) {
    final own = pulls.where((pull) => pull.hand == hand).toList();
    if (own.isEmpty) return null;
    final best = own.reduce((a, b) => b.maxForce > a.maxForce ? b : a);
    return HandPullMetrics(
      peakKg: best.maxForce,
      rfd100: best.contactStrengthResult?.rfdAt100ms,
      rfd200: best.contactStrengthResult?.rfdAt200ms,
    );
  }

  /// The [metric] of [hand] across [points] (oldest first), for the tests
  /// where that hand has the number.
  List<double> series(
    List<MaxPullTrendPoint> points,
    HandSelection hand,
    TrendMetric metric,
  ) {
    final values = <double>[];
    for (final point in points) {
      final metrics =
          hand == HandSelection.left ? point.metrics.left : point.metrics.right;
      if (metrics == null) continue;
      final value = switch (metric) {
        TrendMetric.peak => metrics.peakKg,
        TrendMetric.rfd100 => metrics.rfd100,
        TrendMetric.rfd200 => metrics.rfd200,
      };
      if (value != null) values.add(value);
    }
    return values;
  }

  /// Change from the first to the last value, as a fraction (0.14 = +14%).
  /// Null with fewer than two values or a zero start.
  double? change(List<double> values) {
    if (values.length < 2 || values.first == 0) return null;
    return (values.last - values.first) / values.first;
  }

  /// True when peak force and early RFD moved in opposite directions, the
  /// case worth a sentence. Null when either change is unknown.
  bool? peakAndRfdDisagree(List<double> peak, List<double> rfd100) {
    final peakChange = change(peak);
    final rfdChange = change(rfd100);
    if (peakChange == null || rfdChange == null) return null;
    return (peakChange < 0 && rfdChange > 0) ||
        (peakChange > 0 && rfdChange < 0);
  }
}
