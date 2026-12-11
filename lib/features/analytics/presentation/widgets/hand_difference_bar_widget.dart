import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../home/domain/services/hand_gap_service.dart';
import '../analytics_strings.dart';

/// How far apart this session's two hands are: the gap as the lead number,
/// which hand is weaker as its label, and a bar growing from the centre
/// towards the stronger hand. Uses [HandGapService], the same gap as Home.
class HandDifferenceBarWidget extends StatelessWidget {
  final double maxLeft;
  final double maxRight;

  const HandDifferenceBarWidget({
    super.key,
    required this.maxLeft,
    required this.maxRight,
  });

  static const double _barHeight = AppSpacing.md;
  static const double _centreLineWidth = 1;

  @override
  Widget build(BuildContext context) {
    // A hand with no pull wasn't tested: there is nothing to compare, and
    // the gap would show as a made-up "100%".
    if (maxLeft == 0 || maxRight == 0) {
      return const SizedBox.shrink();
    }

    final gap = const HandGapService().gapBetween(maxLeft, maxRight);
    final percentage = gap.gapPct;
    final label = switch (gap.weaker) {
      WeakerHand.left => AnalyticsStrings.leftHandWeaker,
      WeakerHand.right => AnalyticsStrings.rightHandWeaker,
      WeakerHand.none => AnalyticsStrings.handsEqual,
    };
    // The bar points at the stronger hand
    final leftStronger = gap.weaker == WeakerHand.right;
    final strongerHandColor =
        leftStronger ? AppColors.chartLeftHand : AppColors.chartRightHand;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return InsightCard(
      title: AnalyticsStrings.handGapTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              InsightValue(value: percentage.toStringAsFixed(0), unit: '%'),
              AppSizedBox.widthSm,
              Expanded(
                child: Text(label, style: InsightText.label(context)),
              ),
            ],
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Container(
            height: _barHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              color: AppColors.metricNeutral.withValues(alpha: AppOpacity.x20),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Center(
                    child: Container(
                      width: _centreLineWidth,
                      color: onSurface.withValues(alpha: AppOpacity.x50),
                    ),
                  ),
                ),
                if (percentage > 0)
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final halfWidth = constraints.maxWidth / 2;
                        // The number shows the real gap; the bar is full at 100%
                        final barWidth =
                            (percentage.clamp(0.0, 100.0) / 100) * halfWidth;
                        return Align(
                          alignment: leftStronger
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: leftStronger ? 0 : halfWidth,
                              right: leftStronger ? halfWidth : 0,
                            ),
                            child: Container(
                              width: barWidth,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.horizontal(
                                  left: leftStronger
                                      ? const Radius.circular(AppBorderRadius.sm)
                                      : Radius.zero,
                                  right: leftStronger
                                      ? Radius.zero
                                      : const Radius.circular(AppBorderRadius.sm),
                                ),
                                color: strongerHandColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
