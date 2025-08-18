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
        // For average, we still use overall average as hand-specific averages are complex
        if (maxPullStats?.averageMax == null) return null;
        return (maxPullStats!.averageMax! * powerPercentage) / 100.0;
        
      case PowerMode.percentTodaysMaxPull:
        // For today's max, we use overall today's max as hand-specific today's data is complex
        if (maxPullStats?.todaysMax == null) return null;
        return (maxPullStats!.todaysMax! * powerPercentage) / 100.0;
        
      case PowerMode.manual:
        return profile.manualPowerKg.toDouble();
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
        // For both hands, use the weaker hand as the limiting factor
        if (stats.leftHandMax != null && stats.rightHandMax != null) {
          return stats.leftHandMax! < stats.rightHandMax! 
              ? stats.leftHandMax! 
              : stats.rightHandMax!;
        }
        return stats.allTimeMax; // Fallback to overall max
    }
  }
  
  /// Calculate target zone boundaries (±10% from target)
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
  /// Uses same scaling rules as max pull mode (0-based, 20kg increments)
  EnduranceChartScale calculateOptimalChartScale(EnduranceTargetZone targetZone) {
    // Add buffer above target zone to ensure visibility
    const bufferKg = 2.0; // Same buffer as max pull mode
    final targetMaxWithBuffer = targetZone.upperBound + bufferKg;
    
    // Use same scaling logic as max pull mode:
    // Round up to nearest 20kg increment
    // For example: 18kg -> 20kg, 22kg -> 40kg, 42kg -> 60kg
    final scaledMaxY = ((targetMaxWithBuffer / 20.0).ceil() * 20.0).toDouble();
    
    // Ensure minimum scale of 20kg (same as max pull mode)
    final chartMaxY = scaledMaxY < 20.0 ? 20.0 : scaledMaxY;
    
    // Always start from 0 (same as max pull mode)
    const chartMinY = 0.0;
    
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