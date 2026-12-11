import '../../../../core/widgets/motion/arrival.dart';
import '../analytics_strings.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/session_overview_entity.dart';
import 'insight_force_format.dart';
import '../../../../core/widgets/tap_target.dart';

/// Session Overview Widget showing left vs right hand comparison
class SessionOverviewWidget extends ConsumerWidget {
  final SessionOverviewEntity overview;
  final Function(int pullIndex) onPullTap;

  const SessionOverviewWidget({
    super.key,
    required this.overview,
    required this.onPullTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Text(
            AnalyticsStrings.sessionPerformanceSummary,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            AnalyticsStrings.totalPulls(overview.totalPulls),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppSpacing.lg),

          // Left vs Right comparison cards
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Hand
              Expanded(
                child: _buildHandCard(
                  context,
                  force,
                  AnalyticsStrings.leftHand.toUpperCase(),
                  overview.leftHand,
                  AppColors.chartLeftHand,
                ),
              ),

              const SizedBox(width: AppSpacing.sm),

              // Right Hand
              Expanded(
                child: _buildHandCard(
                  context,
                  force,
                  AnalyticsStrings.rightHand.toUpperCase(),
                  overview.rightHand,
                  AppColors.chartRightHand,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Session Averages
          _buildSessionAverages(context, force),
        ],
      ),
    );
  }

  Widget _buildHandCard(
    BuildContext context,
    InsightForceFormat force,
    String title,
    HandMetrics metrics,
    Color accentColor,
  ) {
    if (metrics.totalPulls == 0) {
      return Arrive(child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: AppOpacity.x05),
          borderRadius: BorderRadius.circular(AppBorderRadius.sm),
          border: Border.all(
            color: accentColor.withValues(alpha: AppOpacity.x30),
            width: AppBorderWidth.thick,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: accentColor,
                    fontWeight: AppFontWeight.emphasis,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AnalyticsStrings.noPulls,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textTertiary,
                  ),
            ),
          ],
        ),
      ));
    }

    return Arrive(child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: AppOpacity.x05),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        border: Border.all(
          color: accentColor.withValues(alpha: AppOpacity.x30),
          width: AppBorderWidth.thick,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: accentColor,
                  fontWeight: AppFontWeight.emphasis,
                ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppSpacing.xs),

          Text(
            AnalyticsStrings.totalPulls(metrics.totalPulls),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textTertiary,
                ),
            textAlign: TextAlign.center,
          ),

          Divider(
            height: AppSpacing.md,
            color: accentColor.withValues(alpha: AppOpacity.x30),
          ),

          // Best Metrics
          Text(
            AnalyticsStrings.bestMetrics,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: accentColor,
                  fontWeight: AppFontWeight.emphasis,
                ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Peak Force
          _buildMetricItem(
            context,
            AnalyticsStrings.peakForce,
            metrics.peakForce != null
                ? force.withUnit(metrics.peakForce!.value)
                : '-/-',
            metrics.peakForce != null
                ? 'Pull #${metrics.peakForce!.pullIndex + 1}'
                : 'N/A',
            accentColor,
            metrics.peakForce != null
                ? () => onPullTap(metrics.peakForce!.pullIndex)
                : null,
          ),

          // RFD
          _buildMetricItem(
            context,
            '📈 Best RFD',
            metrics.rfd != null
                ? force.rateWithUnit(metrics.rfd!.value, decimals: 1)
                : '-/-',
            metrics.rfd != null
                ? 'Pull #${metrics.rfd!.pullIndex + 1}'
                : 'N/A',
            accentColor,
            metrics.rfd != null
                ? () => onPullTap(metrics.rfd!.pullIndex)
                : null,
          ),

          // Sustainable Force
          _buildMetricItem(
            context,
            AnalyticsStrings.sustainable,
            metrics.sustainableForce != null
                ? force.withUnit(metrics.sustainableForce!.value)
                : '-/-',
            metrics.sustainableForce != null
                ? 'Pull #${metrics.sustainableForce!.pullIndex + 1}'
                : 'N/A',
            accentColor,
            metrics.sustainableForce != null
                ? () => onPullTap(metrics.sustainableForce!.pullIndex)
                : null,
          ),

          // Contact Strength
          _buildMetricItem(
            context,
            '🎯 Contact @100ms',
            metrics.contactStrength100ms != null
                ? force.rateWithUnit(metrics.contactStrength100ms!.value, decimals: 1)
                : '-/-',
            metrics.contactStrength100ms != null
                ? 'Pull #${metrics.contactStrength100ms!.pullIndex + 1}'
                : 'N/A',
            accentColor,
            metrics.contactStrength100ms != null
                ? () => onPullTap(metrics.contactStrength100ms!.pullIndex)
                : null,
          ),
        ],
      ),
    ));
  }

  Widget _buildMetricItem(
    BuildContext context,
    String label,
    String value,
    String pullLabel,
    Color accentColor,
    VoidCallback? onTap, // Made optional
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: accentColor,
                ),
          ),
          TapTarget(
            onTap: onTap,
            child: Text(
              pullLabel,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: onTap != null ? accentColor : AppColors.textTertiary,
                    decoration: onTap != null ? TextDecoration.underline : null,
                    decorationColor: accentColor.withValues(alpha: AppOpacity.x80),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionAverages(BuildContext context, InsightForceFormat force) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.control.withValues(alpha: AppOpacity.x05),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x20),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            AnalyticsStrings.sessionAverages,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),

          const SizedBox(height: AppSpacing.sm),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Left Average
              if (overview.leftHand.totalPulls > 0)
                Column(
                  children: [
                    Text(
                      AnalyticsStrings.left,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.chartLeftHand,
                            fontWeight: AppFontWeight.emphasis,
                          ),
                    ),
                    Text(
                      force.withUnit(overview.leftHand.averageForce),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.chartLeftHand,
                          ),
                    ),
                  ],
                ),

              // Right Average
              if (overview.rightHand.totalPulls > 0)
                Column(
                  children: [
                    Text(
                      AnalyticsStrings.right,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.chartRightHand,
                            fontWeight: AppFontWeight.emphasis,
                          ),
                    ),
                    Text(
                      force.withUnit(overview.rightHand.averageForce),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.chartRightHand,
                          ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
