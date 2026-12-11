import '../../../../core/widgets/motion/arrival.dart';
import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/pull_entity.dart';
import '../../domain/models/temporal_force_data.dart';

/// Overview card showing the most important pull metrics at a glance
class PullOverviewCardWidget extends ConsumerWidget {
  final PullEntity pull;

  const PullOverviewCardWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    return Arrive(child: Container(
      padding: const EdgeInsets.all(
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.control.withValues(alpha: AppOpacity.x15),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x30),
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
                AnalyticsStrings.pullNumber(pull.pullNumber),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: pull.hand == HandSelection.left
                      ? AppColors.chartLeftHand.withValues(alpha: AppOpacity.x20)
                      : AppColors.chartRightHand.withValues(alpha: AppOpacity.x20),
                  borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                ),
                child: Text(
                  pull.handLabel,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: pull.hand == HandSelection.left
                            ? AppColors.chartLeftHand
                            : AppColors.chartRightHand,
                        fontWeight: AppFontWeight.emphasis,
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
                AnalyticsStrings.peakForce,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
              ),
              Text(
                force.withUnit(pull.maxForce),
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AnalyticsStrings.durationLabel(pull.formattedDuration),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ],
      ),
    ));
  }
}
