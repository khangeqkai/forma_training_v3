import '../entities/repetition_entity.dart';
import 'max_pull_statistics_service.dart';

/// The max of each hand that a percent target is a percent of.
class HandMaxes {
  const HandMaxes({this.left, this.right});

  final double? left;
  final double? right;

  /// The hand's max. A stored 0 is a hand that was not tested, so no max.
  double? forHand(RepetitionType hand) {
    final value = switch (hand) {
      RepetitionType.left => left,
      RepetitionType.right => right,
      RepetitionType.rest => null,
    };
    return value == null || value <= 0 ? null : value;
  }
}

/// A percent target whose max is missing has no kg value.
class TargetMaxMissing implements Exception {
  const TargetMaxMissing(this.message);
  final String message;

  @override
  String toString() => message;
}

/// The one place that turns a planned target load into kg.
///
/// A rep's `targetLoad` is kg in manual mode and a percent in the other
/// modes. Live training, analytics and saving all convert through here, so
/// a percent is never read as kg.
abstract final class TargetLoadResolver {
  /// [targetLoad] in kg for [hand]. Throws [TargetMaxMissing] when [mode]
  /// needs a max that [maxes] does not have.
  static double toKg({
    required TargetPowerMode mode,
    required double targetLoad,
    required RepetitionType hand,
    HandMaxes? maxes,
  }) {
    if (mode == TargetPowerMode.manual) return targetLoad;
    final max = maxes?.forHand(hand);
    if (max == null) {
      throw TargetMaxMissing(mode == TargetPowerMode.percentTodaysMaxPull
          ? 'no max pull of the ${hand.name} hand on the day'
          : 'no max pull of the ${hand.name} hand');
    }
    return max * targetLoad / 100.0;
  }

  /// The maxes [mode] takes its percent of, from live statistics: best
  /// ever per hand, or best today per hand. Null in manual mode.
  static HandMaxes? liveMaxes(TargetPowerMode mode, MaxPullStatistics stats) =>
      switch (mode) {
        TargetPowerMode.manual => null,
        TargetPowerMode.percentMaxPull =>
          HandMaxes(left: stats.leftHandMax, right: stats.rightHandMax),
        TargetPowerMode.percentTodaysMaxPull =>
          HandMaxes(left: stats.todaysLeftMax, right: stats.todaysRightMax),
      };

  /// The hands [profileSets] train, for checking every one has a max.
  static Set<RepetitionType> handsTrained(
          Iterable<Iterable<RepetitionEntity>> profileSets) =>
      {
        for (final reps in profileSets)
          for (final rep in reps)
            if (rep.type != RepetitionType.rest) rep.type,
      };
}
