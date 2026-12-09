import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/home/domain/services/hand_gap_service.dart';
import 'package:forma_training/features/train/domain/entities/max_pull_test_entity.dart';

MaxPullTestEntity _test(DateTime at, double left, double right) =>
    MaxPullTestEntity(
      id: at.toIso8601String(),
      createdAt: at,
      deviceId: 'edge-20',
      leftKg: left,
      rightKg: right,
      bodyWeightKg: null,
      notes: null,
    );

void main() {
  const service = HandGapService();

  test('needs two tests', () {
    expect(service.summarize([_test(DateTime(2026, 12, 1), 42, 40)]), isNull);
    expect(service.summarize(const []), isNull);
  });

  test('current gap, weaker hand, bars and widest recent gap', () {
    final summary = service.summarize([
      _test(DateTime(2026, 11, 21), 37, 35),
      _test(DateTime(2026, 9, 12), 42, 40),
      _test(DateTime(2026, 10, 3), 40.5, 37),
      _test(DateTime(2026, 11, 2), 38, 35.5),
    ])!;

    expect(summary.current.testedAt, DateTime(2026, 11, 21));
    expect(summary.current.gapPct, closeTo(5.41, 0.01));
    expect(summary.current.weaker, WeakerHand.right);
    expect(summary.recent.map((e) => e.gapPct.round()), [5, 9, 7, 5]);
    expect(summary.largestRecent!.testedAt, DateTime(2026, 10, 3));
  });

  test('no widest gap when the latest test is the widest', () {
    final summary = service.summarize([
      _test(DateTime(2026, 12, 1), 30, 40),
      _test(DateTime(2026, 11, 1), 40, 40),
    ])!;

    expect(summary.current.weaker, WeakerHand.left);
    expect(summary.current.gapPct, 25);
    expect(summary.largestRecent, isNull);
    expect(summary.recent.last.weaker, WeakerHand.left);
    expect(summary.recent.first.weaker, WeakerHand.none);
  });

  test('tests where neither hand pulled are left out', () {
    expect(
      service.summarize([
        _test(DateTime(2026, 12, 1), 0, 0),
        _test(DateTime(2026, 11, 1), 40, 38),
      ]),
      isNull,
    );
  });

  test('tests of one hand are left out, not read as a 100% gap', () {
    final summary = service.summarize([
      _test(DateTime(2026, 12, 3), 40, 0),
      _test(DateTime(2026, 11, 21), 37, 35),
      _test(DateTime(2026, 11, 2), 0, 36),
      _test(DateTime(2026, 10, 3), 40.5, 37),
    ])!;

    expect(summary.current.testedAt, DateTime(2026, 11, 21));
    expect(summary.recent.map((e) => e.gapPct.round()), [9, 5]);
    expect(summary.largestRecent!.testedAt, DateTime(2026, 10, 3));
  });

  test('needs two tests of both hands', () {
    expect(
      service.summarize([
        _test(DateTime(2026, 12, 3), 40, 0),
        _test(DateTime(2026, 11, 21), 37, 35),
      ]),
      isNull,
    );
  });
}
