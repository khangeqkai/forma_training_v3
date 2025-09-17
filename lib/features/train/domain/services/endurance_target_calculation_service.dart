import '../entities/endurance_profile_entity.dart';
import 'max_pull_statistics_service.dart';

class EnduranceTargetCalculationService {
  /// Calculate target power value in kg based on endurance profile configuration
  /// Uses MaxPullStatistics data with hand-specific calculations
  double? calculateTargetPower({
    required EnduranceProfileEntity profile,
    required int currentSet,
    MaxPullStatistics? maxPullStats,
    TargetHands? specificHand, // Optional: for hand-specific calculations
  }) {
    // Get power percentage for current set
    final powerPercentage = _getPowerPercentageForSet(profile, currentSet);
    
    // Determine which hand's data to use
    final effectiveTargetHands = specificHand ?? profile.targetHands;
    
    switch (profile.powerMode) {
      case PowerMode.percentMaxPull:
        final maxValue = _getMaxValueForHands(maxPullStats, effectiveTargetHands);
        if (maxValue == null) return null;
        return (maxValue * powerPercentage) / 100.0;
        
      case PowerMode.percentAverageMaxPull:
        final averageValue = _getAverageValueForHands(maxPullStats, effectiveTargetHands);
        if (averageValue == null) return null;
        return (averageValue * powerPercentage) / 100.0;
        
      case PowerMode.percentTodaysMaxPull:
        final todaysValue = _getTodaysValueForHands(maxPullStats, effectiveTargetHands);
        if (todaysValue == null) return null;
        return (todaysValue * powerPercentage) / 100.0;
        
      case PowerMode.manual:
        // In manual mode, power is direct kg value - no calculation needed
        return powerPercentage.toDouble();
    }
  }
  
  /// Get the appropriate max value based on target hands
  double? _getMaxValueForHands(MaxPullStatistics? stats, TargetHands targetHands) {
    if (stats == null) return null;
    
    switch (targetHands) {
      case TargetHands.left:
        return stats.leftHandMax;
      case TargetHands.right:
        return stats.rightHandMax;
      case TargetHands.both:
        // For both hands mode called directly, use the weaker hand as the limiting factor
        // This case should rarely be hit now that we pass specific hands for zone calculations
        if (stats.leftHandMax != null && stats.rightHandMax != null) {
          return stats.leftHandMax! < stats.rightHandMax! 
              ? stats.leftHandMax! 
              : stats.rightHandMax!;
        }
        return stats.allTimeMax; // Fallback to overall max
    }
  }
  
  /// Get the appropriate average value based on target hands
  double? _getAverageValueForHands(MaxPullStatistics? stats, TargetHands targetHands) {
    if (stats == null) return null;
    
    switch (targetHands) {
      case TargetHands.left:
        // For hand-specific average, we use the overall average as the best approximation
        // since calculating hand-specific averages would require complex session analysis
        return stats.averageMax;
      case TargetHands.right:
        return stats.averageMax;
      case TargetHands.both:
        return stats.averageMax;
    }
  }
  
  /// Get the appropriate today's value based on target hands
  double? _getTodaysValueForHands(MaxPullStatistics? stats, TargetHands targetHands) {
    if (stats == null) return null;
    
    switch (targetHands) {
      case TargetHands.left:
        // For hand-specific today's max, we use the overall today's max as the best approximation
        // since calculating hand-specific today's maxes would require complex session analysis
        return stats.todaysMax;
      case TargetHands.right:
        return stats.todaysMax;
      case TargetHands.both:
        return stats.todaysMax;
    }
  }
  
  /// Calculate target zone boundaries (minimum threshold is target - 10%, no upper limit)
  EnduranceTargetZone? calculateTargetZone({
    required EnduranceProfileEntity profile,
    required int currentSet,
    MaxPullStatistics? maxPullStats,
    TargetHands? specificHand, // Optional: for hand-specific calculations
  }) {
    final targetPower = calculateTargetPower(
      profile: profile,
      currentSet: currentSet,
      maxPullStats: maxPullStats,
      specificHand: specificHand,
    );
    
    if (targetPower == null) return null;
    
    // Calculate ±10% zone
    const zonePercentage = 0.10; // 10%
    final zoneRange = targetPower * zonePercentage;
    
    return EnduranceTargetZone(
      targetValue: targetPower,
      upperBound: targetPower + zoneRange,
      lowerBound: targetPower - zoneRange,
      zonePercentage: zonePercentage,
    );
  }
  
  /// Get power percentage for specific set from profile configuration
  int _getPowerPercentageForSet(EnduranceProfileEntity profile, int currentSet) {
    // Ensure set index is valid (1-based to 0-based)
    final setIndex = currentSet - 1;
    if (setIndex < 0 || setIndex >= profile.setsConfig.length) {
      // Fallback to first set configuration if invalid index
      return profile.setsConfig.isNotEmpty ? profile.setsConfig.first.power : 40;
    }
    
    return profile.setsConfig[setIndex].power;
  }
  
  /// Calculate optimal chart scale to display target zone effectively
  /// Maintains consistent visual position and gap size for all target weights
  EnduranceChartScale calculateOptimalChartScale(EnduranceTargetZone targetZone) {
    // Solution: Make chart window proportional to target zone size
    // This ensures the gap always appears the same visual size
    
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
    
    return EnduranceChartScale(
      minY: chartMinY,
      maxY: chartMaxY,
      targetZone: targetZone,
    );
  }
}

/// Data class for endurance target zone
class EnduranceTargetZone {
  final double targetValue;
  final double upperBound;
  final double lowerBound;
  final double zonePercentage;
  
  const EnduranceTargetZone({
    required this.targetValue,
    required this.upperBound,
    required this.lowerBound,
    required this.zonePercentage,
  });
  
  @override
  String toString() {
    return 'EnduranceTargetZone(target: ${targetValue.toStringAsFixed(1)}kg, range: ${lowerBound.toStringAsFixed(1)}-${upperBound.toStringAsFixed(1)}kg)';
  }
}

/// Data class for chart scaling configuration
class EnduranceChartScale {
  final double minY;
  final double maxY;
  final EnduranceTargetZone targetZone;
  
  const EnduranceChartScale({
    required this.minY,
    required this.maxY,
    required this.targetZone,
  });
  
  @override
  String toString() {
    return 'EnduranceChartScale(chartY: ${minY.toStringAsFixed(1)}-${maxY.toStringAsFixed(1)}kg, ${targetZone.toString()})';
  }
}