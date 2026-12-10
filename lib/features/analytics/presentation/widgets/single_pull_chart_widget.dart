import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/pull_entity.dart';
import '../../domain/models/temporal_force_data.dart';

/// Widget to display a single pull with detailed chart and metadata
class SinglePullChartWidget extends ConsumerWidget {
  final PullEntity pull;

  const SinglePullChartWidget({
    super.key,
    required this.pull,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Pull metadata header
        _buildPullMetadata(context, force),

        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

        // Chart legend
        _buildChartLegend(context),

        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

        // Chart
        Expanded(
          child: _buildChart(context, force),
        ),
      ],
    );
  }

  Widget _buildPullMetadata(BuildContext context, InsightForceFormat force) {
    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pull number and hand
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AnalyticsStrings.pullNumber(pull.pullNumber),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                ),
                decoration: BoxDecoration(
                  color: pull.hand == HandSelection.left
                      ? AppColors.chartLeftHand.withValues(alpha: AppOpacity.x20)
                      : AppColors.chartRightHand.withValues(alpha: AppOpacity.x20),
                  borderRadius: BorderRadius.circular(AppBorderRadius.xs),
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
                force.withUnit(pull.maxForce),
              ),
              _buildStatItem(
                context,
                'Avg',
                force.withUnit(pull.avgForce),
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
                color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
              ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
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
              _buildLegendItem(context, AppColors.metricContact, 'Contact (0-100ms)'),
              _buildLegendItem(context, AppColors.metricRising, 'Rising (70-100%)'),
              _buildLegendItem(context, AppColors.metricNearPeak, 'Hold (>90%)'),
            ],
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            AnalyticsStrings.noteOverlappingColorsShowSimultaneousPhases,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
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
          width: AppIconSizes.sm,
          height: AppIconSizes.sm,
          decoration: BoxDecoration(
            color: color.withValues(alpha: AppOpacity.x30),
            border: Border.all(color: color, width: 1),
            borderRadius: BorderRadius.circular(AppBorderRadius.xs),
          ),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x80),
              ),
        ),
      ],
    );
  }

  Widget _buildChart(BuildContext context, InsightForceFormat force) {
    if (pull.dataPoints.isEmpty) {
      return const Center(child: Text(AnalyticsStrings.noDataToDisplay));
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
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x10),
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
                  force.axisLabel(value),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
                      ),
                ),
              ),
            ),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border(
              left: BorderSide(color: Theme.of(context).colorScheme.onSurface, width: 1),
              bottom: BorderSide(color: Theme.of(context).colorScheme.onSurface, width: 1),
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
                    radius: AppSpacing.xs,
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
                    chartColor.withValues(alpha: AppOpacity.x30),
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
              getTooltipColor: (touchedSpot) => Theme.of(context).colorScheme.shadow.withValues(alpha: AppOpacity.x80),
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  return LineTooltipItem(
                    '${force.withUnit(spot.y)}\n${_formatTimeLabel(spot.x)}',
                    Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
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
          color: AppColors.metricContact.withValues(alpha: AppOpacity.x15),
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
          color: AppColors.metricRising.withValues(alpha: AppOpacity.x15),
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
          color: AppColors.metricNearPeak.withValues(alpha: AppOpacity.x15),
        ),
      );
    }

    return RangeAnnotations(
      verticalRangeAnnotations: verticalRanges,
      horizontalRangeAnnotations: horizontalRanges,
    );
  }
}
