import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/pull_entity.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../../../core/theme/typography.dart';

/// Overview card showing the most important pull metrics at a glance
class PullOverviewCardWidget extends ConsumerWidget {
  final PullEntity pull;

  const PullOverviewCardWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Pull info and hand
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pull #${pull.pullNumber}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: GridTypography.size20 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height20,
                    ),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  vertical: ResponsiveUtils.responsiveSpacing(context, 4),
                ),
                decoration: BoxDecoration(
                  color: pull.hand == HandSelection.left
                      ? AppColors.chartLeftHand.withValues(alpha: 0.2)
                      : AppColors.chartRightHand.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  pull.handLabel,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: pull.hand == HandSelection.left
                            ? AppColors.chartLeftHand
                            : AppColors.chartRightHand,
                        fontWeight: FontWeight.w600,
                        fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height12,
                      ),
                ),
              ),
            ],
          ),

          // Peak force (most important metric)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Peak Force',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                      fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height12,
                    ),
              ),
              Text(
                '${pull.maxForce.toStringAsFixed(1)} kg',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: GridTypography.size32 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height32,
                    ),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
              Text(
                'Duration: ${pull.formattedDuration}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                      fontSize: GridTypography.size11 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height11,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
