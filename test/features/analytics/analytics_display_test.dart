import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/entities/pull_entity.dart';
import 'package:forma_training/features/analytics/domain/models/temporal_force_data.dart';
import 'package:forma_training/features/analytics/presentation/services/session_display_service.dart';
import 'package:forma_training/features/analytics/presentation/widgets/insight_force_format.dart';

import 'session_export_fixtures.dart';

void main() {
  group('training session duration', () {
    String format(double seconds) => trainingSession()
        .copyWith(actualDurationSeconds: seconds)
        .formattedDuration;

    test('never shows 60 seconds', () {
      expect(format(119.6), '02:00');
      expect(format(59.5), '01:00');
      expect(format(59.4), '00:59');
      expect(format(3599.6), '60:00');
    });

    test('splits whole seconds into minutes and seconds', () {
      expect(format(0), '00:00');
      expect(format(75.2), '01:15');
      expect(format(2730), '45:30');
    });
  });

  group('pull duration', () {
    String format(double ms) => PullEntity(
          pullNumber: 1,
          hand: HandSelection.left,
          dataPoints: const [],
          maxForce: 20,
          avgForce: 10,
          durationMs: ms,
          startTimestampMs: 0,
          endTimestampMs: ms,
        ).formattedDuration;

    test('carries a rounded-up minute instead of showing 60.0s', () {
      expect(format(119960), '2m 0.0s');
      expect(format(59960), '1m 0.0s');
      expect(format(59940), '59.9s');
    });
  });

  group('session rating name', () {
    test('maps the stored key to its display name', () {
      expect(
          SessionDisplayService().getSessionRatingDisplayName('very_hard'),
          'Very Hard');
    });
  });

  group('InsightForceFormat', () {
    const metric = InsightForceFormat(true);
    const imperial = InsightForceFormat(false);

    test('follows the unit preference', () {
      expect(metric.withUnit(10), '10.0 kg');
      expect(imperial.withUnit(10), '22.0 lbs');
      expect(imperial.withUnit(10, gap: ''), '22.0lbs');
      expect(metric.axisLabel(40), '40kg');
      expect(imperial.axisLabel(40), '88lbs');
    });

    test('converts rates and labels their unit', () {
      expect(metric.rateWithUnit(100), '100 kg/s');
      expect(imperial.rateWithUnit(100), '220 lbs/s');
      expect(imperial.rateUnit, 'lbs/s');
    });
  });
}
