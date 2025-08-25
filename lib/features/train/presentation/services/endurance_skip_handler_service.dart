import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/success_gradient_provider.dart';
import '../providers/rest_gradient_provider.dart';
import '../widgets/endurance_training_display_widget.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import 'endurance_animation_service.dart';

/// Service for handling skip operations in endurance training display
class EnduranceSkipHandlerService {
  /// Handle external skip trigger based on current endurance state
  static void handleExternalSkip({
    required BuildContext context,
    required WidgetRef ref,
    required EnduranceAnimationService animationService,
    required bool isInRestPhase,
    required RestType currentRestType,
    required bool isInHoldPhase,
    required bool isShowingDown,
    required VoidCallback onStateUpdate,
  }) {
    debugPrint('🔄 [EnduranceSkipHandler] Handling external skip...');
    debugPrint('  - In rest phase: $isInRestPhase');
    debugPrint('  - Rest type: $currentRestType');
    debugPrint('  - In hold phase: $isInHoldPhase');
    debugPrint('  - Showing down: $isShowingDown');
    
    // Cancel all timers without disposing controllers (allows reuse)
    animationService.cancelAllTimers();
    
    // Reset the skip flags immediately after processing
    Future.microtask(() {
      ref.read(trainingModeControllerProvider.notifier).resetSkipFlags();
    });
    
    if (isInRestPhase) {
      // Handle skip during rest periods
      if (currentRestType == RestType.betweenSets) {
        // Skip only the rest between sets - proceed to next set
        debugPrint('🔄 [EnduranceSkipHandler] Skipping rest between sets');
        _skipRestBetweenSets(ref, onStateUpdate);
      } else if (currentRestType == RestType.betweenReps) {
        // Skip the entire rep during rest between reps
        debugPrint('🔄 [EnduranceSkipHandler] Skipping entire rep during rest between reps');
        _skipEntireRep(ref, onStateUpdate);
      }
    } else {
      // Handle skip during active training (hold, down, pull)
      debugPrint('🔄 [EnduranceSkipHandler] Skipping current rep during active training');
      _skipCurrentRep(ref, onStateUpdate);
    }
  }

  /// Skip only the rest period between sets
  static void _skipRestBetweenSets(WidgetRef ref, VoidCallback onStateUpdate) {
    onStateUpdate(); // Reset widget state
    
    Future(() {
      ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
      // No rep progression needed - just end the rest
    });
  }

  /// Skip entire rep during rest between reps
  static void _skipEntireRep(WidgetRef ref, VoidCallback onStateUpdate) {
    onStateUpdate(); // Reset widget state
    
    Future(() {
      ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
      
      // Fail and progress the rep atomically
      ref.read(trainingModeControllerProvider.notifier).skipEnduranceRepAtomic();
    });
  }

  /// Skip current rep during active training
  static void _skipCurrentRep(WidgetRef ref, VoidCallback onStateUpdate) {
    onStateUpdate(); // Reset widget state
    
    Future(() {
      ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
      
      // Fail and progress the rep atomically
      ref.read(trainingModeControllerProvider.notifier).skipEnduranceRepAtomic();
    });
  }
}