import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/pull_entity.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../../../core/theme/typography.dart';

/// Widget to display a single pull with detailed chart and metadata
class SinglePullChartWidget extends ConsumerWidget {
  final PullEntity pull;

  const SinglePullChartWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Pull metadata header
        _buildPullMetadata(context),

        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

        // Chart legend
        _buildChartLegend(context),

        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

        // Chart
        Expanded(
          child: _buildChart(context),
        ),
      ],
    );
  }

  Widget _buildPullMetadata(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pull number and hand
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pull #${pull.pullNumber}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height18,
                    ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                ),
                decoration: BoxDecoration(
                  color: pull.hand == HandSelection.left
                      ? AppColors.chartLeftHand.withValues(alpha: 0.2)
                      : AppColors.chartRightHand.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  pull.handLabel,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: pull.hand == HandSelection.left
                            ? AppColors.chartLeftHand
                            : AppColors.chartRightHand,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                context,
                'Max',
                '${pull.maxForce.toStringAsFixed(1)} kg',
              ),
              _buildStatItem(
                context,
                'Avg',
                '${pull.avgForce.toStringAsFixed(1)} kg',
              ),
              _buildStatItem(
                context,
                'Duration',
                pull.formattedDuration,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height12,
              ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height14,
              ),
        ),
      ],
    );
  }

  Widget _buildChartLegend(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            runSpacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
            children: [
              _buildLegendItem(context, Colors.purple, 'Contact (0-100ms)'),
              _buildLegendItem(context, Colors.orange, 'Rising (70-100%)'),
              _buildLegendItem(context, Colors.blue, 'Hold (>90%)'),
            ],
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            'Note: Overlapping colors show simultaneous phases (e.g., green = rising + holding)',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                  fontSize: GridTypography.size9 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height9,
                  fontStyle: FontStyle.italic,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.3),
            border: Border.all(color: color, width: 1),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height10,
              ),
        ),
      ],
    );
  }

  Widget _buildChart(BuildContext context) {
    if (pull.dataPoints.isEmpty) {
      return const Center(child: Text('No data to display'));
    }

    // Create spots from data points
    // Normalize timestamps to start from 0 for better chart display
    final minTimestamp = pull.dataPoints.first.timestampMs;
    final spots = pull.dataPoints.map((point) {
      return FlSpot(
        point.timestampMs - minTimestamp, // Normalize to start from 0
        double.parse(point.force.toStringAsFixed(1)),
      );
    }).toList();

    final maxForce = pull.maxForce;
    final chartColor = pull.hand == HandSelection.left
        ? AppColors.chartLeftHand
        : AppColors.chartRightHand;

    // Prepare visual indicators for RFD and sustain regions
    final rangeAnnotations = _buildVisualIndicators(context, minTimestamp);

    // Calculate safe area for bottom back button
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final backButtonSpace = bottomPadding + 8.0 + (isSmallScreen ? 45.0 : 50.0) + 16.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) + backButtonSpace,
      ),
      child: LineChart(
        LineChartData(
          backgroundColor: Colors.transparent,
          rangeAnnotations: rangeAnnotations,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxForce > 20 ? 10 : 5,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.white.withValues(alpha: 0.1),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: maxForce > 20 ? 10 : 5,
                getTitlesWidget: (value, meta) => Text(
                  '${value.toInt()}kg',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height12,
                      ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: _calculateTimeInterval(pull.durationMs),
                getTitlesWidget: (value, meta) => Text(
                  _formatTimeLabel(value),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height12,
                      ),
                ),
              ),
            ),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(
            show: true,
            border: const Border(
              left: BorderSide(color: Colors.white, width: 1),
              bottom: BorderSide(color: Colors.white, width: 1),
              top: BorderSide.none,
              right: BorderSide.none,
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.3,
              color: chartColor,
              barWidth: 3,
              dotData: FlDotData(
                show: spots.length <= 20, // Only show dots for short pulls
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 3,
                    color: chartColor,
                    strokeWidth: 0,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    chartColor.withValues(alpha: 0.3),
                    chartColor.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
          minX: 0,
          maxX: pull.durationMs,
          minY: 0,
          maxY: (maxForce * 1.1).clamp(maxForce + 5, double.infinity),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (touchedSpot) => Colors.black.withValues(alpha: 0.8),
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  return LineTooltipItem(
                    '${spot.y.toStringAsFixed(1)} kg\n${_formatTimeLabel(spot.x)}',
                    TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: GridTypography.size12 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height12,
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Calculate appropriate time interval for X-axis labels
  double _calculateTimeInterval(double durationMs) {
    if (durationMs < 1000) {
      return 200; // Every 0.2s for very short pulls
    } else if (durationMs < 5000) {
      return 500; // Every 0.5s
    } else if (durationMs < 10000) {
      return 1000; // Every 1s
    } else if (durationMs < 30000) {
      return 2000; // Every 2s
    } else {
      return 5000; // Every 5s
    }
  }

  /// Format time label for X-axis
  String _formatTimeLabel(double timestampMs) {
    final seconds = timestampMs / 1000;

    if (seconds < 1) {
      return '${(timestampMs).toInt()}ms';
    } else if (seconds < 60) {
      return '${seconds.toStringAsFixed(1)}s';
    } else {
      final minutes = (seconds / 60).floor();
      final remainingSeconds = (seconds % 60).toInt();
      return '${minutes}m${remainingSeconds}s';
    }
  }

  /// Build visual indicators for contact strength, RFD, and sustain regions
  /// Uses colored shaded areas matching the metric card colors:
  /// - Purple: Contact Strength (0-100ms)
  /// - Orange: Rising Phase (70%-100% of peak)
  /// - Blue: Hold Above 90%
  RangeAnnotations _buildVisualIndicators(BuildContext context, double minTimestamp) {
    final verticalRanges = <VerticalRangeAnnotation>[];
    final horizontalRanges = <HorizontalRangeAnnotation>[];

    // Add Contact Strength region (0-100ms) - PURPLE
    final contactResult = pull.contactStrengthResult;
    if (contactResult != null) {
      const contactStartTime = 0.0; // From onset (normalized to 0)
      final contact100msTime = pull.dataPoints[contactResult.index100ms].timestampMs - minTimestamp;

      verticalRanges.add(
        VerticalRangeAnnotation(
          x1: contactStartTime,
          x2: contact100msTime,
          color: Colors.purple.withValues(alpha: 0.15),
        ),
      );
    }

    // Add Rising Phase region (70%-100%) - ORANGE
    // Find where force first exceeds 70% of peak (rising phase start)
    final threshold70Percent = pull.maxForce * 0.7;
    int? risingPhaseStartIndex;

    // Find peak index
    int peakIndex = 0;
    for (int i = pull.dataPoints.length - 1; i >= 0; i--) {
      if (pull.dataPoints[i].force >= pull.maxForce * 0.999) {
        peakIndex = i;
        break;
      }
    }

    // Find where force first exceeds 70% threshold (going backwards from peak)
    for (int i = peakIndex; i >= 0; i--) {
      if (pull.dataPoints[i].force < threshold70Percent) {
        risingPhaseStartIndex = i;
        break;
      }
    }

    // If found, add the orange region from 70% to 100%
    if (risingPhaseStartIndex != null && peakIndex > risingPhaseStartIndex) {
      final risingStartTime = pull.dataPoints[risingPhaseStartIndex].timestampMs - minTimestamp;
      final risingPeakTime = pull.dataPoints[peakIndex].timestampMs - minTimestamp;

      verticalRanges.add(
        VerticalRangeAnnotation(
          x1: risingStartTime,
          x2: risingPeakTime,
          color: Colors.orange.withValues(alpha: 0.15),
        ),
      );
    }

    // Add Sustain Duration region (above 90%) - BLUE (vertical only)
    final sustainResult = pull.sustainDurationResult;
    if (sustainResult != null) {
      // Vertical range (sustain start to end)
      // Shows the time period when force was above 90% threshold
      final sustainStartTime = pull.dataPoints[sustainResult.startIndex].timestampMs - minTimestamp;
      final sustainEndTime = pull.dataPoints[sustainResult.endIndex].timestampMs - minTimestamp;

      verticalRanges.add(
        VerticalRangeAnnotation(
          x1: sustainStartTime,
          x2: sustainEndTime,
          color: Colors.blue.withValues(alpha: 0.15),
        ),
      );
    }

    return RangeAnnotations(
      verticalRangeAnnotations: verticalRanges,
      horizontalRangeAnnotations: horizontalRanges,
    );
  }
}
