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
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Text(
            AnalyticsStrings.sessionPerformanceSummary,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          Text(
            AnalyticsStrings.totalPulls(overview.totalPulls),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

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

              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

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

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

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
      return Container(
        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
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
                    fontWeight: FontWeight.w700,
                  ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            Text(
              AnalyticsStrings.noPulls,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x50),
                  ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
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
                  fontWeight: FontWeight.w700,
                ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),

          Text(
            AnalyticsStrings.totalPulls(metrics.totalPulls),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                ),
            textAlign: TextAlign.center,
          ),

          Divider(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            color: accentColor.withValues(alpha: AppOpacity.x30),
          ),

          // Best Metrics
          Text(
            AnalyticsStrings.bestMetrics,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w600,
                ),
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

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
    );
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
      padding: EdgeInsets.only(
        bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
          TapTarget(
            onTap: onTap,
            child: Text(
              pullLabel,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: accentColor.withValues(alpha: onTap != null ? 0.8 : 0.5),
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
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: AppOpacity.x05),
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
                  fontWeight: FontWeight.w700,
                ),
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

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
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      force.withUnit(overview.leftHand.averageForce),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.chartLeftHand,
                            fontWeight: FontWeight.w700,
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
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      force.withUnit(overview.rightHand.averageForce),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.chartRightHand,
                            fontWeight: FontWeight.w700,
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
