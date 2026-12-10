import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/pull_entity.dart';
import '../../domain/services/sustainable_force_calculator_service.dart';
import '../controllers/analysis_window_controller.dart';

/// Sustainable Force section showing best N-second average force
/// This is the ONLY section where Analysis Window matters
class SustainableForceSectionWidget extends ConsumerWidget {
  static const double _chartHeight = 200;

  final PullEntity pull;

  const SustainableForceSectionWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    final controller = ref.watch(analysisWindowControllerProvider.notifier);
    final selectedWindow = ref.watch(analysisWindowControllerProvider);
    final availableWindows = controller.availableWindows;

    // Calculate pull duration in milliseconds
    final pullDurationMs = pull.dataPoints.isNotEmpty
        ? pull.dataPoints.last.timestampMs - pull.dataPoints.first.timestampMs
        : 0.0;

    // Recalculate sustainable force with current window (only this widget rebuilds!)
    final sustainableResult = SustainableForceCalculatorService.calculate(
      dataPoints: pull.dataPoints,
      windowDurationMs: selectedWindow,
      peakForce: pull.maxForce,
    );

    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: AppColors.metricSustained.withValues(alpha: AppOpacity.x05),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        border: Border.all(
          color: AppColors.metricSustained.withValues(alpha: AppOpacity.x30),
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
                Icons.fitness_center,
                color: AppColors.metricSustained,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AnalyticsStrings.sustainableForce,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.metricSustained,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      AnalyticsStrings.bestAverageForceInSelectedTime,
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

          // Analysis Window Selector (ONLY in this section!)
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            decoration: BoxDecoration(
              color: AppColors.metricSustained.withValues(alpha: AppOpacity.x10),
              borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              border: Border.all(
                color: AppColors.metricSustained.withValues(alpha: AppOpacity.x30),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      AnalyticsStrings.analysisWindow,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.metricSustained.withValues(alpha: AppOpacity.x90),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface.withValues(alpha: AppOpacity.x20),
                          borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<double>(
                            value: selectedWindow,
                            isExpanded: true,
                            dropdownColor: Theme.of(context).colorScheme.surface,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.metricSustained,
                            ),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.metricSustained,
                                  fontWeight: FontWeight.w600,
                                ),
                            items: availableWindows.map((window) {
                              final label = _formatWindowLabel(window);
                              // Auto window is always valid, other windows must be <= pull duration
                              final isValid = window == AnalysisWindowController.autoWindow ||
                                              window <= pullDurationMs;

                              return DropdownMenuItem<double>(
                                value: window,
                                enabled: isValid,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      label,
                                      style: TextStyle(
                                        color: isValid
                                            ? AppColors.metricSustained
                                            : Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x30),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (!isValid)
                                      Icon(
                                        Icons.block,
                                        size: AppIconSizes.sm,
                                        color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x30),
                                      ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                // Only allow valid windows
                                final isValid = value == AnalysisWindowController.autoWindow ||
                                                value <= pullDurationMs;
                                if (isValid) {
                                  controller.setWindow(value);
                                }
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Text(
                  AnalyticsStrings.pullDurationNote((pullDurationMs / 1000).toStringAsFixed(1)),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                        fontStyle: FontStyle.italic,
                      ),
                ),
              ],
            ),
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          if (sustainableResult != null) ...[
            // Chart showing best sustainable window
            SizedBox(
              height: _chartHeight,
              child: _buildSustainableForceChart(context, force, sustainableResult),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

            // Metrics
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'Average Force',
                    force.withUnit(sustainableResult.averageForce),
                    'In ${(sustainableResult.windowDurationMs / 1000).toStringAsFixed(1)}s window',
                  ),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'Sustain Ratio',
                    '${(sustainableResult.sustainRatio * 100).toInt()}%',
                    'Of ${force.withUnit(pull.maxForce)} peak',
                  ),
                ),
              ],
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

            // Explanation
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              decoration: BoxDecoration(
                color: AppColors.metricSustained.withValues(alpha: AppOpacity.x05),
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              child: Text(
                AnalyticsStrings.showsTheHighestAverageForceYou,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                    ),
              ),
            ),
          ] else
            Center(
              child: Text(
                AnalyticsStrings.insufficientDataForSustainableForceAnalysis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x50),
                    ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatWindowLabel(double windowMs) {
    if (windowMs == AnalysisWindowController.autoWindow) {
      return 'Auto';
    }
    final seconds = windowMs / 1000.0;
    return '${seconds.toStringAsFixed(1)}s';
  }

  Widget _buildSustainableForceChart(
      BuildContext context, InsightForceFormat force, sustainableResult) {
    // Get all data points
    final allSpots = pull.dataPoints.map((p) {
      final relativeTime = p.timestampMs - pull.dataPoints.first.timestampMs;
      return FlSpot(relativeTime / 1000.0, p.force);
    }).toList();

    if (allSpots.isEmpty) {
      return const Center(child: Text(AnalyticsStrings.noDataAvailable));
    }

    // Get window region timestamps
    final windowStart = pull.dataPoints[sustainableResult.startIndex].timestampMs - pull.dataPoints.first.timestampMs;
    final windowEnd = pull.dataPoints[sustainableResult.endIndex].timestampMs - pull.dataPoints.first.timestampMs;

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
            color: AppColors.metricSustained,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.metricSustained.withValues(alpha: AppOpacity.x10),
            ),
          ),
        ],
        // Highlight the best sustainable window
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: windowStart / 1000.0,
              color: AppColors.metricSustained.withValues(alpha: AppOpacity.x60),
              strokeWidth: 2,
              dashArray: const [5, 5],
            ),
            VerticalLine(
              x: windowEnd / 1000.0,
              color: AppColors.metricSustained.withValues(alpha: AppOpacity.x60),
              strokeWidth: 2,
              dashArray: const [5, 5],
            ),
          ],
          horizontalLines: [
            HorizontalLine(
              y: sustainableResult.averageForce,
              color: AppColors.metricSustained.withValues(alpha: AppOpacity.x40),
              strokeWidth: 2,
              dashArray: const [5, 5],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: AppColors.metricSustained,
                  fontWeight: FontWeight.w700,
                ),
                labelResolver: (line) => 'Avg: ${force.withUnit(sustainableResult.averageForce, gap: '')}',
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
        color: AppColors.metricSustained.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.metricSustained.withValues(alpha: AppOpacity.x80),
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.metricSustained,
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
