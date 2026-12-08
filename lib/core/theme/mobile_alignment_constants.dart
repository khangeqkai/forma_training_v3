import 'package:flutter/material.dart';

import 'bottom_bar_geometry.dart';
import 'responsive_helpers.dart';
import 'spacing.dart';
import 'training_display_constants.dart';

/// Lines training charts up with the bottom bar.
class MobileAlignmentUtils {
  const MobileAlignmentUtils._();

  /// Padding inside a training chart, around the plot area.
  static double chartInternalPadding(BuildContext context) =>
      ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);

  /// [chartInternalPadding] on all sides.
  static EdgeInsets getChartPadding(BuildContext context) =>
      EdgeInsets.all(chartInternalPadding(context));

  /// Bottom padding for a training chart that puts its zero line level with
  /// the bottom bar's button center.
  ///
  /// Built from [BottomBarGeometry], so moving or resizing the bar moves the
  /// baseline with it. The shadow and line-width terms are optical
  /// corrections tuned on device.
  static double chartBottomPaddingForBaseline(BuildContext context) {
    final geometry = BottomBarGeometry.of(context);
    return geometry.buttonCenterAboveSafeArea -
        BottomBarGeometry.buttonShadowOffsetY -
        chartInternalPadding(context) +
        TrainingDisplayConstants.chartLineWidth;
  }
}
