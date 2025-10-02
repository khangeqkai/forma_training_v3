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
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.inversePrimary, // Playground gradient start
              Theme.of(context).colorScheme.inverseSurface, // Playground gradient end
            ],
          ),
        );
      case 'max_pull':
      case 'sustainable_force':
        // Always show gradient background for max_pull and sustainable_force (overlay handles red fade)
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.inversePrimary, // Gradient start
              Theme.of(context).colorScheme.inverseSurface, // Gradient end
            ],
          ),
        );
      case 'endurance':
      case 'structured_training':
        // Check for success gradient and rest gradient states
        final showSuccessGradient = ref?.watch(successGradientNotifierProvider) ?? false;
        final showRestGradient = ref?.watch(restGradientNotifierProvider) ?? false;

        List<Color> gradientColors;
        if (showSuccessGradient) {
          // Success gradient (green) for DOWN state
          gradientColors = [
            Theme.of(context).colorScheme.inversePrimary, // Dark blue-gray start
            AppColors.enduranceSuccess, // Success green end
          ];
        } else if (showRestGradient) {
          // Rest gradient (blue) for rest between sets
          gradientColors = [
            Theme.of(context).colorScheme.inversePrimary, // Dark blue-gray start
            AppColors.enduranceRestBlue, // Rest blue end
          ];
        } else {
          // Normal gradient
          gradientColors = [
            Theme.of(context).colorScheme.inversePrimary, // Normal gradient start
            Theme.of(context).colorScheme.inverseSurface, // Normal gradient end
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
    if (trainingType == 'playground' || trainingType == 'max_pull' || trainingType == 'sustainable_force' || trainingType == 'endurance' || trainingType == 'structured_training') {
      return Theme.of(context).colorScheme.onInverseSurface;
    }
    return Theme.of(context).colorScheme.primary;
  }

  // Private constructor to prevent instantiation
  const TrainingSessionUtils._();
}