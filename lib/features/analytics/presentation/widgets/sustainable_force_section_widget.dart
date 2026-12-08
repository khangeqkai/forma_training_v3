import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../domain/entities/pull_entity.dart';
import '../../domain/services/sustainable_force_calculator_service.dart';
import '../controllers/analysis_window_controller.dart';
import '../../../../core/theme/typography.dart';

/// Sustainable Force section showing best N-second average force
/// This is the ONLY section where Analysis Window matters
class SustainableForceSectionWidget extends ConsumerWidget {
  final PullEntity pull;

  const SustainableForceSectionWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        color: Colors.green.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.green.withValues(alpha: 0.3),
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
                color: Colors.green,
                size: ResponsiveUtils.responsiveIconSize(context, 24),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sustainable Force',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.w700,
                            fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height16,
                          ),
                    ),
                    Text(
                      'Best average force in selected time window',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                            fontSize: GridTypography.size11 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height11,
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
              color: Colors.green.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.green.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Analysis Window',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.green.withValues(alpha: 0.9),
                            fontSize: GridTypography.size13 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height13,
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
                          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<double>(
                            value: selectedWindow,
                            isExpanded: true,
                            dropdownColor: Theme.of(context).colorScheme.surface,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: Colors.green,
                            ),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.green,
                                  fontSize: GridTypography.size13 * ResponsiveUtils.responsiveFontScale(context),
                                  height: GridTypography.height13,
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
                                            ? Colors.green
                                            : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (!isValid)
                                      Icon(
                                        Icons.block,
                                        size: 14,
                                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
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
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
                Text(
                  'Pull duration: ${(pullDurationMs / 1000).toStringAsFixed(1)}s • Longer windows measure endurance, shorter windows measure explosive sustainability',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                        fontSize: GridTypography.size9 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height9,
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
              height: 200,
              child: _buildSustainableForceChart(context, sustainableResult),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

            // Metrics
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'Average Force',
                    '${sustainableResult.averageForce.toStringAsFixed(1)} kg',
                    'In ${(sustainableResult.windowDurationMs / 1000).toStringAsFixed(1)}s window',
                  ),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'Sustain Ratio',
                    '${(sustainableResult.sustainRatio * 100).toInt()}%',
                    'Of ${pull.maxForce.toStringAsFixed(1)} kg peak',
                  ),
                ),
              ],
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

            // Explanation
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Shows the highest average force you maintained during the selected time window. Higher values indicate better strength endurance.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                      fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height10,
                    ),
              ),
            ),
          ] else
            Center(
              child: Text(
                'Insufficient data for sustainable force analysis',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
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

  Widget _buildSustainableForceChart(BuildContext context, sustainableResult) {
    // Get all data points
    final allSpots = pull.dataPoints.map((p) {
      final relativeTime = p.timestampMs - pull.dataPoints.first.timestampMs;
      return FlSpot(relativeTime / 1000.0, p.force);
    }).toList();

    if (allSpots.isEmpty) {
      return const Center(child: Text('No data available'));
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
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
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
                  '${value.toInt()}kg',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                    fontSize: GridTypography.size10,
                    height: GridTypography.height10,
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
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                    fontSize: GridTypography.size10,
                    height: GridTypography.height10,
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
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: allSpots,
            isCurved: true,
            color: Colors.green,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.green.withValues(alpha: 0.1),
            ),
          ),
        ],
        // Highlight the best sustainable window
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: windowStart / 1000.0,
              color: Colors.green.withValues(alpha: 0.6),
              strokeWidth: 2,
              dashArray: const [5, 5],
            ),
            VerticalLine(
              x: windowEnd / 1000.0,
              color: Colors.green.withValues(alpha: 0.6),
              strokeWidth: 2,
              dashArray: const [5, 5],
            ),
          ],
          horizontalLines: [
            HorizontalLine(
              y: sustainableResult.averageForce,
              color: Colors.green.withValues(alpha: 0.4),
              strokeWidth: 2,
              dashArray: const [5, 5],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: GridTypography.size10,
                  height: GridTypography.height10,
                  fontWeight: FontWeight.bold,
                ),
                labelResolver: (line) => 'Avg: ${sustainableResult.averageForce.toStringAsFixed(1)}kg',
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
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.green.withValues(alpha: 0.8),
                  fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height10,
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.green,
                  fontWeight: FontWeight.w700,
                  fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height18,
                ),
          ),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                  fontSize: GridTypography.size9 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height9,
                ),
          ),
        ],
      ),
    );
  }
}
