import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/pull_entity.dart';
import '../../domain/models/temporal_force_data.dart';

/// Widget displaying comprehensive pull metrics with neutral, research-based presentation
/// Shows Contact Strength + Rising Phase + Hold metrics separately
class PullMetricsCardWidget extends ConsumerWidget {
  final PullEntity pull;

  const PullMetricsCardWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x20),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Pull number, hand, peak force (most important metric)
          _buildHeader(context, force),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Three-column metrics: Contact Strength | Rising Phase | Hold
          Row(
            children: [
              Expanded(child: _buildContactStrengthMetric(context, force)),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Expanded(child: _buildRisingPhaseMetric(context, force)),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Expanded(child: _buildHoldMetric(context)),
            ],
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Secondary row: Duration and sustainable force
          _buildSecondaryMetrics(context, force),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, InsightForceFormat force) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Pull number and hand
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AnalyticsStrings.pullNumber(pull.pullNumber),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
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
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),

        // Peak force (PRIMARY metric - biggest)
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              AnalyticsStrings.peakForce,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                  ),
            ),
            Text(
              force.withUnit(pull.maxForce),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContactStrengthMetric(BuildContext context, InsightForceFormat force) {
    final contactResult = pull.contactStrengthResult;

    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
      decoration: BoxDecoration(
        color: AppColors.metricContact.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AnalyticsStrings.contactStrength,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.metricContact.withValues(alpha: AppOpacity.x80),
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          if (contactResult != null) ...[
            // Show both 100ms and 200ms RFD values
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        force.convert(contactResult.rfdAt100ms).toStringAsFixed(0),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.metricContact,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        AnalyticsStrings.rateAt100ms(force.rateUnit),
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                            ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        force.convert(contactResult.rfdAt200ms).toStringAsFixed(0),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.metricContact.withValues(alpha: AppOpacity.x80),
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        AnalyticsStrings.rateAt200ms(force.rateUnit),
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ] else
            Text(
              AnalyticsStrings.nA,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.metricNeutral,
                  ),
            ),
        ],
      ),
    );
  }

  Widget _buildRisingPhaseMetric(BuildContext context, InsightForceFormat force) {
    final rfdResult = pull.rfdResult;

    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
      decoration: BoxDecoration(
        color: AppColors.metricRising.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AnalyticsStrings.risingPhase,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.metricRising.withValues(alpha: AppOpacity.x80),
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          if (rfdResult != null) ...[
            Text(
              force.convert(rfdResult.rfdSlope).toStringAsFixed(0),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.metricRising,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(
              AnalyticsStrings.rateRising70100(force.rateUnit),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                  ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
            Text(
              '${rfdResult.windowDuration.toStringAsFixed(2)}s window',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.metricRising.withValues(alpha: AppOpacity.x70),
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ] else
            Text(
              AnalyticsStrings.nA,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.metricNeutral,
                  ),
            ),
        ],
      ),
    );
  }

  Widget _buildHoldMetric(BuildContext context) {
    final sustainResult = pull.sustainDurationResult;

    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
      decoration: BoxDecoration(
        color: AppColors.metricNearPeak.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AnalyticsStrings.timeNearPeak,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.metricNearPeak.withValues(alpha: AppOpacity.x80),
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          if (sustainResult != null) ...[
            Text(
              sustainResult.durationSeconds.toStringAsFixed(2),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.metricNearPeak,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(
              AnalyticsStrings.seconds,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                  ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
            Text(
              AnalyticsStrings.abovePercentOfPeak((sustainResult.thresholdPercent * 100).toInt()),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.metricNearPeak.withValues(alpha: AppOpacity.x70),
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ] else
            Text(
              AnalyticsStrings.nA,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.metricNeutral,
                  ),
            ),
        ],
      ),
    );
  }

  Widget _buildSecondaryMetrics(BuildContext context, InsightForceFormat force) {
    final sustainableResult = pull.sustainableForceResult;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildSecondaryMetric(
          context,
          'Duration',
          pull.formattedDuration,
        ),
        if (sustainableResult != null)
          _buildSecondaryMetric(
            context,
            'Sustainable (${(sustainableResult.windowDurationMs / 1000).toStringAsFixed(1)}s window)',
            '${force.withUnit(sustainableResult.averageForce)} (${(sustainableResult.sustainRatio * 100).toInt()}%)',
          ),
      ],
    );
  }

  Widget _buildSecondaryMetric(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
              ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
