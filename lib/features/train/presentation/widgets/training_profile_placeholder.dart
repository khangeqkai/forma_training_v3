import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/insight_placeholder.dart';

/// The workout list while the workouts load: a few collapsed workout cards
/// (name, summary, play button) at the real cards' height.
class TrainingProfilePlaceholder extends StatelessWidget {
  const TrainingProfilePlaceholder({super.key, this.count = 3});

  final int count;

  /// Widths of a card's name and summary.
  static const double _nameWidth = 160;
  static const double _summaryWidth = 224;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isMobile = ResponsiveUtils.isMobile(context);
    return Column(
      children: [
        for (var i = 0; i < count; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: GlassCard(
              width: double.infinity,
              height: ResponsiveUtils.isSmallMobile(context)
                  ? AppComponentHeights.trainingCardSmall
                  : AppComponentHeights.trainingCardStandard,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? AppSpacing.lg : AppSpacing.xl,
                vertical: isMobile ? AppSpacing.md : AppSpacing.lg,
              ),
              child: InsightPlaceholder(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PlaceholderText(text.titleLarge!, width: _nameWidth),
                          const SizedBox(height: AppSpacing.xs),
                          PlaceholderText(text.bodySmall!,
                              width: _summaryWidth),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const PlaceholderBox(
                      width: AppComponentHeights.buttonMedium,
                      height: AppComponentHeights.buttonMedium,
                      radius: AppBorderRadii.full,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
