import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/endurance_profile_controller.dart';
import '../providers/rest_gradient_provider.dart';
import '../widgets/endurance_training_display_widget.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import 'endurance_animation_service.dart';

/// Service for managing rest periods in endurance training
class EnduranceRestManager {
  /// Determine what type of rest should follow after a rep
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

  /// Start rest period between reps
  static void startRestBetweenReps({
    required WidgetRef ref,
    required TickerProvider vsync,
    required EnduranceAnimationService animationService,
    required VoidCallback onStateUpdate,
    required VoidCallback onTimerComplete,
  }) {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    if (selectedProfile == null) return;
    
    // Skip rest phase if duration is 0
    if (selectedProfile.restDurationSeconds == 0) {
      onStateUpdate();
      return;
    }
    
    onStateUpdate(); // Update widget state
    
    animationService.startRestTimer(
      duration: selectedProfile.restDurationSeconds,
      vsync: vsync,
      onTimerComplete: onTimerComplete,
      onTimerTick: (tick) {
        // Timer tick handled by caller
      },
    );
  }

  /// Start rest period between sets  
  static void startRestBetweenSets({
    required WidgetRef ref,
    required TickerProvider vsync,
    required EnduranceAnimationService animationService,
    required VoidCallback onStateUpdate,
    required VoidCallback onTimerComplete,
  }) {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    if (selectedProfile == null) return;
    
    // Skip rest phase if duration is 0
    if (selectedProfile.restBetweenSetsSeconds == 0) {
      onStateUpdate();
      return;
    }
    
    onStateUpdate(); // Update widget state
    
    // Show rest gradient background
    Future(() {
      ref.read(restGradientNotifierProvider.notifier).showRestGradient();
    });
    
    animationService.startRestTimer(
      duration: selectedProfile.restBetweenSetsSeconds,
      vsync: vsync,
      onTimerComplete: onTimerComplete,
      onTimerTick: (tick) {
        // Timer tick handled by caller
      },
    );
  }

  /// Stop rest timer and clean up
  static void stopRestTimer({
    required WidgetRef ref,
    required VoidCallback onStateUpdate,
    required VoidCallback? onCheckHoldTimer,
  }) {
    onStateUpdate(); // Reset state
    
    // Hide rest gradient background
    Future(() {
      ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
      
      // Check if user is already in target zone when rest ends
      onCheckHoldTimer?.call();
    });
  }
}