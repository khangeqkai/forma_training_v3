import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/pull_entity.dart';

/// Time Near Peak section showing sustained maximum force (>90% of peak)
class TimeNearPeakSectionWidget extends ConsumerWidget {
  static const double _chartHeight = 200;

  final PullEntity pull;

  const TimeNearPeakSectionWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    final sustainResult = pull.sustainDurationResult;

    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: AppColors.metricNearPeak.withValues(alpha: AppOpacity.x05),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        border: Border.all(
          color: AppColors.metricNearPeak.withValues(alpha: AppOpacity.x30),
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
                Icons.timer,
                color: AppColors.metricNearPeak,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AnalyticsStrings.timeNearPeak,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.metricNearPeak,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      AnalyticsStrings.durationAbove90OfPeakForce,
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

          if (sustainResult != null) ...[
            // Chart showing >90% region
            SizedBox(
              height: _chartHeight,
              child: _buildTimeNearPeakChart(context, force, sustainResult),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

            // Metrics
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'Sustain Duration',
                    '${sustainResult.durationSeconds.toStringAsFixed(2)}s',
                    'Time above threshold',
                  ),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Expanded(
                  child: _buildMetricCard(
                    context,
                    '90% Threshold',
                    force.withUnit(sustainResult.thresholdForce),
                    '${(sustainResult.thresholdPercent * 100).toInt()}% of ${force.withUnit(sustainResult.peakForce)}',
                  ),
                ),
              ],
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

            // Explanation
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              decoration: BoxDecoration(
                color: AppColors.metricNearPeak.withValues(alpha: AppOpacity.x05),
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              child: Text(
                AnalyticsStrings.measuresHowLongYouMaintainNear,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                    ),
              ),
            ),
          ] else
            Center(
              child: Text(
                AnalyticsStrings.insufficientDataForTimeNearPeak,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x50),
                    ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeNearPeakChart(
      BuildContext context, InsightForceFormat force, sustainResult) {
    // Get all data points
    final allSpots = pull.dataPoints.map((p) {
      final relativeTime = p.timestampMs - pull.dataPoints.first.timestampMs;
      return FlSpot(relativeTime / 1000.0, p.force);
    }).toList();

    if (allSpots.isEmpty) {
      return const Center(child: Text(AnalyticsStrings.noDataAvailable));
    }

    final threshold = sustainResult.thresholdForce;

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
            color: AppColors.metricNearPeak,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.metricNearPeak.withValues(alpha: AppOpacity.x10),
              cutOffY: threshold,
              applyCutOffY: true,
            ),
          ),
        ],
        // Highlight 90% threshold
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: threshold,
              color: AppColors.metricNearPeak.withValues(alpha: AppOpacity.x60),
              strokeWidth: 2,
              dashArray: const [5, 5],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: AppColors.metricNearPeak,
                  fontWeight: FontWeight.w700,
                ),
                labelResolver: (line) => '90% Threshold',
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
        color: AppColors.metricNearPeak.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.metricNearPeak.withValues(alpha: AppOpacity.x80),
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.metricNearPeak,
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
