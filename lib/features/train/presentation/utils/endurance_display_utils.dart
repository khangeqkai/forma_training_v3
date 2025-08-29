import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/endurance_profile_controller.dart';
import '../providers/max_pull_data_provider.dart';
import '../widgets/endurance_training_display_widget.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../domain/services/endurance_target_calculation_service.dart';

/// Utility functions for endurance training display logic
class EnduranceDisplayUtils {
  /// Check if current value is within target zone for endurance training
  static bool isCurrentValueInTargetZone({
    required WidgetRef ref,
    required double currentValue,
    required EnduranceTargetCalculationService targetCalculationService,
  }) {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    if (selectedProfile == null || currentValue < 0.5) {
      return false;
    }

    // Get current training session to determine which set we're on
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentSession = trainingState.currentSession;
    
    if (currentSession == null) {
      return false;
    }

    // Determine current set based on target hands configuration
    int currentSet;
    switch (selectedProfile.targetHands) {
      case TargetHands.left:
        currentSet = currentSession.leftCurrentSet;
        break;
      case TargetHands.right:
        currentSet = currentSession.rightCurrentSet;
        break;
      case TargetHands.both:
        // For both hands mode, use the currently selected hand's set
        final selectedHand = trainingState.selectedHand;
        currentSet = selectedHand == HandSelection.left 
            ? currentSession.leftCurrentSet 
            : currentSession.rightCurrentSet;
        break;
    }

    // Get max pull statistics from provider - use device-specific stats if preferred device is set
    final maxPullStatsAsync = selectedProfile.preferredDeviceId != null
        ? ref.read(maxPullStatisticsByDeviceProvider(selectedProfile.preferredDeviceId!))
        : ref.read(maxPullStatisticsProvider());
    
    return maxPullStatsAsync.when(
      data: (maxPullStats) {
        // For both-hand mode, use the specific hand for zone calculation
        TargetHands specificHandForZone;
        switch (selectedProfile.targetHands) {
          case TargetHands.left:
          case TargetHands.right:
            specificHandForZone = selectedProfile.targetHands;
            break;
          case TargetHands.both:
            // Use currently selected hand to get hand-specific zone
            final selectedHand = trainingState.selectedHand;
            specificHandForZone = selectedHand == HandSelection.left 
                ? TargetHands.left 
                : TargetHands.right;
            break;
        }
        
        // Calculate target zone for the actual current set with hand-specific calculation
        final targetZone = targetCalculationService.calculateTargetZone(
          profile: selectedProfile,
          currentSet: currentSet,
          maxPullStats: maxPullStats,
          specificHand: specificHandForZone,
        );
        
        if (targetZone == null) {
          return false;
        }
        
        // Check if current value is within target zone bounds
        return currentValue >= targetZone.lowerBound && currentValue <= targetZone.upperBound;
      },
      loading: () => false, // Not in zone while loading
      error: (_, __) => false, // Not in zone on error
    );
  }

  /// Get appropriate pull message based on target hands configuration
  static String getPullMessage(TargetHands targetHands, WidgetRef ref) {
    switch (targetHands) {
      case TargetHands.left:
        return 'PULL LH';
      case TargetHands.right:
        return 'PULL RH';
      case TargetHands.both:
        // For both hands mode, show message based on currently selected hand
        final trainingState = ref.watch(trainingModeControllerProvider);
        final selectedHand = trainingState.selectedHand;
        return selectedHand == HandSelection.left ? 'PULL LH' : 'PULL RH';
    }
  }

  /// Determine what type of rest should follow after rep completion
  static RestType determineRestType(WidgetRef ref) {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentSession = trainingState.currentSession;
    
    if (selectedProfile == null || currentSession == null) return RestType.none;
    
    // For both hands mode, check if both hands are at the same set and at rep 1
    // This indicates both just completed the previous set
    if (selectedProfile.targetHands == TargetHands.both) {
      final bothOnSameSet = currentSession.leftCurrentSet == currentSession.rightCurrentSet;
      final bothAtRep1 = currentSession.leftCurrentRep == 1 && currentSession.rightCurrentRep == 1;
      
      if (bothOnSameSet && bothAtRep1) {
        // Check if this is the final set (both hands completed all sets)
        if (currentSession.leftCurrentSet > currentSession.leftTotalSets) {
          // Training complete
          return RestType.none;
        } else if (currentSession.leftCurrentSet == 1) {
          // First rep of first set for both hands - no rest, go straight to PULL
          return RestType.none;
        } else {
          // Both hands just completed the same set - show rest between sets
          return RestType.betweenSets;
        }
      }
    }
    
    // Handle single hand modes
    if (selectedProfile.targetHands == TargetHands.left) {
      // Check if training is complete
      if (currentSession.leftCurrentSet > currentSession.leftTotalSets) {
        return RestType.none;
      }
      // Check if just completed a set (at rep 1 of a new set)
      if (currentSession.leftCurrentRep == 1 && currentSession.leftCurrentSet > 1) {
        return RestType.betweenSets;
      }
      // Check if first rep of first set - no rest needed for failed first rep
      if (currentSession.leftCurrentRep == 1 && currentSession.leftCurrentSet == 1) {
        return RestType.none;
      }
    } else if (selectedProfile.targetHands == TargetHands.right) {
      // Check if training is complete
      if (currentSession.rightCurrentSet > currentSession.rightTotalSets) {
        return RestType.none;
      }
      // Check if just completed a set (at rep 1 of a new set)  
      if (currentSession.rightCurrentRep == 1 && currentSession.rightCurrentSet > 1) {
        return RestType.betweenSets;
      }
      // Check if first rep of first set - no rest needed for failed first rep
      if (currentSession.rightCurrentRep == 1 && currentSession.rightCurrentSet == 1) {
        return RestType.none;
      }
    }
    
    // Default to rest between reps
    return RestType.betweenReps;
  }
}