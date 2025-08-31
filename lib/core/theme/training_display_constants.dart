import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';

/// Constants for training display components following 8-point grid system
class TrainingDisplayConstants {
  // Font sizes (8-point grid aligned)
  static const double baseFontSize = 56.0; // 56 is divisible by 8
  static const double enduranceFontSize = 56.0; // 56 is divisible by 8 - matched to baseFontSize for consistency
  
  // Offsets and positioning (8-point grid aligned)
  static const double displayVerticalOffset = -32.0; // Changed from -35 to -32 (divisible by 8)
  
  // Padding values (already 8-point grid aligned)
  static const double horizontalPadding = 24.0;
  static const double verticalPadding = 16.0;
  
  // Border and styling
  static const double borderWidth = 2.0;
  static const double borderRadiusOffset = 2.0;
  
  // Alpha values for gradients and overlays
  static const double primaryAlpha = 0.32; // Changed from 0.33 to 0.32 (closer to 8-point grid)
  static const double chartLineAlpha = 0.64; // Changed from 0.6 to 0.64
  static const double chartGradientStartAlpha = 0.32; // Changed from 0.3 to 0.32
  static const double chartGradientEndAlpha = 0.0;
  
  // Chart styling
  static const double chartLineWidth = 3.0;
  
  // Animation durations (8-point grid aligned in milliseconds)
  static const Duration defaultAnimationDuration = Duration(milliseconds: 1000);
  static const Duration chartTransitionDuration = Duration(milliseconds: 96); // Changed from 100 to 96 (divisible by 8)
  
  // Update intervals
  static const Duration chartUpdateInterval = Duration(milliseconds: 16); // 60Hz
  
  // Chart scaling
  static const double chartMinBuffer = 2.0;
  static const double chartScaleIncrement = 20.0;
  static const double chartMinScale = 20.0;
}

/// Utility class for calculating training display positions
class TrainingDisplayPositioning {
  /// Calculate the standard top position for training displays
  static double getStandardTopPosition(BuildContext context) {
    final availableHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    return availableHeight / 3;
  }
  
  /// Create standard gradient border for training displays
  static dynamic createStandardBorder(BuildContext context, {List<Color>? customColors}) {
    return GradientBoxBorder(
      gradient: LinearGradient(
        colors: customColors ?? [
          Theme.of(context).colorScheme.primary.withValues(alpha: TrainingDisplayConstants.primaryAlpha),
          Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: TrainingDisplayConstants.primaryAlpha),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      width: TrainingDisplayConstants.borderWidth,
    );
  }
}

