import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import '../controllers/max_pull_chart_controller.dart';
import 'max_pull_chart_settings_dialog.dart';

class MaxPullChartWidget extends ConsumerWidget {
  const MaxPullChartWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(maxPullChartControllerProvider);
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;

    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF3B3E46),
          borderRadius: BorderRadius.circular(AppBorderRadius.large),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Chart header with settings icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Max Pull Chart',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize:
                              ResponsiveUtils.responsiveFontScale(context) * 16,
                        ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.settings,
                      color: Theme.of(context).colorScheme.primary,
                      size: ResponsiveUtils.responsiveIconSize(context, 20),
                    ),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) =>
                            const MaxPullChartSettingsDialog(),
                      );
                    },
                  ),
                ],
              ),

              // Chart content
              Expanded(
                child: state.isLoading
                    ? _buildLoadingState(context)
                    : state.hasError
                        ? _buildErrorState(context, state.error!)
                        : state.selectedDeviceIds.isEmpty
                            ? _buildNoDeviceSelectedState(context)
                            : state.hasData
                                ? _buildChart(context, ref, state.chartData!,
                                    isMetric)
                                : _buildNoDataState(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: SizedBox(
        width: ResponsiveUtils.responsiveIconSize(context, 24),
        height: ResponsiveUtils.responsiveIconSize(context, 24),
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: ResponsiveUtils.responsiveIconSize(context, 32),
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            'Error loading chart',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                  fontSize:
                      ResponsiveUtils.responsiveFontScale(context) * 12,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoDeviceSelectedState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.devices_other,
            size: ResponsiveUtils.responsiveIconSize(context, 32),
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            'No devices selected',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                  fontSize:
                      ResponsiveUtils.responsiveFontScale(context) * 12,
                ),
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            'Tap settings to select devices',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                  fontSize:
                      ResponsiveUtils.responsiveFontScale(context) * 11,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: ResponsiveUtils.responsiveIconSize(context, 32),
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
          ),
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          Text(
            'No training data',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                  fontSize:
                      ResponsiveUtils.responsiveFontScale(context) * 12,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(BuildContext context, WidgetRef ref,
      MaxPullChartDataEntity chartData, bool isMetric) {
    if (chartData.deviceGroups.isEmpty) {
      return _buildNoDataState(context);
    }

    // Calculate date range for x-axis
    final startDate = chartData.startDate;
    final endDate = chartData.endDate;
    final daysDiff = endDate.difference(startDate).inDays + 1;

    // Find max value across all devices for y-axis scaling
    double maxValue = 0;
    for (final group in chartData.deviceGroups) {
      for (final point in group.points) {
        final displayValue = isMetric
            ? point.maxPullValue
            : UnitConversionService.kgToLbs(point.maxPullValue);
        if (displayValue > maxValue) {
          maxValue = displayValue;
        }
      }
    }

    // Add padding to max value
    final maxY = maxValue > 0
        ? (maxValue * 1.1).clamp(maxValue + 10, double.infinity)
        : 100.0;

    // Prepare line chart data for each device
    final lineBarsData = <LineChartBarData>[];

    for (final deviceGroup in chartData.deviceGroups) {
      final spots = <FlSpot>[];

      for (final point in deviceGroup.points) {
        // Calculate x position based on date
        final dayIndex =
            point.date.difference(startDate).inDays.toDouble();
        final displayValue = isMetric
            ? point.maxPullValue
            : UnitConversionService.kgToLbs(point.maxPullValue);

        spots.add(FlSpot(dayIndex, displayValue));
      }

      if (spots.isNotEmpty) {
        lineBarsData.add(
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: deviceGroup.deviceColor,
            barWidth: 2.5,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 3,
                  color: deviceGroup.deviceColor,
                  strokeWidth: 1.5,
                  strokeColor: Theme.of(context).colorScheme.surface,
                );
              },
            ),
            belowBarData: BarAreaData(show: false),
          ),
        );
      }
    }

    return Column(
      children: [
        // Legend for devices
        if (chartData.deviceGroups.length > 1)
          Container(
            padding: EdgeInsets.only(
              bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            child: Wrap(
              spacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              runSpacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
              children: chartData.deviceGroups.map((group) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: group.deviceColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(
                      width: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.xs),
                    ),
                    Text(
                      group.deviceName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.8),
                            fontSize: ResponsiveUtils.responsiveFontScale(
                                    context) *
                                10,
                          ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),

        // Chart
        Expanded(
          child: LineChart(
            LineChartData(
              backgroundColor: Colors.transparent,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY / 4,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: Theme.of(context)
                      .colorScheme
                      .outline
                      .withValues(alpha: 0.2),
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: maxY / 4,
                    getTitlesWidget: (value, meta) {
                      if (value == 0) return const SizedBox.shrink();
                      final unit = isMetric ? 'kg' : 'lbs';
                      return Text(
                        '${value.toInt()}$unit',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6),
                              fontSize: ResponsiveUtils.responsiveFontScale(
                                      context) *
                                  9,
                            ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: daysDiff > 30 ? 7 : (daysDiff > 14 ? 3 : 1),
                    getTitlesWidget: (value, meta) {
                      final date = startDate.add(Duration(days: value.toInt()));
                      final format = daysDiff > 30 ? 'MM/dd' : 'dd';
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          DateFormat(format).format(date),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.7),
                                    fontSize:
                                        ResponsiveUtils.responsiveFontScale(
                                                context) *
                                            9,
                                  ),
                        ),
                      );
                    },
                  ),
                ),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border(
                  left: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.3),
                    width: 1,
                  ),
                  bottom: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.3),
                    width: 1,
                  ),
                  top: BorderSide.none,
                  right: BorderSide.none,
                ),
              ),
              lineBarsData: lineBarsData,
              minX: 0,
              maxX: daysDiff.toDouble() - 1,
              minY: 0,
              maxY: maxY,
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final date =
                          startDate.add(Duration(days: spot.x.toInt()));
                      final deviceGroup = chartData.deviceGroups[spot.barIndex];
                      final unit = isMetric ? 'kg' : 'lbs';

                      return LineTooltipItem(
                        '${deviceGroup.deviceName}\n${DateFormat('MMM dd').format(date)}\n${spot.y.toStringAsFixed(1)} $unit',
                        Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                  fontSize:
                                      ResponsiveUtils.responsiveFontScale(
                                              context) *
                                          11,
                                ) ??
                            const TextStyle(),
                      );
                    }).toList();
                  },
                  getTooltipColor: (group) =>
                      Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
                  tooltipBorder: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.3),
                  ),
                  tooltipRoundedRadius: 8,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}