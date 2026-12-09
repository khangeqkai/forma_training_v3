import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/entities/max_pull_trend_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/pull_entity.dart';
import 'package:forma_training/features/analytics/domain/models/temporal_force_data.dart';
import 'package:forma_training/features/analytics/domain/services/contact_strength_calculator_service.dart';
import 'package:forma_training/features/analytics/domain/services/max_pull_trend_metric_picker.dart';

PullEntity _pull(HandSelection hand, double maxForce,
    {double? rfd100, double? rfd200}) {
  return PullEntity(
    pullNumber: 1,
    hand: hand,
    dataPoints: const [],
    maxForce: maxForce,
    avgForce: maxForce * 0.8,
    durationMs: 5000,
    startTimestampMs: 0,
    endTimestampMs: 5000,
    contactStrengthResult: rfd100 == null
        ? null
        : ContactStrengthResult(
            rfdAt100ms: rfd100,
            rfdAt200ms: rfd200 ?? rfd100,
            forceAt100ms: 0,
            forceAt200ms: 0,
            index100ms: 0,
            index200ms: 0,
            peakForce: maxForce,
          ),
  );
}

MaxPullTrendPoint _point(String id,
        {HandPullMetrics? left, HandPullMetrics? right}) =>
    MaxPullTrendPoint(
      sessionId: id,
      createdAt: DateTime.utc(2026, 9, 12),
      metrics: MaxPullSessionMetrics(left: left, right: right),
    );

void main() {
  const picker = MaxPullTrendMetricPicker();

  group('pick', () {
    test('takes each hand\'s strongest pull', () {
      final metrics = picker.pick([
        _pull(HandSelection.left, 38, rfd100: 200, rfd200: 150),
        _pull(HandSelection.left, 42, rfd100: 210, rfd200: 165),
        _pull(HandSelection.right, 40, rfd100: 190),
      ]);

      expect(metrics.left!.peakKg, 42);
      expect(metrics.left!.rfd100, 210);
      expect(metrics.left!.rfd200, 165);
      expect(metrics.right!.peakKg, 40);
    });

    test('a hand that did not pull is null, not zero', () {
      final metrics = picker.pick([_pull(HandSelection.left, 30)]);
      expect(metrics.right, isNull);
      expect(metrics.left!.rfd100, isNull);
      expect(metrics.hasAnyPull, isTrue);
      expect(picker.pick(const []).hasAnyPull, isFalse);
    });
  });

  group('series', () {
    final points = [
      _point('a',
          left: const HandPullMetrics(peakKg: 42, rfd100: 210, rfd200: 165)),
      _point('b',
          left: const HandPullMetrics(peakKg: 40.5, rfd100: null, rfd200: 172)),
      _point('c',
          right: const HandPullMetrics(peakKg: 36, rfd100: 180, rfd200: 140)),
      _point('d',
          left: const HandPullMetrics(peakKg: 37, rfd100: 240, rfd200: 180)),
    ];

    test('follows one hand and metric, leaving out tests without it', () {
      expect(picker.series(points, HandSelection.left, TrendMetric.peak),
          [42, 40.5, 37]);
      expect(picker.series(points, HandSelection.left, TrendMetric.rfd100),
          [210, 240]);
      expect(picker.series(points, HandSelection.right, TrendMetric.rfd200),
          [140]);
    });

    test('change is first to last as a fraction', () {
      expect(picker.change([42, 40.5, 37])!, closeTo(-0.119, 0.001));
      expect(picker.change([210]), isNull);
      expect(picker.change([0, 5]), isNull);
    });

    test('flags peak and RFD moving in opposite directions', () {
      expect(picker.peakAndRfdDisagree([42, 37], [210, 240]), isTrue);
      expect(picker.peakAndRfdDisagree([37, 42], [210, 240]), isFalse);
      expect(picker.peakAndRfdDisagree([37], [210, 240]), isNull);
    });
  });
}
