import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/training_display_constants.dart';

/// Where things sit on a live training screen (workout, max pull,
/// Playground), measured from the top of the page content under the safe
/// area: the title, the hand boxes, the arrow under the active box, then the
/// kg readout and the chart below it.
///
/// On a tall screen the readout sits a third of the way down and the boxes
/// are full height. On a shorter one the boxes get shorter so they stay
/// under the title; only once they are at their smallest does the readout
/// move down. Nothing covers the title at any height.
class TrainingScreenLayout {
  const TrainingScreenLayout._({
    required this.handBoxTop,
    required this.handBoxHeight,
    required this.arrowTop,
    required this.arrowSize,
    required this.readoutTop,
  });

  /// Gap between the boxes and the readout; the arrow fills it and reaches
  /// into the active box.
  static const double _boxGap = AppSpacing.sm;

  factory TrainingScreenLayout.of(BuildContext context) {
    final media = MediaQuery.of(context);
    final contentHeight = media.size.height - media.padding.vertical;

    // The title row: the larger of its text line and its icon
    final title = Theme.of(context).textTheme.headlineSmall!;
    final titleHeight = math.max(
      title.fontSize! * title.height!,
      ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
    );
    final titleBottom =
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent) +
            titleHeight;
    final highestBoxTop =
        titleBottom + ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);

    final arrowSize =
        ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm);
    final fullBox = ResponsiveUtils.responsiveSpacing(
        context, AppComponentSizes.handContainer);

    final readoutTop = math.max(
      contentHeight / 3 + TrainingDisplayConstants.displayVerticalOffset,
      highestBoxTop + AppComponentSizes.handContainerMin + _boxGap,
    );
    final boxBottom = readoutTop - _boxGap;
    final boxHeight = math.min(fullBox, boxBottom - highestBoxTop);

    return TrainingScreenLayout._(
      handBoxTop: boxBottom - boxHeight,
      handBoxHeight: boxHeight,
      arrowTop: readoutTop - arrowSize,
      arrowSize: arrowSize,
      readoutTop: readoutTop,
    );
  }

  final double handBoxTop;
  final double handBoxHeight;

  /// The arrow under the active box: its top and its size.
  final double arrowTop;
  final double arrowSize;

  /// Top of the kg readout box.
  final double readoutTop;
}
