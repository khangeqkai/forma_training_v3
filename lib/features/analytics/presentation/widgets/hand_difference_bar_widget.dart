import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import 'package:flutter/material.dart';

class HandDifferenceBarWidget extends StatelessWidget {
  final double maxLeft;
  final double maxRight;

  const HandDifferenceBarWidget({
    super.key,
    required this.maxLeft,
    required this.maxRight,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate which hand is stronger and by what percentage
    // A hand with no pull wasn't tested: there is nothing to compare, and
    // the gap would show as a made-up "100%".
    if (maxLeft == 0 || maxRight == 0) {
      return const SizedBox.shrink();
    }

    final bool leftStronger;
    final double percentage;
    final Color strongerHandColor;
    final String strongerHandLabel;

    if (maxLeft > maxRight) {
      leftStronger = true;
      final weaker = maxRight;
      final stronger = maxLeft;
      percentage = (stronger - weaker) / weaker * 100;
      strongerHandColor = AppColors.chartLeftHand;
      strongerHandLabel = 'Left hand stronger';
    } else if (maxRight > maxLeft) {
      leftStronger = false;
      final weaker = maxLeft;
      final stronger = maxRight;
      percentage = (stronger - weaker) / weaker * 100;
      strongerHandColor = AppColors.chartRightHand;
      strongerHandLabel = 'Right hand stronger';
    } else {
      // Equal strength
      leftStronger = true;
      percentage = 0.0;
      strongerHandColor = AppColors.metricNeutral;
      strongerHandLabel = 'Equal strength';
    }

    return SizedBox(
      height: AppComponentHeights.trainingCardSmall,
      child: GlassCard(
borderRadius: AppBorderRadius.lg,
padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    strongerHandLabel,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: strongerHandColor,
                          fontWeight: FontWeight.w600,
                        ),
                  ),

                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.sm)),

                  // Horizontal difference bar
                  Container(
                    height: AppSpacing.md,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                      color: AppColors.metricNeutral.withValues(alpha: AppOpacity.x20),
                    ),
                    child: Stack(
                      children: [
                        // Center line
                        Positioned.fill(
                          child: Center(
                            child: Container(
                              width: 1,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x50),
                            ),
                          ),
                        ),
                        // Strength difference bar extending from center
                        if (percentage > 0)
                          Positioned.fill(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final halfWidth = constraints.maxWidth / 2;
                                // The text shows the real gap; the bar is full at 100%
                                final barWidth =
                                    (percentage.clamp(0.0, 100.0) / 100) * halfWidth;
                                
                                return Row(
                                  children: [
                                    // Left half (for left stronger bars)
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: leftStronger
                                            ? Container(
                                                width: barWidth,
                                                decoration: BoxDecoration(
                                                  borderRadius: const BorderRadius.only(
                                                    topLeft: Radius.circular(AppBorderRadius.sm),
                                                    bottomLeft: Radius.circular(AppBorderRadius.sm),
                                                  ),
                                                  color: strongerHandColor,
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ),
                                    // Center divider (invisible)
                                    const SizedBox(width: 1),
                                    // Right half (for right stronger bars) 
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: !leftStronger
                                            ? Container(
                                                width: barWidth,
                                                decoration: BoxDecoration(
                                                  borderRadius: const BorderRadius.only(
                                                    topRight: Radius.circular(AppBorderRadius.sm),
                                                    bottomRight: Radius.circular(AppBorderRadius.sm),
                                                  ),
                                                  color: strongerHandColor,
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),

                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.xs)),

                  Text(
                    '${percentage.toStringAsFixed(1)}% difference',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
                        ),
                  ),
                ],
              ),
),
    );
  }
}