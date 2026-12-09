import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/success_gradient_provider.dart';
import '../providers/rest_gradient_provider.dart';
import '../../../../core/theme/colors.dart';

class TrainingSessionUtils {
  /// Get background decoration for different training types
  static BoxDecoration? getBackgroundDecoration(
    BuildContext context, 
    String trainingType, {
    bool hasReachedThreshold = false,
    WidgetRef? ref,
  }) {
    switch (trainingType) {
      case 'playground':
        return const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.backgroundTop, // Playground gradient start
              AppColors.playgroundEnd, // Playground gradient end
            ],
          ),
        );
      case 'max_pull':
        // Always show gradient background for max_pull (overlay handles red fade)
        return const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.backgroundTop, // Gradient start
              AppColors.playgroundEnd, // Gradient end
            ],
          ),
        );
      case 'structured_training':
        // Check for success gradient and rest gradient states
        final showSuccessGradient = ref?.watch(successGradientNotifierProvider) ?? false;
        final showRestGradient = ref?.watch(restGradientNotifierProvider) ?? false;

        List<Color> gradientColors;
        if (showSuccessGradient) {
          // Success gradient (green) for DOWN state
          gradientColors = [
            AppColors.backgroundTop, // Dark blue-gray start
            AppColors.success, // Success green end
          ];
        } else if (showRestGradient) {
          // Rest gradient (blue) for rest between sets
          gradientColors = [
            AppColors.backgroundTop, // Dark blue-gray start
            AppColors.rest, // Rest blue end
          ];
        } else {
          // Normal gradient
          gradientColors = [
            AppColors.backgroundTop, // Normal gradient start
            AppColors.playgroundEnd, // Normal gradient end
          ];
        }

        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradientColors,
          ),
        );
      default:
        return null;
    }
  }

  /// Get back button icon color for different training types
  static Color getBackButtonIconColor(BuildContext context, String trainingType) {
    if (trainingType == 'playground' || trainingType == 'max_pull' || trainingType == 'structured_training') {
      return Theme.of(context).colorScheme.onSurface;
    }
    return Theme.of(context).colorScheme.primary;
  }

  // Private constructor to prevent instantiation
  const TrainingSessionUtils._();
}