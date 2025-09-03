import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/enums/chart_time_interval.dart';
import '../providers/temporal_data_providers.dart';
import '../controllers/chart_time_interval_controller.dart';

/// Helper class to hold chart segment data with hand info
class _ChartSegment {
  final List<FlSpot> spots;
  final bool isLeft;

  _ChartSegment(this.spots, this.isLeft);
}

class TemporalChartWidget extends ConsumerWidget {
  final MaxPullSessionEntity session;

  const TemporalChartWidget({
    super.key,
    required this.session,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blobHash = session.temporalDataBlob!.hashCode.toString();
    final temporalDataAsync = ref.watch(temporalDataProvider(blobHash));
    final selectedInterval = ref.watch(chartTimeIntervalControllerProvider);

    return temporalDataAsync.when(
      data: (data) => _buildChart(context, data, selectedInterval),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: ResponsiveUtils.responsiveIconSize(context, 48),
              color: Theme.of(context).colorScheme.error,
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Text(
              'Failed to decode temporal data',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context, List<TemporalForceData> data, ChartTimeInterval selectedInterval) {
    if (data.isEmpty) {
      return const Center(child: Text('No data to display'));
    }

    // Use all data for segments (don't filter the actual data)
    final allSegments = _createGapAwareSegments(data);

    // Create line bar data for each segment
    final lineBarsData = <LineChartBarData>[];

    // Add all segments with appropriate colors
    for (final segment in allSegments) {
      if (segment.spots.isNotEmpty) {
        lineBarsData.add(LineChartBarData(
          spots: segment.spots,
          isCurved: false,
          color: segment.isLeft
              ? AppColors.chartLeftHand
              : AppColors.chartRightHand,
          barWidth: 2,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: segment.isLeft
                  ? [
                      AppColors.chartLeftHand.withValues(alpha: 0.3),
                      AppColors.chartLeftHand.withValues(alpha: 0.0)
                    ]
                  : [
                      AppColors.chartRightHand.withValues(alpha: 0.3),
                      AppColors.chartRightHand.withValues(alpha: 0.0)
                    ],
            ),
          ),
        ));
      }
    }

    // Calculate data bounds for scrollable implementation using all data
    final minTime = data.first.timestampMs;
    final maxTime = data.last.timestampMs;
    final totalDurationMs = maxTime - minTime;
    final viewportDurationMs = selectedInterval.milliseconds.toDouble();

    // Calculate chart dimensions - make it wide enough for smooth scrolling
    final screenWidth = MediaQuery.of(context).size.width;
    final chartPadding =
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) * 2;
    final availableWidth =
        screenWidth - chartPadding - 40; // 40 for Y-axis labels

    // Calculate total chart width based on viewport vs total duration
    // The chart should be wide enough so that the viewport shows the desired time range
    final chartWidth = totalDurationMs > viewportDurationMs
        ? (availableWidth * (totalDurationMs / viewportDurationMs))
            .clamp(availableWidth, double.infinity)
        : availableWidth;

    // Calculate safe area for bottom back button
    final isSmallScreen = screenWidth < 360;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final backButtonSpace =
        bottomPadding + 8.0 + (isSmallScreen ? 45.0 : 50.0) + 16.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) +
            backButtonSpace,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: chartWidth,
          child: LineChart(
            LineChartData(
              backgroundColor: Colors.transparent,
              gridData: const FlGridData(
                show: false,
              ),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: 10, // Show every 10kg
                    getTitlesWidget: (value, meta) => Text(
                      '${value.toInt()}kg',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: _calculateTimeInterval(selectedInterval),
                    getTitlesWidget: (value, meta) => Text(
                      _formatTimeLabel(value, selectedInterval),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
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
              lineBarsData: lineBarsData,
              minX: minTime,
              maxX: maxTime,
              minY: 0,
              maxY: _getMaxForceValue(data),
            ),
          ),
        ),
      ),
    );
  }

  /// Create gap-aware segments that break at zero values
  /// This creates visual gaps in the chart during rest periods
  List<_ChartSegment> _createGapAwareSegments(List<TemporalForceData> data) {
    final segments = <_ChartSegment>[];
    List<FlSpot> currentSegment = [];
    HandSelection? currentHand;

    for (final point in data) {
      if (point.force > 0) {
        // Check if we need to start a new segment (hand change)
        if (currentHand != null && currentHand != point.hand) {
          // Hand changed - finish current segment
          if (currentSegment.isNotEmpty) {
            segments.add(_ChartSegment(
                currentSegment, currentHand == HandSelection.left));
            currentSegment = [];
          }
        }

        // Set current hand and add point
        currentHand = point.hand;
        currentSegment.add(FlSpot(
          point.timestampMs,
          double.parse(point.force.toStringAsFixed(1)),
        ));
      } else {
        // Zero force - end current segment (creates gap)
        if (currentSegment.isNotEmpty && currentHand != null) {
          segments.add(
              _ChartSegment(currentSegment, currentHand == HandSelection.left));
          currentSegment = [];
        }
        // Note: We don't add zero points, which creates visual gaps
      }
    }

    // Add any remaining segment
    if (currentSegment.isNotEmpty && currentHand != null) {
      segments.add(
          _ChartSegment(currentSegment, currentHand == HandSelection.left));
    }

    return segments;
  }

  double _getMaxForceValue(List<TemporalForceData> data) {
    if (data.isEmpty) return 100.0;

    final maxForce = data.map((d) => d.force).reduce((a, b) => a > b ? a : b);
    // Add 10% padding above max value, minimum 10kg more
    return (maxForce * 1.1).clamp(maxForce + 10, double.infinity);
  }

  /// Calculate appropriate time interval for X-axis labels based on selected time range
  double _calculateTimeInterval(ChartTimeInterval selectedInterval) {
    switch (selectedInterval) {
      case ChartTimeInterval.oneSecond:
        return 200; // Every 0.2 seconds for 1s view
      case ChartTimeInterval.fiveSeconds:
        return 1000; // Every 1 second for 5s view
      case ChartTimeInterval.tenSeconds:
        return 2000; // Every 2 seconds for 10s view
      case ChartTimeInterval.thirtySeconds:
        return 5000; // Every 5 seconds for 30s view
      case ChartTimeInterval.oneMinute:
        return 10000; // Every 10 seconds for 1min view
      case ChartTimeInterval.fiveMinutes:
        return 30000; // Every 30 seconds for 5min view
    }
  }

  /// Format time label based on the selected interval for better readability
  String _formatTimeLabel(double value, ChartTimeInterval selectedInterval) {
    final seconds = value / 1000;
    
    switch (selectedInterval) {
      case ChartTimeInterval.oneSecond:
      case ChartTimeInterval.fiveSeconds:
      case ChartTimeInterval.tenSeconds:
        // Show decimal seconds for shorter intervals
        return '${seconds.toStringAsFixed(1)}s';
      case ChartTimeInterval.thirtySeconds:
        // Show whole seconds for 30s view
        return '${seconds.toInt()}s';
      case ChartTimeInterval.oneMinute:
      case ChartTimeInterval.fiveMinutes:
        // Show minutes and seconds for longer intervals
        final minutes = (seconds / 60).floor();
        final remainingSeconds = (seconds % 60).toInt();
        if (minutes > 0) {
          return remainingSeconds > 0 ? '${minutes}m${remainingSeconds}s' : '${minutes}m';
        } else {
          return '${remainingSeconds}s';
        }
    }
  }

}