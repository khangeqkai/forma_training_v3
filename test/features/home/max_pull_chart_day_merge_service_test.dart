import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/home/domain/services/max_pull_chart_day_merge_service.dart';

MaxPullChartTestRow _row(
  String id,
  DateTime at, {
  String device = 'edge-20',
  double? left,
  double? right,
  double? weight,
  String? notes,
}) =>
    MaxPullChartTestRow(
      sessionId: id,
      takenAt: at,
      deviceId: device,
      deviceName: device,
      deviceColor: const Color(0xFF4CAF50),
      maxPullLeft: left,
      maxPullRight: right,
      bodyWeightKg: weight,
      notes: notes,
    );

void main() {
  const service = MaxPullChartDayMergeService();

  test('one point per local day and device, best of each hand', () {
    final points = service.mergeByLocalDay([
      _row('a', DateTime(2026, 11, 2, 9), left: 38, right: 30, weight: 66),
      _row('b', DateTime(2026, 11, 2, 19), left: 36, right: 35.5, weight: 65),
      _row('c', DateTime(2026, 11, 2, 12),
          device: 'edge-15', left: 20, right: 20),
      _row('d', DateTime(2026, 11, 1, 23, 59), left: 40, right: 39),
    ]);

    expect(points.map((p) => (p.date, p.deviceId)), [
      (DateTime(2026, 11, 1), 'edge-20'),
      (DateTime(2026, 11, 2), 'edge-15'),
      (DateTime(2026, 11, 2), 'edge-20'),
    ]);
    final nov2 = points.last;
    expect(nov2.maxPullLeft, 38);
    expect(nov2.maxPullRight, 35.5);
  });

  test('body weight comes from the day\'s strongest test, even when null', () {
    final points = service.mergeByLocalDay([
      _row('a', DateTime(2026, 11, 2, 9), left: 38, right: 30, weight: 66),
      _row('b', DateTime(2026, 11, 2, 19), left: 36, right: 35.5, weight: 65),
      _row('c', DateTime(2026, 11, 3, 9), left: 30, right: 30, weight: 64),
      _row('d', DateTime(2026, 11, 3, 19), left: 39, right: 30),
    ]);

    expect(points[0].bodyWeightKg, 66);
    expect(points[1].bodyWeightKg, isNull);
  });

  test('keeps every non-empty note of the day, oldest first', () {
    final points = service.mergeByLocalDay([
      _row('b', DateTime(2026, 11, 2, 19),
          left: 36, right: 35, notes: 'Felt fresh'),
      _row('a', DateTime(2026, 11, 2, 9),
          left: 38, right: 30, notes: ' A2 sore '),
      _row('c', DateTime(2026, 11, 2, 12), left: 30, right: 30, notes: '  '),
    ]);

    expect(points.single.notes.map((n) => (n.sessionId, n.text)), [
      ('a', 'A2 sore'),
      ('b', 'Felt fresh'),
    ]);
  });

  test('missing hand values are ignored, like SQL MAX', () {
    final points = service.mergeByLocalDay([
      _row('a', DateTime(2026, 11, 2, 9), left: null, right: 30),
      _row('b', DateTime(2026, 11, 2, 10), left: 35, right: null),
    ]);

    expect(points.single.maxPullLeft, 35);
    expect(points.single.maxPullRight, 30);
  });
}
