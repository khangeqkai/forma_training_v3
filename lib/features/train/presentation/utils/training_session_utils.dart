import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/success_gradient_provider.dart';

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
        // Always show gradient background for max_pull (overlay handles red fade)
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
        // Check for success gradient state
        final showSuccessGradient = ref?.watch(successGradientNotifierProvider) ?? false;
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: showSuccessGradient
                ? [
                    const Color(0xFF282B32), // Dark blue-gray start
                    const Color(0xFF78F16D), // Success green end
                  ]
                : [
                    Theme.of(context).colorScheme.inversePrimary, // Normal gradient start
                    Theme.of(context).colorScheme.inverseSurface, // Normal gradient end
                  ],
          ),
        );
      default:
        return null;
    }
  }

  /// Get back button icon color for different training types
  static Color getBackButtonIconColor(BuildContext context, String trainingType) {
    if (trainingType == 'playground' || trainingType == 'max_pull' || trainingType == 'endurance') {
      return Theme.of(context).colorScheme.onInverseSurface;
    }
    return Theme.of(context).colorScheme.primary;
  }

  // Private constructor to prevent instantiation
  const TrainingSessionUtils._();
}