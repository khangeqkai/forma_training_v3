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
import '../states/max_pull_chart_state.dart';
import 'max_pull_chart_settings_dialog.dart';

class MaxPullChartWidget extends ConsumerWidget {
  const MaxPullChartWidget({super.key});

  String _getTitle(MaxPullChartState state) {
    if (state.selectedDeviceId == null || state.availableDevices.isEmpty) {
      return 'Max Pull Chart';
    }

    final selectedDevice = state.availableDevices.firstWhere(
      (device) => device.id == state.selectedDeviceId,
      orElse: () => state.availableDevices.first,
    );

    return 'Max ${selectedDevice.nickname}';
  }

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
                  Expanded(
                    child: Text(
                      _getTitle(state),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w700,
                            fontSize:
                                ResponsiveUtils.responsiveFontScale(context) * 16,
                          ),
                      overflow: TextOverflow.ellipsis,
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

              // Device dropdown
              if (state.availableDevices.isNotEmpty) ...[
                SizedBox(
                  height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: state.selectedDeviceId,
                      isExpanded: true,
                      isDense: true,
                      dropdownColor: Theme.of(context).colorScheme.surface,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: ResponsiveUtils.responsiveFontScale(context) * 12,
                          ),
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: Theme.of(context).colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, 20),
                      ),
                      items: state.availableDevices.map((device) {
                        return DropdownMenuItem<String>(
                          value: device.id,
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: device.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(
                                width: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.xs),
                              ),
                              Expanded(
                                child: Text(
                                  device.displayString,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newDeviceId) {
                        if (newDeviceId != null) {
                          ref
                              .read(maxPullChartControllerProvider.notifier)
                              .setSelectedDevice(newDeviceId);
                        }
                      },
                    ),
                  ),
                ),
                SizedBox(
                  height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                ),
              ],

              // Chart content
              Expanded(
                child: state.isLoading
                    ? _buildLoadingState(context)
                    : state.hasError
                        ? _buildErrorState(context, state.error!)
                        : !state.hasDeviceSelected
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

    // Find max value across all devices and both hands for y-axis scaling
    double maxValue = 0;
    for (final group in chartData.deviceGroups) {
      for (final point in group.points) {
        final displayLeftValue = isMetric
            ? point.maxPullLeft
            : UnitConversionService.kgToLbs(point.maxPullLeft);
        final displayRightValue = isMetric
            ? point.maxPullRight
            : UnitConversionService.kgToLbs(point.maxPullRight);
        if (displayLeftValue > maxValue) {
          maxValue = displayLeftValue;
        }
        if (displayRightValue > maxValue) {
          maxValue = displayRightValue;
        }
      }
    }

    // Add padding to max value
    final maxY = maxValue > 0
        ? (maxValue * 1.1).clamp(maxValue + 10, double.infinity)
        : 100.0;

    // Prepare line chart data for each device (left and right hands)
    final lineBarsData = <LineChartBarData>[];

    for (final deviceGroup in chartData.deviceGroups) {
      final leftSpots = <FlSpot>[];
      final rightSpots = <FlSpot>[];

      for (final point in deviceGroup.points) {
        // Calculate x position based on date
        final dayIndex =
            point.date.difference(startDate).inDays.toDouble();
        final displayLeftValue = isMetric
            ? point.maxPullLeft
            : UnitConversionService.kgToLbs(point.maxPullLeft);
        final displayRightValue = isMetric
            ? point.maxPullRight
            : UnitConversionService.kgToLbs(point.maxPullRight);

        leftSpots.add(FlSpot(dayIndex, displayLeftValue));
        rightSpots.add(FlSpot(dayIndex, displayRightValue));
      }

      // Add left hand line (solid)
      if (leftSpots.isNotEmpty) {
        lineBarsData.add(
          LineChartBarData(
            spots: leftSpots,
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

      // Add right hand line (dashed)
      if (rightSpots.isNotEmpty) {
        lineBarsData.add(
          LineChartBarData(
            spots: rightSpots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: deviceGroup.deviceColor.withValues(alpha: 0.7),
            barWidth: 2.5,
            dashArray: [5, 5], // Dashed line for right hand
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 3,
                  color: deviceGroup.deviceColor.withValues(alpha: 0.7),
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
        // Legend for devices and hands
        Container(
          padding: EdgeInsets.only(
            bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hand legend (Left = solid, Right = dashed)
              Wrap(
                spacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                runSpacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 20,
                        height: 2,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      SizedBox(
                        width: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.xs),
                      ),
                      Text(
                        'Left',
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
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Dashed line indicator
                      SizedBox(
                        width: 20,
                        child: CustomPaint(
                          painter: _DashedLinePainter(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.xs),
                      ),
                      Text(
                        'Right',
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
                  ),
                ],
              ),
              // Device legend (if multiple devices)
              if (chartData.deviceGroups.length > 1) ...[
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Wrap(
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
              ],
            ],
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
                    if (touchedSpots.isEmpty) return [];

                    // Group by date (x value) to show both hands together
                    final groupedByDate = <double, List<LineBarSpot>>{};
                    for (final spot in touchedSpots) {
                      if (!groupedByDate.containsKey(spot.x)) {
                        groupedByDate[spot.x] = [];
                      }
                      groupedByDate[spot.x]!.add(spot);
                    }

                    // Only show tooltip for the first spot, but include both hands
                    final firstSpot = touchedSpots.first;
                    final date = startDate.add(Duration(days: firstSpot.x.toInt()));
                    final unit = isMetric ? 'kg' : 'lbs';

                    // Find the device group index (accounting for left/right pairs)
                    final deviceGroupIndex = firstSpot.barIndex ~/ 2;
                    if (deviceGroupIndex >= chartData.deviceGroups.length) {
                      return [];
                    }

                    final deviceGroup = chartData.deviceGroups[deviceGroupIndex];
                    final pointIndex = deviceGroup.points.indexWhere(
                      (p) => p.date.difference(startDate).inDays == firstSpot.x.toInt()
                    );

                    if (pointIndex == -1) return [];

                    final point = deviceGroup.points[pointIndex];
                    final leftValue = isMetric
                        ? point.maxPullLeft
                        : UnitConversionService.kgToLbs(point.maxPullLeft);
                    final rightValue = isMetric
                        ? point.maxPullRight
                        : UnitConversionService.kgToLbs(point.maxPullRight);

                    return touchedSpots.map((spot) {
                      if (spot == firstSpot) {
                        return LineTooltipItem(
                          '${deviceGroup.deviceName}\n${DateFormat('MMM dd').format(date)}\nLeft: ${leftValue.toStringAsFixed(1)} $unit\nRight: ${rightValue.toStringAsFixed(1)} $unit',
                          Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface,
                                    fontSize: ResponsiveUtils.responsiveFontScale(context) * 11,
                                  ) ?? const TextStyle(),
                        );
                      } else {
                        // Return empty for other spots to avoid duplicate tooltips
                        return const LineTooltipItem('', TextStyle());
                      }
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

// Custom painter for dashed line in legend
class _DashedLinePainter extends CustomPainter {
  final Color color;

  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const dashWidth = 5.0;
    const dashSpace = 5.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset((startX + dashWidth).clamp(0, size.width), size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) => color != oldDelegate.color;
}