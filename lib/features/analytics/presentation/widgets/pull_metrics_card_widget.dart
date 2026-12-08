import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/pull_entity.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../../../core/theme/typography.dart';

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
    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Pull number, hand, peak force (most important metric)
          _buildHeader(context),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Three-column metrics: Contact Strength | Rising Phase | Hold
          Row(
            children: [
              Expanded(child: _buildContactStrengthMetric(context)),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Expanded(child: _buildRisingPhaseMetric(context)),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Expanded(child: _buildHoldMetric(context)),
            ],
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Secondary row: Duration and sustainable force
          _buildSecondaryMetrics(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Pull number and hand
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pull #${pull.pullNumber}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height18,
                  ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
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

        // Peak force (PRIMARY metric - biggest)
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Peak Force',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                    fontSize: GridTypography.size11 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height11,
                  ),
            ),
            Text(
              '${pull.maxForce.toStringAsFixed(1)} kg',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: GridTypography.size28 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height28,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContactStrengthMetric(BuildContext context) {
    final contactResult = pull.contactStrengthResult;

    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
      decoration: BoxDecoration(
        color: Colors.purple.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contact Strength',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.purple.withValues(alpha: 0.8),
                  fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height10,
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
          if (contactResult != null) ...[
            // Show both 100ms and 200ms RFD values
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contactResult.rfdAt100ms.toStringAsFixed(0),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.purple,
                              fontWeight: FontWeight.w700,
                              fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                              height: GridTypography.height16,
                            ),
                      ),
                      Text(
                        'kg/s @100ms',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                              fontSize: GridTypography.size8 * ResponsiveUtils.responsiveFontScale(context),
                              height: GridTypography.height8,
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
                        contactResult.rfdAt200ms.toStringAsFixed(0),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.purple.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w700,
                              fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                              height: GridTypography.height16,
                            ),
                      ),
                      Text(
                        'kg/s @200ms',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                              fontSize: GridTypography.size8 * ResponsiveUtils.responsiveFontScale(context),
                              height: GridTypography.height8,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ] else
            Text(
              'N/A',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
        ],
      ),
    );
  }

  Widget _buildRisingPhaseMetric(BuildContext context) {
    final rfdResult = pull.rfdResult;

    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rising Phase',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.orange.withValues(alpha: 0.8),
                  fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height10,
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
          if (rfdResult != null) ...[
            Text(
              rfdResult.rfdSlope.toStringAsFixed(0),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.orange,
                    fontWeight: FontWeight.w700,
                    fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height18,
                  ),
            ),
            Text(
              'kg/s (70-100%)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                    fontSize: GridTypography.size9 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height9,
                  ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 2)),
            Text(
              '${rfdResult.windowDuration.toStringAsFixed(2)}s window',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.orange.withValues(alpha: 0.7),
                    fontSize: GridTypography.size9 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height9,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ] else
            Text(
              'N/A',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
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
        color: Colors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Time Near Peak',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.blue.withValues(alpha: 0.8),
                  fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height10,
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
          if (sustainResult != null) ...[
            Text(
              sustainResult.durationSeconds.toStringAsFixed(2),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.blue,
                    fontWeight: FontWeight.w700,
                    fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height18,
                  ),
            ),
            Text(
              'seconds',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                    fontSize: GridTypography.size9 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height9,
                  ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 2)),
            Text(
              'Above ${(sustainResult.thresholdPercent * 100).toInt()}% of peak',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.blue.withValues(alpha: 0.7),
                    fontSize: GridTypography.size9 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height9,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ] else
            Text(
              'N/A',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
        ],
      ),
    );
  }

  Widget _buildSecondaryMetrics(BuildContext context) {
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
            '${sustainableResult.averageForce.toStringAsFixed(1)} kg (${(sustainableResult.sustainRatio * 100).toInt()}%)',
          ),
      ],
    );
  }

  Widget _buildSecondaryMetric(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height10,
              ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 2)),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height12,
              ),
        ),
      ],
    );
  }
}
