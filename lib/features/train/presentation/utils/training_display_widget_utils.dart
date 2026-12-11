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

/// One line of readout text, centred in the readout box and scaled down
/// when it is wider than the box ("EASE OFF", "Recovery: 30s" on a narrow
/// phone), so it is never cut off or wrapped onto the chart below. The
/// line keeps the readout's full line height when scaled, so the box never
/// changes height between words.
class ReadoutLine extends StatelessWidget {
  const ReadoutLine({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppTextTheme.readout.fontSize! * AppTextTheme.readout.height!,
      child: Center(
        child: FittedBox(fit: BoxFit.scaleDown, child: child),
      ),
    );
  }
}
