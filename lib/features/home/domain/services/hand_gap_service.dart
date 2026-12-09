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

  HandGapEntry _entry(MaxPullTestEntity test) {
    final stronger = test.bestHandKg;
    final weakerKg = test.leftKg < test.rightKg ? test.leftKg : test.rightKg;
    final weaker = test.leftKg == test.rightKg
        ? WeakerHand.none
        : (test.leftKg < test.rightKg ? WeakerHand.left : WeakerHand.right);
    return HandGapEntry(
      testedAt: test.createdAt,
      gapPct: (stronger - weakerKg) / stronger * 100,
      weaker: weaker,
    );
  }
}
