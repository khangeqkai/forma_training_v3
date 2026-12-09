import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/train/domain/entities/max_pull_test_entity.dart';
import 'package:forma_training/features/train/domain/services/max_pull_freshness_service.dart';
import 'package:forma_training/features/train/domain/services/max_pull_statistics_service.dart';

MaxPullTestEntity _test(DateTime at, double left, double right) =>
    MaxPullTestEntity(
      id: '${at.toIso8601String()}-$left-$right',
      createdAt: at,
      deviceId: 'edge-20',
      leftKg: left,
      rightKg: right,
      bodyWeightKg: 68,
      notes: null,
    );

MaxPullStatistics _stats(double left, double right) => MaxPullStatistics(
      leftHandMax: left,
      rightHandMax: right,
      allTimeMax: left > right ? left : right,
    );

void main() {
  const service = MaxPullFreshnessService();
  final now = DateTime(2026, 12, 8, 18);

  test('warns when the best is 30 or more days old', () {
    final tests = [
      _test(DateTime(2026, 11, 8, 10), 42, 40),
      _test(DateTime(2026, 11, 9, 10), 41, 39),
    ];
    final result =
        service.evaluate(tests: tests, stats: _stats(42, 40), now: now);

    expect(result.daysSinceBest, 30);
    expect(result.isOld, isTrue);
    expect(result.recentAverageKg, isNull); // fewer than 3 tests
    expect(result.isBelowBest, isFalse);
    expect(result.shouldWarn, isTrue);
  });

  test('a fresh best with fewer than 3 tests does not warn', () {
    final tests = [_test(DateTime(2026, 12, 1), 42, 40)];
    final result =
        service.evaluate(tests: tests, stats: _stats(42, 40), now: now);

    expect(result.daysSinceBest, 7);
    expect(result.shouldWarn, isFalse);
  });

  test('warns when the last 3 tests average 5% or more below the best', () {
    final tests = [
      _test(DateTime(2026, 11, 20), 42, 40), // best, 18 days old
      _test(DateTime(2026, 12, 1), 40, 38),
      _test(DateTime(2026, 12, 4), 39, 37),
      _test(DateTime(2026, 12, 7), 40, 38),
    ];
    final result =
        service.evaluate(tests: tests, stats: _stats(42, 40), now: now);

    expect(result.isOld, isFalse);
    expect(result.recentAverageKg, closeTo(39.67, 0.01));
    expect(result.isBelowBest, isTrue); // 39.67 <= 39.9
    expect(result.recentBestHandKg, [42, 40, 39, 40]);
  });

  test('recent tests just under 5% below the best do not warn', () {
    final tests = [
      _test(DateTime(2026, 11, 20), 42, 40),
      _test(DateTime(2026, 12, 1), 40, 38),
      _test(DateTime(2026, 12, 4), 40, 38),
      _test(DateTime(2026, 12, 7), 40, 38),
    ];
    final result =
        service.evaluate(tests: tests, stats: _stats(42, 40), now: now);

    expect(result.isBelowBest, isFalse); // 40 > 39.9
    expect(result.shouldWarn, isFalse);
  });

  test('days are counted from the older of the two hands\' bests', () {
    final tests = [
      _test(DateTime(2026, 10, 1), 42, 30),
      _test(DateTime(2026, 12, 1), 35, 40),
    ];
    final result =
        service.evaluate(tests: tests, stats: _stats(42, 40), now: now);

    expect(result.bestLeft.testedAt, DateTime(2026, 10, 1));
    expect(result.bestRight.testedAt, DateTime(2026, 12, 1));
    expect(result.bestTestedAt, DateTime(2026, 10, 1));
    expect(result.daysSinceBest, 68);
  });

  test('throws when the tests do not give the targets\' max', () {
    final tests = [_test(DateTime(2026, 12, 1), 42, 40)];
    expect(
      () => service.evaluate(tests: tests, stats: _stats(44, 40), now: now),
      throwsStateError,
    );
  });

  test('throws when there are no tests', () {
    expect(
      () => service.evaluate(tests: const [], stats: _stats(42, 40), now: now),
      throwsStateError,
    );
  });
}
