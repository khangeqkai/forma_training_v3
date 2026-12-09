import 'package:flutter/material.dart';

import '../entities/max_pull_chart_data_entity.dart';

/// One max pull test as the chart reads it.
class MaxPullChartTestRow {
  const MaxPullChartTestRow({
    required this.sessionId,
    required this.takenAt,
    required this.deviceId,
    required this.deviceName,
    required this.deviceColor,
    required this.maxPullLeft,
    required this.maxPullRight,
    required this.bodyWeightKg,
    required this.notes,
  });

  final String sessionId;

  /// Local time of the test.
  final DateTime takenAt;
  final String deviceId;
  final String deviceName;
  final Color deviceColor;
  final double? maxPullLeft;
  final double? maxPullRight;
  final double? bodyWeightKg;
  final String? notes;

  double get _bestHand {
    final left = maxPullLeft ?? double.negativeInfinity;
    final right = maxPullRight ?? double.negativeInfinity;
    return left > right ? left : right;
  }
}

/// Turns tests into chart points: one per device per local day.
class MaxPullChartDayMergeService {
  const MaxPullChartDayMergeService();

  /// For each device on each local day: the highest left and right max
  /// (nulls ignored, as SQL MAX), the body weight of that day's strongest
  /// test, and every note written that day. Ordered by day, then device.
  List<MaxPullChartPointEntity> mergeByLocalDay(
      Iterable<MaxPullChartTestRow> rows) {
    final byDay = <(DateTime, String), List<MaxPullChartTestRow>>{};
    for (final row in rows) {
      final day =
          DateTime(row.takenAt.year, row.takenAt.month, row.takenAt.day);
      byDay.putIfAbsent((day, row.deviceId), () => []).add(row);
    }

    final points = byDay.entries.map((entry) {
      final (day, deviceId) = entry.key;
      final tests = entry.value..sort((a, b) => a.takenAt.compareTo(b.takenAt));
      final strongest =
          tests.reduce((a, b) => b._bestHand > a._bestHand ? b : a);
      return MaxPullChartPointEntity(
        date: day,
        deviceId: deviceId,
        deviceName: strongest.deviceName,
        deviceColor: strongest.deviceColor,
        maxPullLeft: _max(tests.map((t) => t.maxPullLeft)) ?? 0.0,
        maxPullRight: _max(tests.map((t) => t.maxPullRight)) ?? 0.0,
        bodyWeightKg: strongest.bodyWeightKg,
        notes: [
          for (final test in tests)
            if (test.notes != null && test.notes!.trim().isNotEmpty)
              MaxPullNoteEntity(
                sessionId: test.sessionId,
                takenAt: test.takenAt,
                text: test.notes!.trim(),
              ),
        ],
      );
    }).toList()
      ..sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        return byDate != 0 ? byDate : a.deviceId.compareTo(b.deviceId);
      });
    return points;
  }

  static double? _max(Iterable<double?> values) {
    double? best;
    for (final value in values) {
      if (value != null && (best == null || value > best)) best = value;
    }
    return best;
  }
}
