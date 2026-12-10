import '../entities/repetition_entity.dart';
import 'max_pull_statistics_service.dart';
import 'target_load_resolver.dart';

/// Service for calculating target zones and chart scaling for structured training
class StructuredTrainingTargetService {
  /// Target in kg for the rep, or null when it has none (a rest) or the
  /// max it is a percent of is not known (still loading, or missing).
  double? calculateTargetPower({
    required RepetitionEntity repetition,
    required TargetPowerMode targetPowerMode,
    MaxPullStatistics? maxPullStats,
    required RepetitionType currentHandType,
  }) {
    final targetLoad = repetition.targetLoad;
    if (targetLoad == null) return null; // Rest reps have no target
    if (targetPowerMode != TargetPowerMode.manual && maxPullStats == null) {
      return null;
    }
    try {
      return TargetLoadResolver.toKg(
        mode: targetPowerMode,
        targetLoad: targetLoad,
        hand: currentHandType,
        maxes: maxPullStats == null
            ? null
            : TargetLoadResolver.liveMaxes(targetPowerMode, maxPullStats),
      );
    } on TargetMaxMissing {
      return null;
    }
  }

  /// Calculate target zone boundaries (±10% of target)
  StructuredTrainingTargetZone? calculateTargetZone({
    required RepetitionEntity repetition,
    required TargetPowerMode targetPowerMode,
    MaxPullStatistics? maxPullStats,
    required RepetitionType currentHandType,
  }) {
    final targetPower = calculateTargetPower(
      repetition: repetition,
      targetPowerMode: targetPowerMode,
      maxPullStats: maxPullStats,
      currentHandType: currentHandType,
    );

    if (targetPower == null) return null;

    // Calculate ±10% zone
    const zonePercentage = 0.10; // 10%
    final zoneRange = targetPower * zonePercentage;

    return StructuredTrainingTargetZone(
      targetValue: targetPower,
      upperBound: targetPower + zoneRange,
      lowerBound: targetPower - zoneRange,
      zonePercentage: zonePercentage,
    );
  }

  /// Calculate optimal chart scale to display target zone effectively
  /// Maintains consistent visual position and gap size for all target weights
  StructuredTrainingChartScale calculateOptimalChartScale(
      StructuredTrainingTargetZone targetZone) {
    // Calculate the target zone height (±10% gap)
    final zoneHeight = targetZone.upperBound - targetZone.lowerBound;

    // Make chart window a multiple of zone height for consistent visual gap
    const zoneMultiplier = 5.0; // Chart shows 5x the zone height
    final chartWindowHeight = zoneHeight * zoneMultiplier;

    // Fixed position: upper line always at 90% of chart height
    const upperLinePosition = 0.90;

    // Calculate chart bounds so upper bound is at 90% of window
    final chartMinY = targetZone.upperBound - (chartWindowHeight * upperLinePosition);
    final chartMaxY = chartMinY + chartWindowHeight;

    return StructuredTrainingChartScale(
      minY: chartMinY,
      maxY: chartMaxY,
      targetZone: targetZone,
    );
  }
}

/// Data class for structured training target zone
class StructuredTrainingTargetZone {
  final double targetValue;
  final double upperBound;
  final double lowerBound;
  final double zonePercentage;

  const StructuredTrainingTargetZone({
    required this.targetValue,
    required this.upperBound,
    required this.lowerBound,
    required this.zonePercentage,
  });

  @override
  String toString() {
    return 'StructuredTrainingTargetZone(target: ${targetValue.toStringAsFixed(1)}kg, range: ${lowerBound.toStringAsFixed(1)}-${upperBound.toStringAsFixed(1)}kg)';
  }
}

/// Data class for chart scaling configuration
class StructuredTrainingChartScale {
  final double minY;
  final double maxY;
  final StructuredTrainingTargetZone targetZone;

  const StructuredTrainingChartScale({
    required this.minY,
    required this.maxY,
    required this.targetZone,
  });

  @override
  String toString() {
    return 'StructuredTrainingChartScale(chartY: ${minY.toStringAsFixed(1)}-${maxY.toStringAsFixed(1)}kg, ${targetZone.toString()})';
  }
}
