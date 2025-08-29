import '../entities/endurance_profile_entity.dart';
import '../services/endurance_target_calculation_service.dart';
import '../services/max_pull_statistics_service.dart';
import '../../../device/domain/entities/training_session_entity.dart';

/// Service for validating if current value is within endurance target zone
class EnduranceTargetZoneService {
  final EnduranceTargetCalculationService _targetCalculationService = 
      EnduranceTargetCalculationService();

  /// Check if current value is within the target zone for endurance training
  bool isCurrentValueInTargetZone({
    required double currentValue,
    required EnduranceProfileEntity profile,
    required TrainingSessionEntity session,
    required HandSelection selectedHand,
    required MaxPullStatistics maxPullStats,
  }) {
    // Basic validation
    if (currentValue < 0.5) {
      return false;
    }

    // Determine current set based on target hands configuration
    int currentSet;
    switch (profile.targetHands) {
      case TargetHands.left:
        currentSet = session.leftCurrentSet;
        break;
      case TargetHands.right:
        currentSet = session.rightCurrentSet;
        break;
      case TargetHands.both:
        // For both hands mode, use the currently selected hand's set
        currentSet = selectedHand == HandSelection.left 
            ? session.leftCurrentSet 
            : session.rightCurrentSet;
        break;
    }

    // For both-hand mode, use the specific hand for zone calculation
    TargetHands specificHandForZone;
    switch (profile.targetHands) {
      case TargetHands.left:
      case TargetHands.right:
        specificHandForZone = profile.targetHands;
        break;
      case TargetHands.both:
        // Use currently selected hand to get hand-specific zone
        specificHandForZone = selectedHand == HandSelection.left 
            ? TargetHands.left 
            : TargetHands.right;
        break;
    }

    // Calculate target zone for the actual current set with hand-specific calculation
    final targetZone = _targetCalculationService.calculateTargetZone(
      profile: profile,
      currentSet: currentSet,
      maxPullStats: maxPullStats,
      specificHand: specificHandForZone,
    );
    
    if (targetZone == null) {
      return false;
    }
    
    // Check if current value is within target zone bounds
    return currentValue >= targetZone.lowerBound && currentValue <= targetZone.upperBound;
  }
}