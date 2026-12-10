import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/success_gradient_provider.dart';
import '../providers/rest_gradient_provider.dart';
import '../providers/hold_zone_provider.dart';
import '../../domain/services/hold_zone_tracker.dart';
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
          // Rep done (DOWN after a full hold): gold
          gradientColors = [
            AppColors.backgroundTop,
            AppColors.gold500,
          ];
        } else if (showRestGradient) {
          // Rest gradient (blue) for rest between sets
          gradientColors = [
            AppColors.backgroundTop, // Dark blue-gray start
            AppColors.rest, // Rest blue end
          ];
        } else {
          // During a hold the screen says where the force is against the
          // target zone; otherwise it is the normal app background.
          final zone = ref?.watch(holdZoneNotifierProvider) ?? HoldZone.none;
          gradientColors = [
            AppColors.backgroundTop,
            switch (zone) {
              HoldZone.none => AppColors.backgroundBottom,
              HoldZone.inZone => AppColors.success,
              HoldZone.under => AppColors.danger,
              HoldZone.over => AppColors.warning,
            },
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