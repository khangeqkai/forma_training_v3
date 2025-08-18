import 'package:flutter/material.dart';

class TrainingSessionUtils {
  /// Get background decoration for different training types
  static BoxDecoration? getBackgroundDecoration(
    BuildContext context, 
    String trainingType, {
    bool hasReachedThreshold = false,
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
        // Same gradient background as max_pull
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