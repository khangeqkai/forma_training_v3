import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/border_radius.dart';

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
    if (maxLeft == 0 && maxRight == 0) {
      return const SizedBox.shrink(); // No data to show
    }

    final bool leftStronger;
    final double percentage;
    final Color strongerHandColor;
    final String strongerHandLabel;

    if (maxLeft > maxRight) {
      leftStronger = true;
      final weaker = maxRight;
      final stronger = maxLeft;
      percentage = weaker == 0 
          ? 100.0 
          : ((stronger - weaker) / weaker * 100).clamp(0.0, 100.0);
      strongerHandColor = AppColors.chartLeftHand;
      strongerHandLabel = 'Left hand stronger';
    } else if (maxRight > maxLeft) {
      leftStronger = false;
      final weaker = maxLeft;
      final stronger = maxRight;
      percentage = weaker == 0 
          ? 100.0 
          : ((stronger - weaker) / weaker * 100).clamp(0.0, 100.0);
      strongerHandColor = AppColors.chartRightHand;
      strongerHandLabel = 'Right hand stronger';
    } else {
      // Equal strength
      leftStronger = true;
      percentage = 0.0;
      strongerHandColor = Colors.grey;
      strongerHandLabel = 'Equal strength';
    }

    return SizedBox(
      height: 112,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(
                context, AppBorderRadius.card)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(
                      context, AppBorderRadius.card)),
              border: Border.all(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
            child: Padding(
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
                    height: 16,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey.withValues(alpha: 0.2),
                    ),
                    child: Stack(
                      children: [
                        // Center line
                        Positioned.fill(
                          child: Center(
                            child: Container(
                              width: 1,
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                        // Strength difference bar extending from center
                        if (percentage > 0)
                          Positioned.fill(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final halfWidth = constraints.maxWidth / 2;
                                final barWidth = (percentage / 100) * halfWidth;
                                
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
                                                    topLeft: Radius.circular(8),
                                                    bottomLeft: Radius.circular(8),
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
                                                    topRight: Radius.circular(8),
                                                    bottomRight: Radius.circular(8),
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
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}