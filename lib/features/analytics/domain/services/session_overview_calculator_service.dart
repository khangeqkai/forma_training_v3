import '../entities/pull_entity.dart';
import '../entities/session_overview_entity.dart';
import '../models/temporal_force_data.dart';

/// Service to calculate session overview with left vs right hand comparison
class SessionOverviewCalculatorService {
  /// Calculate session overview from a list of pulls
  static SessionOverviewEntity calculate(List<PullEntity> pulls) {
    // Separate pulls by hand
    final leftPulls = <PullEntity>[];
    final rightPulls = <PullEntity>[];

    for (int i = 0; i < pulls.length; i++) {
      final pull = pulls[i];
      if (pull.hand == HandSelection.left) {
        leftPulls.add(pull);
      } else if (pull.hand == HandSelection.right) {
        rightPulls.add(pull);
      }
    }

    // Calculate metrics for each hand
    final leftMetrics = _calculateHandMetrics(leftPulls, pulls);
    final rightMetrics = _calculateHandMetrics(rightPulls, pulls);

    return SessionOverviewEntity(
      leftHand: leftMetrics,
      rightHand: rightMetrics,
      totalPulls: pulls.length,
    );
  }

  /// Calculate aggregated metrics for one hand
  static HandMetrics _calculateHandMetrics(
    List<PullEntity> handPulls,
    List<PullEntity> allPulls,
  ) {
    if (handPulls.isEmpty) {
      return const HandMetrics(
        totalPulls: 0,
        peakForce: null,
        rfd: null,
        sustainableForce: null,
        contactStrength100ms: null,
        contactStrength200ms: null,
        averageForce: 0.0,
        averageDuration: 0.0,
      );
    }

    // Find best peak force
    BestMetric? bestPeakForce;
    double maxPeakForce = 0.0;
    for (final pull in handPulls) {
      if (pull.maxForce > maxPeakForce) {
        maxPeakForce = pull.maxForce;
        final pullIndex = allPulls.indexOf(pull);
        bestPeakForce = BestMetric(
          value: pull.maxForce,
          pullIndex: pullIndex,
          pull: pull,
        );
      }
    }

    // Find best RFD
    BestMetric? bestRfd;
    double maxRfd = 0.0;
    for (final pull in handPulls) {
      final rfd = pull.rfdResult?.rfdKgPerSecond;
      if (rfd != null && rfd > maxRfd) {
        maxRfd = rfd;
        final pullIndex = allPulls.indexOf(pull);
        bestRfd = BestMetric(
          value: rfd,
          pullIndex: pullIndex,
          pull: pull,
        );
      }
    }

    // Find best sustainable force
    BestMetric? bestSustainable;
    double maxSustainable = 0.0;
    for (final pull in handPulls) {
      final sustainable = pull.sustainableForceResult?.averageForce;
      if (sustainable != null && sustainable > maxSustainable) {
        maxSustainable = sustainable;
        final pullIndex = allPulls.indexOf(pull);
        bestSustainable = BestMetric(
          value: sustainable,
          pullIndex: pullIndex,
          pull: pull,
        );
      }
    }

    // Find best contact strength at 100ms
    BestMetric? bestContact100;
    double maxContact100 = 0.0;
    for (final pull in handPulls) {
      final contact = pull.contactStrengthResult?.rfdAt100ms;
      if (contact != null && contact > maxContact100) {
        maxContact100 = contact;
        final pullIndex = allPulls.indexOf(pull);
        bestContact100 = BestMetric(
          value: contact,
          pullIndex: pullIndex,
          pull: pull,
        );
      }
    }

    // Find best contact strength at 200ms
    BestMetric? bestContact200;
    double maxContact200 = 0.0;
    for (final pull in handPulls) {
      final contact = pull.contactStrengthResult?.rfdAt200ms;
      if (contact != null && contact > maxContact200) {
        maxContact200 = contact;
        final pullIndex = allPulls.indexOf(pull);
        bestContact200 = BestMetric(
          value: contact,
          pullIndex: pullIndex,
          pull: pull,
        );
      }
    }

    // Calculate averages
    final avgForce = handPulls.map((p) => p.maxForce).reduce((a, b) => a + b) / handPulls.length;
    final avgDuration = handPulls.map((p) => p.durationMs).reduce((a, b) => a + b) / handPulls.length;

    return HandMetrics(
      totalPulls: handPulls.length,
      peakForce: bestPeakForce,
      rfd: bestRfd,
      sustainableForce: bestSustainable,
      contactStrength100ms: bestContact100,
      contactStrength200ms: bestContact200,
      averageForce: avgForce,
      averageDuration: avgDuration,
    );
  }
}
