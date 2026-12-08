import 'package:flutter/material.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../domain/entities/session_overview_entity.dart';
import '../../../../core/theme/typography.dart';

/// Session Overview Widget showing left vs right hand comparison
class SessionOverviewWidget extends StatelessWidget {
  final SessionOverviewEntity overview;
  final Function(int pullIndex) onPullTap;

  const SessionOverviewWidget({
    super.key,
    required this.overview,
    required this.onPullTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Text(
            'Session Performance Summary',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: GridTypography.size20 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height20,
                ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          Text(
            'Total Pulls: ${overview.totalPulls}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                  fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height14,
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
                  'LEFT HAND',
                  overview.leftHand,
                  Colors.blue,
                ),
              ),

              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

              // Right Hand
              Expanded(
                child: _buildHandCard(
                  context,
                  'RIGHT HAND',
                  overview.rightHand,
                  Colors.red,
                ),
              ),
            ],
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

          // Session Averages
          _buildSessionAverages(context),
        ],
      ),
    );
  }

  Widget _buildHandCard(
    BuildContext context,
    String title,
    HandMetrics metrics,
    Color accentColor,
  ) {
    if (metrics.totalPulls == 0) {
      return Container(
        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                    fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height14,
                  ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            Text(
              'No pulls',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                  ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                  fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height14,
                ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),

          Text(
            'Total Pulls: ${metrics.totalPulls}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                  fontSize: GridTypography.size11 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height11,
                ),
            textAlign: TextAlign.center,
          ),

          Divider(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            color: accentColor.withValues(alpha: 0.3),
          ),

          // Best Metrics
          Text(
            '🏆 Best Metrics',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w600,
                  fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height12,
                ),
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Peak Force
          _buildMetricItem(
            context,
            '⚡ Peak Force',
            metrics.peakForce != null
                ? '${metrics.peakForce!.value.toStringAsFixed(1)} kg'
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
                ? '${metrics.rfd!.value.toStringAsFixed(1)} kg/s'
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
            '💪 Sustainable',
            metrics.sustainableForce != null
                ? '${metrics.sustainableForce!.value.toStringAsFixed(1)} kg'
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
                ? '${metrics.contactStrength100ms!.value.toStringAsFixed(1)} kg/s'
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
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                  fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height10,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 2)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                  fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height16,
                ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              pullLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: accentColor.withValues(alpha: onTap != null ? 0.8 : 0.5),
                    fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height10,
                    decoration: onTap != null ? TextDecoration.underline : null,
                    decorationColor: accentColor.withValues(alpha: 0.8),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionAverages(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            '📊 Session Averages',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height16,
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
                      'Left',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.blue,
                            fontSize: GridTypography.size11 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height11,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      '${overview.leftHand.averageForce.toStringAsFixed(1)} kg',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.blue,
                            fontWeight: FontWeight.w700,
                            fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height18,
                          ),
                    ),
                  ],
                ),

              // Right Average
              if (overview.rightHand.totalPulls > 0)
                Column(
                  children: [
                    Text(
                      'Right',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.red,
                            fontSize: GridTypography.size11 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height11,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      '${overview.rightHand.averageForce.toStringAsFixed(1)} kg',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.red,
                            fontWeight: FontWeight.w700,
                            fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height18,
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
