import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/training_display_constants.dart';
import '../../../../core/theme/app_theme.dart';

/// Shared utilities for training display widgets to eliminate code duplication
/// Generic generic training display utilities
class TrainingDisplayWidgetUtils {
  /// Create standard border for training display widgets
  static dynamic getBorder(BuildContext context, dynamic style) {
    if (style.borderGradient?.isNotEmpty == true) {
      return GradientBoxBorder(
        gradient: LinearGradient(
          colors: style.borderGradient!,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        width: TrainingDisplayConstants.borderWidth,
      );
    }

    return TrainingDisplayPositioning.createStandardBorder(context);
  }

  /// Create standard padding for training display widgets
  static EdgeInsets getStandardPadding(BuildContext context) {
    return const EdgeInsets.symmetric(
      horizontal: TrainingDisplayConstants.horizontalPadding,
      vertical: TrainingDisplayConstants.verticalPadding,
    );
  }

  /// Create standard text style for training display widgets
  static TextStyle getStandardTextStyle(BuildContext context) {
    return AppTextTheme.readout.copyWith(
      color: Theme.of(context).colorScheme.primary,
    );
  }

  /// Create standard container decoration for training display widgets
  static BoxDecoration getStandardContainerDecoration(BuildContext context, dynamic style) {
    return BoxDecoration(
      color: style.backgroundColor,
      borderRadius: AppBorderRadii.lg,
      border: getBorder(context, style),
    );
  }

  /// Create standard animated wrapper
  static Widget createAnimatedWrapper({
    required Widget child,
    required dynamic style,
  }) {
    return AnimatedOpacity(
      duration: style.animationDuration,
      curve: style.animationCurve,
      opacity: 1.0,
      child: child,
    );
  }
}
