import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/training_display_constants.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/border_radius.dart';

/// Shared utilities for training display widgets to eliminate code duplication
/// Generic generic training display utilities
class TrainingDisplayWidgetUtils {
  /// Get the standard top position for training display widgets
  static double getTopPosition(BuildContext context) {
    return TrainingDisplayPositioning.getStandardTopPosition(context);
  }

  /// Get the standard vertical offset for training display widgets
  static Offset getVerticalOffset(BuildContext context) {
    return const Offset(
      0,
      TrainingDisplayConstants.displayVerticalOffset
    );
  }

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
    return EdgeInsets.symmetric(
      horizontal: ResponsiveUtils.responsiveSpacing(context, TrainingDisplayConstants.horizontalPadding),
      vertical: ResponsiveUtils.responsiveSpacing(context, TrainingDisplayConstants.verticalPadding),
    );
  }

  /// Create standard text style for training display widgets
  static TextStyle? getStandardTextStyle(BuildContext context, {double? customFontSize}) {
    return Theme.of(context).textTheme.headlineLarge?.copyWith(
      color: Theme.of(context).colorScheme.primary,
      fontWeight: FontWeight.w700,
      fontSize: customFontSize ?? TrainingDisplayConstants.enduranceFontSize,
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
