import '../entities/repetition_entity.dart';
import 'max_pull_statistics_service.dart';

/// Service for calculating target zones and chart scaling for structured training
class StructuredTrainingTargetService {
  /// Calculate target power value in kg based on repetition configuration
  double? calculateTargetPower({
    required RepetitionEntity repetition,
    required TargetPowerMode targetPowerMode,
    MaxPullStatistics? maxPullStats,
    required RepetitionType currentHandType,
  }) {
    final targetLoad = repetition.targetLoad;
    if (targetLoad == null) return null; // Rest reps have no target

    switch (targetPowerMode) {
      case TargetPowerMode.manual:
        // Direct kg value
        return targetLoad;

      case TargetPowerMode.percentMaxPull:
        final maxValue = _getMaxValueForHand(maxPullStats, currentHandType);
        if (maxValue == null) return null;
        return (maxValue * targetLoad) / 100.0;

      case TargetPowerMode.percentTodaysMaxPull:
        final todaysValue = _getTodaysValueForHand(maxPullStats, currentHandType);
        if (todaysValue == null) return null;
        return (todaysValue * targetLoad) / 100.0;
    }
  }

  /// Get the appropriate max value based on hand type
  double? _getMaxValueForHand(MaxPullStatistics? stats, RepetitionType handType) {
    if (stats == null) return null;

    switch (handType) {
      case RepetitionType.left:
        return stats.leftHandMax;
      case RepetitionType.right:
        return stats.rightHandMax;
      case RepetitionType.rest:
        return null; // Rest has no max
    }
  }

  /// Get the appropriate today's value based on hand type
  double? _getTodaysValueForHand(MaxPullStatistics? stats, RepetitionType handType) {
    if (stats == null) return null;

    switch (handType) {
      case RepetitionType.left:
      case RepetitionType.right:
        // Use overall today's max as best approximation for hand-specific
        return stats.todaysMax;
      case RepetitionType.rest:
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
