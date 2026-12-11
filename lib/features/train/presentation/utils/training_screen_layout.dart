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

    // The title row: the larger of its text line (one line, at the phone's
    // text size) and its icon
    final title = Theme.of(context).textTheme.headlineSmall!;
    final titleHeight = math.max(
      media.textScaler.scale(title.fontSize!) * title.height!,
      AppIconSizes.lg,
    );
    final titleBottom =
        AppSpacing.pageContent +
            titleHeight;
    final highestBoxTop =
        titleBottom + AppSpacing.md;

    const arrowSize =
        AppIconSizes.sm;
    const fullBox = AppComponentSizes.handContainer;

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

  /// Height of the readout box: one line of [AppTextTheme.readout] inside
  /// its padding and border. The readout ignores the phone's text size
  /// ([TrainingReadoutSlot]), so this is the same on every phone.
  static double get readoutHeight =>
      AppTextTheme.readout.fontSize! * AppTextTheme.readout.height! +
      TrainingDisplayConstants.verticalPadding * 2 +
      TrainingDisplayConstants.borderWidth * 2;
}

/// The place of the live readout box on a training screen's [Stack]: under
/// the hand boxes, full width.
///
/// The readout is already the biggest text on the screen and its box has a
/// fixed height that the chart is placed under, so it is drawn at its own
/// size whatever the phone's text size: larger text would overlap the number
/// and its unit, and the chart.
class TrainingReadoutSlot extends StatelessWidget {
  const TrainingReadoutSlot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Positioned stays the outermost widget (see CLAUDE.md, Common Issues)
    return Positioned(
      top: TrainingScreenLayout.of(context).readoutTop,
      left: 0,
      right: 0,
      child: MediaQuery.withNoTextScaling(child: child),
    );
  }
}
