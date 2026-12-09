import '../entities/max_pull_test_entity.dart';
import 'max_pull_statistics_service.dart';

/// A hand's best max pull and the test it came from.
class MaxPullBest {
  const MaxPullBest({required this.kg, required this.testedAt});

  final double kg;
  final DateTime testedAt;
}

/// How current the max behind "% of max pull" targets is.
class MaxPullFreshness {
  const MaxPullFreshness({
    required this.bestLeft,
    required this.bestRight,
    required this.daysSinceBest,
    required this.recentBestHandKg,
    required this.recentAverageKg,
    required this.isOld,
    required this.isBelowBest,
  });

  final MaxPullBest bestLeft;
  final MaxPullBest bestRight;

  /// Days since the older of the two hands' bests.
  final int daysSinceBest;

  /// Best-hand max of the most recent tests, oldest first (up to
  /// [MaxPullFreshnessService.sparklineTests]).
  final List<double> recentBestHandKg;

  /// Mean best-hand max of the last [MaxPullFreshnessService.recentTests]
  /// tests; null with fewer tests than that.
  final double? recentAverageKg;

  /// The best is at least [MaxPullFreshnessService.oldAfterDays] days old.
  final bool isOld;

  /// Recent tests average clearly below the best.
  final bool isBelowBest;

  bool get shouldWarn => isOld || isBelowBest;

  /// The stronger hand's best, i.e. the overall best.
  double get bestKg => bestLeft.kg > bestRight.kg ? bestLeft.kg : bestRight.kg;

  /// Date of the older of the two hands' bests.
  DateTime get bestTestedAt => bestLeft.testedAt.isBefore(bestRight.testedAt)
      ? bestLeft.testedAt
      : bestRight.testedAt;
}

/// Works out whether the max pull behind percentage targets is still a fair
/// picture of the athlete: how old it is, and whether recent tests fall short.
class MaxPullFreshnessService {
  const MaxPullFreshnessService();

  static const oldAfterDays = 30;
  static const recentTests = 3;
  static const sparklineTests = 6;

  /// Recent average at or below this share of the best counts as below it.
  static const belowBestRatio = 0.95;

  /// [tests] must be the same tests [stats] was calculated from (all of the
  /// device's tests). Throws [StateError] when there are none, or when the
  /// best found here is not the best the targets use.
  MaxPullFreshness evaluate({
    required List<MaxPullTestEntity> tests,
    required MaxPullStatistics stats,
    required DateTime now,
  }) {
    if (tests.isEmpty) {
      throw StateError('No max pull tests to check the targets against');
    }

    // Same rule as MaxPullStatisticsService.calculateStatistics: the highest
    // value per hand over every test. On a tie the latest test counts.
    final bestLeft = _best(tests, (t) => t.leftKg);
    final bestRight = _best(tests, (t) => t.rightKg);
    if (bestLeft.kg != stats.leftHandMax ||
        bestRight.kg != stats.rightHandMax) {
      throw StateError(
          'Max pull history (${bestLeft.kg} / ${bestRight.kg} kg) does not '
          'match the targets\' max (${stats.leftHandMax} / '
          '${stats.rightHandMax} kg)');
    }

    final newestFirst = [...tests]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final bestKg = bestLeft.kg > bestRight.kg ? bestLeft.kg : bestRight.kg;

    double? recentAverage;
    if (newestFirst.length >= recentTests) {
      final recent = newestFirst.take(recentTests).map((t) => t.bestHandKg);
      recentAverage = recent.reduce((a, b) => a + b) / recentTests;
    }

    final olderBest = bestLeft.testedAt.isBefore(bestRight.testedAt)
        ? bestLeft.testedAt
        : bestRight.testedAt;
    final days = _calendarDaysBetween(olderBest, now);

    return MaxPullFreshness(
      bestLeft: bestLeft,
      bestRight: bestRight,
      daysSinceBest: days,
      recentBestHandKg: newestFirst
          .take(sparklineTests)
          .map((t) => t.bestHandKg)
          .toList()
          .reversed
          .toList(),
      recentAverageKg: recentAverage,
      isOld: days >= oldAfterDays,
      isBelowBest:
          recentAverage != null && recentAverage <= bestKg * belowBestRatio,
    );
  }

  MaxPullBest _best(
    List<MaxPullTestEntity> tests,
    double Function(MaxPullTestEntity) value,
  ) {
    MaxPullTestEntity? best;
    for (final test in tests) {
      if (best == null ||
          value(test) > value(best) ||
          (value(test) == value(best) &&
              test.createdAt.isAfter(best.createdAt))) {
        best = test;
      }
    }
    return MaxPullBest(kg: value(best!), testedAt: best.createdAt);
  }

  int _calendarDaysBetween(DateTime from, DateTime to) {
    final a = DateTime(from.year, from.month, from.day);
    final b = DateTime(to.year, to.month, to.day);
    // Rounded: a daylight-saving change makes one day 23 or 25 hours.
    return (b.difference(a).inHours / 24).round();
  }
}
