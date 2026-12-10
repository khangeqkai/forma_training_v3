import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/pull_entity.dart';

/// Rising Phase section showing force development from 70-100% of peak
class RisingPhaseSectionWidget extends ConsumerWidget {
  static const double _chartHeight = 200;

  final PullEntity pull;

  const RisingPhaseSectionWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    final rfdResult = pull.rfdResult;

    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: AppColors.metricRising.withValues(alpha: AppOpacity.x05),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        border: Border.all(
          color: AppColors.metricRising.withValues(alpha: AppOpacity.x30),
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
                Icons.trending_up,
                color: AppColors.metricRising,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AnalyticsStrings.risingPhase,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.metricRising,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      AnalyticsStrings.forceDevelopmentFrom70To100,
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

          if (rfdResult != null) ...[
            // Chart showing rising phase region
            SizedBox(
              height: _chartHeight,
              child: _buildRisingPhaseChart(context, force, rfdResult),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

            // Metrics
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'RFD Slope',
                    force.rateWithUnit(rfdResult.rfdSlope),
                    'Rate of force development',
                  ),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'Window Duration',
                    '${rfdResult.windowDuration.toStringAsFixed(2)}s',
                    'Time from 70% to peak',
                  ),
                ),
              ],
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

            // Additional info
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              decoration: BoxDecoration(
                color: AppColors.metricRising.withValues(alpha: AppOpacity.x10),
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoItem(
                    context,
                    '70% Threshold',
                    force.withUnit(pull.maxForce * 0.7),
                  ),
                  _buildInfoItem(
                    context,
                    'Peak Force (100%)',
                    force.withUnit(rfdResult.peakForce),
                  ),
                ],
              ),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

            // Explanation
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              decoration: BoxDecoration(
                color: AppColors.metricRising.withValues(alpha: AppOpacity.x05),
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              child: Text(
                AnalyticsStrings.measuresHowQuicklyYouDevelopForce,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                    ),
              ),
            ),
          ] else
            Center(
              child: Text(
                AnalyticsStrings.insufficientDataForRisingPhaseAnalysis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x50),
                    ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRisingPhaseChart(
      BuildContext context, InsightForceFormat force, rfdResult) {
    // Get all data points
    final allSpots = pull.dataPoints.map((p) {
      final relativeTime = p.timestampMs - pull.dataPoints.first.timestampMs;
      return FlSpot(relativeTime / 1000.0, p.force);
    }).toList();

    if (allSpots.isEmpty) {
      return const Center(child: Text(AnalyticsStrings.noDataAvailable));
    }

    final threshold70 = pull.maxForce * 0.7;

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
                  force.axisLabel(value),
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
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toStringAsFixed(1)}s',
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
            spots: allSpots,
            isCurved: true,
            color: AppColors.metricRising,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.metricRising.withValues(alpha: AppOpacity.x10),
            ),
          ),
        ],
        // Highlight 70% threshold
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: threshold70,
              color: AppColors.metricRising.withValues(alpha: AppOpacity.x50),
              strokeWidth: 2,
              dashArray: const [5, 5],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: AppColors.metricRising,
                  fontWeight: FontWeight.w700,
                ),
                labelResolver: (line) => '70%',
              ),
            ),
            HorizontalLine(
              y: pull.maxForce,
              color: AppColors.metricRising.withValues(alpha: AppOpacity.x50),
              strokeWidth: 2,
              dashArray: const [5, 5],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: AppColors.metricRising,
                  fontWeight: FontWeight.w700,
                ),
                labelResolver: (line) => '100%',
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
        color: AppColors.metricRising.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.metricRising.withValues(alpha: AppOpacity.x80),
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.metricRising,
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

  Widget _buildInfoItem(BuildContext context, String label, String value) {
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
                color: AppColors.metricRising,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
