import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../domain/entities/pull_entity.dart';
import '../../../../core/theme/typography.dart';

/// Contact Strength section showing early explosive force (0-200ms)
class ContactStrengthSectionWidget extends ConsumerWidget {
  final PullEntity pull;

  const ContactStrengthSectionWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactResult = pull.contactStrengthResult;

    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: Colors.purple.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.purple.withValues(alpha: 0.3),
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
                color: Colors.purple,
                size: ResponsiveUtils.responsiveIconSize(context, 24),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contact Strength',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.purple,
                            fontWeight: FontWeight.w700,
                            fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height16,
                          ),
                    ),
                    Text(
                      'Early explosive force generation (0-200ms)',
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

          if (contactResult != null) ...[
            // Chart showing 0-200ms region
            SizedBox(
              height: 150,
              child: _buildContactStrengthChart(context, contactResult),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

            // Metrics
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'RFD @ 100ms',
                    '${contactResult.rfdAt100ms.toStringAsFixed(0)} kg/s',
                    '${contactResult.forceAt100ms.toStringAsFixed(1)} kg reached',
                  ),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'RFD @ 200ms',
                    '${contactResult.rfdAt200ms.toStringAsFixed(0)} kg/s',
                    '${contactResult.forceAt200ms.toStringAsFixed(1)} kg reached',
                  ),
                ),
              ],
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

            // Explanation
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              decoration: BoxDecoration(
                color: Colors.purple.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Measures how quickly you generate force from initial contact. Higher RFD indicates more explosive power.',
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
                'Insufficient data for contact strength analysis',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                    ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContactStrengthChart(BuildContext context, contactResult) {
    // Get data points for the first 250ms for context
    final maxTimestamp = pull.dataPoints.isEmpty ? 0.0 : pull.dataPoints.first.timestampMs + 250;
    final relevantPoints = pull.dataPoints
        .where((p) => p.timestampMs <= maxTimestamp)
        .toList();

    if (relevantPoints.isEmpty) {
      return const Center(child: Text('No data available'));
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
                  '${value.toInt()}',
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
              interval: 50,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}ms',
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
            spots: spots,
            isCurved: true,
            color: Colors.purple,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.purple.withValues(alpha: 0.1),
            ),
          ),
        ],
        // Highlight 100ms and 200ms marks
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: 100,
              color: Colors.purple.withValues(alpha: 0.5),
              strokeWidth: 2,
              dashArray: const [5, 5],
              label: VerticalLineLabel(
                show: true,
                style: const TextStyle(
                  color: Colors.purple,
                  fontSize: GridTypography.size10,
                  height: GridTypography.height10,
                  fontWeight: FontWeight.bold,
                ),
                labelResolver: (line) => '100ms',
              ),
            ),
            VerticalLine(
              x: 200,
              color: Colors.purple.withValues(alpha: 0.5),
              strokeWidth: 2,
              dashArray: const [5, 5],
              label: VerticalLineLabel(
                show: true,
                style: const TextStyle(
                  color: Colors.purple,
                  fontSize: GridTypography.size10,
                  height: GridTypography.height10,
                  fontWeight: FontWeight.bold,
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
        color: Colors.purple.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.purple.withValues(alpha: 0.8),
                  fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height10,
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.purple,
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
