import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/pull_entity.dart';

/// Contact Strength section showing early explosive force (0-200ms)
class ContactStrengthSectionWidget extends ConsumerWidget {
  // Plot height; grid-aligned stand-in for the former 150.
  static const double _chartHeight = 152;

  final PullEntity pull;

  const ContactStrengthSectionWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    final contactResult = pull.contactStrengthResult;

    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: AppColors.metricContact.withValues(alpha: AppOpacity.x05),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        border: Border.all(
          color: AppColors.metricContact.withValues(alpha: AppOpacity.x30),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            children: [
              Icon(
                Icons.flash_on,
                color: AppColors.metricContact,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AnalyticsStrings.contactStrength,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.metricContact,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      AnalyticsStrings.earlyExplosiveForceGeneration0200ms,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          if (contactResult != null) ...[
            // Chart showing 0-200ms region
            SizedBox(
              height: _chartHeight,
              child: _buildContactStrengthChart(context, force, contactResult),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

            // Metrics
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'RFD @ 100ms',
                    force.rateWithUnit(contactResult.rfdAt100ms),
                    '${force.withUnit(contactResult.forceAt100ms)} reached',
                  ),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'RFD @ 200ms',
                    force.rateWithUnit(contactResult.rfdAt200ms),
                    '${force.withUnit(contactResult.forceAt200ms)} reached',
                  ),
                ),
              ],
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

            // Explanation
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              decoration: BoxDecoration(
                color: AppColors.metricContact.withValues(alpha: AppOpacity.x05),
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              child: Text(
                AnalyticsStrings.measuresHowQuicklyYouGenerateForce,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                    ),
              ),
            ),
          ] else
            Center(
              child: Text(
                AnalyticsStrings.insufficientDataForContactStrengthAnalysis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x50),
                    ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContactStrengthChart(
      BuildContext context, InsightForceFormat force, contactResult) {
    // Get data points for the first 250ms for context
    final maxTimestamp = pull.dataPoints.isEmpty ? 0.0 : pull.dataPoints.first.timestampMs + 250;
    final relevantPoints = pull.dataPoints
        .where((p) => p.timestampMs <= maxTimestamp)
        .toList();

    if (relevantPoints.isEmpty) {
      return const Center(child: Text(AnalyticsStrings.noDataAvailable));
    }

    // Normalize timestamps to start from 0
    final startTime = relevantPoints.first.timestampMs;
    final spots = relevantPoints.map((p) {
      final relativeTime = p.timestampMs - startTime;
      return FlSpot(relativeTime, p.force);
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: pull.maxForce / 4,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x10),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${force.convert(value).round()}',
                  style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              interval: 50,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}ms',
                  style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                  ),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x20),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppColors.metricContact,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.metricContact.withValues(alpha: AppOpacity.x10),
            ),
          ),
        ],
        // Highlight 100ms and 200ms marks
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: 100,
              color: AppColors.metricContact.withValues(alpha: AppOpacity.x50),
              strokeWidth: 2,
              dashArray: const [5, 5],
              label: VerticalLineLabel(
                show: true,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: AppColors.metricContact,
                  fontWeight: FontWeight.w700,
                ),
                labelResolver: (line) => '100ms',
              ),
            ),
            VerticalLine(
              x: 200,
              color: AppColors.metricContact.withValues(alpha: AppOpacity.x50),
              strokeWidth: 2,
              dashArray: const [5, 5],
              label: VerticalLineLabel(
                show: true,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: AppColors.metricContact,
                  fontWeight: FontWeight.w700,
                ),
                labelResolver: (line) => '200ms',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context, String label, String value, String subtitle) {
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
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.metricContact.withValues(alpha: AppOpacity.x80),
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.metricContact,
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                ),
          ),
        ],
      ),
    );
  }
}
