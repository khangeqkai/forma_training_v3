import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'app_theme.dart';

/// Measurements of the live training readout and chart.
///
/// The readout's text style is `AppTextTheme.readout`; its position comes
/// from `TrainingScreenLayout`.
class TrainingDisplayConstants {
  /// The readout's top, from a third of the way down the page
  /// (see TrainingScreenLayout).
  static const double displayVerticalOffset = -AppSpacing.xl;

  /// Padding inside the readout box.
  static const double horizontalPadding = AppSpacing.lg;
  static const double verticalPadding = AppSpacing.md;

  /// The readout box's gradient border, and how much smaller the radius of
  /// its fill is so the fill sits inside the border.
  static const double borderWidth = AppBorderWidth.thick;
  static const double borderRadiusOffset = AppBorderWidth.thick;

  /// Strength of the readout border's gradient.
  static const double borderAlpha = AppOpacity.x30;

  /// Fill under the live force line, fading to nothing at the baseline.
  static const double chartGradientStartAlpha = AppOpacity.x30;
  static const double chartGradientEndAlpha = 0;

  /// The live force line.
  static const double chartLineWidth = 3.0;

  /// How long the chart takes to rescale when the force passes its top.
  /// Short, so the line keeps up with the pull; not a UI motion step.
  static const Duration chartTransitionDuration = Duration(milliseconds: 100);

  /// How often the live chart redraws (60 Hz).
  static const Duration chartUpdateInterval = Duration(milliseconds: 16);
}

/// The readout box's border.
class TrainingDisplayPositioning {
  /// Standard gradient border for the readout box.
  static dynamic createStandardBorder(BuildContext context, {List<Color>? customColors}) {
    return GradientBoxBorder(
      gradient: LinearGradient(
        colors: customColors ?? [
          Theme.of(context).colorScheme.primary.withValues(alpha: TrainingDisplayConstants.borderAlpha),
          AppColors.accent.withValues(alpha: TrainingDisplayConstants.borderAlpha),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      width: TrainingDisplayConstants.borderWidth,
    );
  }
}
