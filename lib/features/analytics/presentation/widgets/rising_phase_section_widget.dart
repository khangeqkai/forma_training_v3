import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../domain/entities/pull_entity.dart';
import '../../../../core/theme/typography.dart';

/// Rising Phase section showing force development from 70-100% of peak
class RisingPhaseSectionWidget extends ConsumerWidget {
  final PullEntity pull;

  const RisingPhaseSectionWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rfdResult = pull.rfdResult;

    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.withValues(alpha: 0.3),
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
                color: Colors.orange,
                size: ResponsiveUtils.responsiveIconSize(context, 24),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rising Phase',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.orange,
                            fontWeight: FontWeight.w700,
                            fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height16,
                          ),
                    ),
                    Text(
                      'Force development from 70% to 100% of peak',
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

          if (rfdResult != null) ...[
            // Chart showing rising phase region
            SizedBox(
              height: 200,
              child: _buildRisingPhaseChart(context, rfdResult),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

            // Metrics
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'RFD Slope',
                    '${rfdResult.rfdSlope.toStringAsFixed(0)} kg/s',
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
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoItem(
                    context,
                    '70% Threshold',
                    '${(pull.maxForce * 0.7).toStringAsFixed(1)} kg',
                  ),
                  _buildInfoItem(
                    context,
                    'Peak Force (100%)',
                    '${rfdResult.peakForce.toStringAsFixed(1)} kg',
                  ),
                ],
              ),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

            // Explanation
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Measures how quickly you develop force in the final push to peak. Higher RFD indicates better explosive strength.',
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
                'Insufficient data for rising phase analysis',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                    ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRisingPhaseChart(BuildContext context, rfdResult) {
    // Get all data points
    final allSpots = pull.dataPoints.map((p) {
      final relativeTime = p.timestampMs - pull.dataPoints.first.timestampMs;
      return FlSpot(relativeTime / 1000.0, p.force);
    }).toList();

    if (allSpots.isEmpty) {
      return const Center(child: Text('No data available'));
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
            color: Colors.orange,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.orange.withValues(alpha: 0.1),
            ),
          ),
        ],
        // Highlight 70% threshold
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: threshold70,
              color: Colors.orange.withValues(alpha: 0.5),
              strokeWidth: 2,
              dashArray: const [5, 5],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                style: const TextStyle(
                  color: Colors.orange,
                  fontSize: GridTypography.size10,
                  height: GridTypography.height10,
                  fontWeight: FontWeight.bold,
                ),
                labelResolver: (line) => '70%',
              ),
            ),
            HorizontalLine(
              y: pull.maxForce,
              color: Colors.orange.withValues(alpha: 0.5),
              strokeWidth: 2,
              dashArray: const [5, 5],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                style: const TextStyle(
                  color: Colors.orange,
                  fontSize: GridTypography.size10,
                  height: GridTypography.height10,
                  fontWeight: FontWeight.bold,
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
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.orange.withValues(alpha: 0.8),
                  fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height10,
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.orange,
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

  Widget _buildInfoItem(BuildContext context, String label, String value) {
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
                color: Colors.orange,
                fontWeight: FontWeight.w600,
                fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height12,
              ),
        ),
      ],
    );
  }
}
