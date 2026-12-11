import '../../../train/domain/entities/max_pull_test_entity.dart';

/// Which hand pulled less in a test.
enum WeakerHand { left, right, none }

/// The gap between hands in one test.
class HandGapEntry {
  const HandGapEntry({
    required this.testedAt,
    required this.gapPct,
    required this.weaker,
  });

  final DateTime testedAt;

  /// (stronger − weaker) / stronger × 100.
  final double gapPct;
  final WeakerHand weaker;
}

/// Hand balance over recent max pull tests on one device.
class HandGapSummary {
  const HandGapSummary({
    required this.current,
    required this.recent,
    required this.largestRecent,
  });

  /// The latest test.
  final HandGapEntry current;

  /// Latest tests, oldest first (up to [HandGapService.barTests]).
  final List<HandGapEntry> recent;

  /// The widest gap among the last [HandGapService.lookbackTests] tests,
  /// when it is wider than the current one; null otherwise.
  final HandGapEntry? largestRecent;
}

/// Works out how far apart the two hands are, test by test.
class HandGapService {
  const HandGapService();

  static const barTests = 4;
  static const lookbackTests = 8;

  /// Null with fewer than two tests of both hands. A test of one hand has
  /// no gap to show, so it is not counted.
  HandGapSummary? summarize(List<MaxPullTestEntity> tests) {
    final entries = tests.where((t) => t.testedBothHands).map(_entry).toList()
      ..sort((a, b) => b.testedAt.compareTo(a.testedAt));
    if (entries.length < 2) return null;

    final current = entries.first;
    final lookback = entries.take(lookbackTests).toList();
    final widest = lookback.reduce((a, b) => b.gapPct > a.gapPct ? b : a);

    return HandGapSummary(
      current: current,
      recent: entries.take(barTests).toList().reversed.toList(),
      largestRecent: widest.gapPct > current.gapPct ? widest : null,
    );
  }

  /// The gap between two pulls, (stronger − weaker) / stronger × 100, and
  /// which hand pulled less. Every screen that shows a hand gap uses this, so
  /// a test shows the same gap everywhere.
  ({double gapPct, WeakerHand weaker}) gapBetween(
      double leftKg, double rightKg) {
    final stronger = leftKg > rightKg ? leftKg : rightKg;
    final weakerKg = leftKg < rightKg ? leftKg : rightKg;
    final weaker = leftKg == rightKg
        ? WeakerHand.none
        : (leftKg < rightKg ? WeakerHand.left : WeakerHand.right);
    return (gapPct: (stronger - weakerKg) / stronger * 100, weaker: weaker);
  }

  HandGapEntry _entry(MaxPullTestEntity test) {
    final gap = gapBetween(test.leftKg, test.rightKg);
    return HandGapEntry(
      testedAt: test.createdAt,
      gapPct: gap.gapPct,
      weaker: gap.weaker,
    );
  }
}
