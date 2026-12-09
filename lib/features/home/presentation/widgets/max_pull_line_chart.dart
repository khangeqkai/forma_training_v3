import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/strings.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import 'max_pull_notes_dialog.dart';

/// The Max Pull line chart: left hand solid, right hand dashed, one pair of
/// lines per device. Days with notes get a gold ring; tap one to read them.
class MaxPullLineChart extends StatelessWidget {
  const MaxPullLineChart({
    super.key,
    required this.chartData,
    required this.isMetric,
    required this.valueMode,
  });

  final MaxPullChartDataEntity chartData;
  final bool isMetric;
  final MaxPullChartValueMode valueMode;

  bool get _bodyWeight => valueMode == MaxPullChartValueMode.percentBodyWeight;

  String get _unit => _bodyWeight ? '%' : (isMetric ? 'kg' : 'lbs');

  /// Points that can be drawn in the current mode: in % of body weight, only
  /// days whose test saved a body weight.
  List<MaxPullChartPointEntity> _plottable(MaxPullDeviceGroupEntity group) {
    if (!_bodyWeight) return group.points;
    return group.points
        .where((p) => p.bodyWeightKg != null && p.bodyWeightKg! > 0)
        .toList();
  }

  double _value(MaxPullChartPointEntity point, double kg) {
    if (_bodyWeight) return kg / point.bodyWeightKg! * 100;
    return isMetric ? kg : UnitConversionService.kgToLbs(kg);
  }

  TextStyle? _small(BuildContext context, double scale, {double alpha = 0.8}) {
    return Theme.of(context).textTheme.bodySmall?.copyWith(
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: alpha),
          fontSize: ResponsiveUtils.responsiveFontScale(context) * scale,
        );
  }

  @override
  Widget build(BuildContext context) {
    final startDate = chartData.startDate;
    final daysDiff = chartData.endDate.difference(startDate).inDays + 1;

    // Groups with something to draw. The tooltip and tap handler map a bar
    // back to its group with barIndex ~/ 2, so every group here adds exactly
    // two bars (left, right).
    final groups = <MaxPullDeviceGroupEntity>[];
    final plotted = <List<MaxPullChartPointEntity>>[];
    var hidden = 0;
    for (final group in chartData.deviceGroups) {
      final points = _plottable(group);
      hidden += group.points.length - points.length;
      if (points.isEmpty) continue;
      groups.add(group);
      plotted.add(points);
    }

    if (groups.isEmpty) {
      return Center(
        child: Text(
          MaxPullInsightStrings.noBodyWeight,
          style: _small(context, 12, alpha: 0.7),
          textAlign: TextAlign.center,
        ),
      );
    }

    double maxValue = 0;
    for (var g = 0; g < groups.length; g++) {
      for (final point in plotted[g]) {
        for (final kg in [point.maxPullLeft, point.maxPullRight]) {
          final value = _value(point, kg);
          if (value > maxValue) maxValue = value;
        }
      }
    }
    final maxY = maxValue > 0
        ? (maxValue * 1.1).clamp(maxValue + 10, double.infinity)
        : 100.0;

    final hasNotes =
        plotted.any((points) => points.any((p) => p.notes.isNotEmpty));
    final lineBarsData = <LineChartBarData>[];
    for (var g = 0; g < groups.length; g++) {
      final group = groups[g];
      final points = plotted[g];
      List<FlSpot> spots(double Function(MaxPullChartPointEntity) kg) => [
            for (final point in points)
              FlSpot(point.date.difference(startDate).inDays.toDouble(),
                  _value(point, kg(point))),
          ];
      lineBarsData
        ..add(_line(
            context, spots((p) => p.maxPullLeft), points, group.deviceColor,
            dashed: false))
        ..add(_line(context, spots((p) => p.maxPullRight), points,
            group.deviceColor.withValues(alpha: 0.7),
            dashed: true));
    }

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(
            bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
          ),
          child: _legend(context, hidden, hasNotes),
        ),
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
                      return Text('${value.toInt()}$_unit',
                          style: _small(context, 9, alpha: 0.6));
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
                        child: Text(DateFormat(format).format(date),
                            style: _small(context, 9, alpha: 0.7)),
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
                touchCallback: (event, response) {
                  if (event is! FlTapUpEvent) return;
                  final spots = response?.lineBarSpots;
                  if (spots == null || spots.isEmpty) return;
                  final spot = spots.first;
                  final points = plotted[spot.barIndex ~/ 2];
                  if (spot.spotIndex >= points.length) return;
                  final notes = points[spot.spotIndex].notes;
                  if (notes.isEmpty) return;
                  showDialog(
                    context: context,
                    builder: (context) => MaxPullNotesDialog(notes: notes),
                  );
                },
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) =>
                      _tooltip(context, touchedSpots, groups, plotted),
                  getTooltipColor: (group) => Theme.of(context)
                      .colorScheme
                      .surface
                      .withValues(alpha: 0.9),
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

  LineChartBarData _line(
    BuildContext context,
    List<FlSpot> spots,
    List<MaxPullChartPointEntity> points,
    Color color, {
    required bool dashed,
  }) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      curveSmoothness: 0.3,
      color: color,
      barWidth: 2.5,
      dashArray: dashed ? [5, 5] : null,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          final noted = index < points.length && points[index].notes.isNotEmpty;
          return FlDotCirclePainter(
            radius: noted ? 5 : 3,
            color: color,
            strokeWidth: noted ? 2 : 1.5,
            strokeColor: noted
                ? AppColors.insightAccent
                : Theme.of(context).colorScheme.surface,
          );
        },
      ),
      belowBarData: BarAreaData(show: false),
    );
  }

  List<LineTooltipItem?> _tooltip(
    BuildContext context,
    List<LineBarSpot> touchedSpots,
    List<MaxPullDeviceGroupEntity> groups,
    List<List<MaxPullChartPointEntity>> plotted,
  ) {
    if (touchedSpots.isEmpty) return [];
    final firstSpot = touchedSpots.first;
    final groupIndex = firstSpot.barIndex ~/ 2;
    if (groupIndex >= groups.length) return [];
    final points = plotted[groupIndex];
    if (firstSpot.spotIndex >= points.length) return [];
    final point = points[firstSpot.spotIndex];
    final left = _value(point, point.maxPullLeft).toStringAsFixed(1);
    final right = _value(point, point.maxPullRight).toStringAsFixed(1);
    final unit = _bodyWeight ? '%' : ' $_unit';
    final noteLine = point.notes.isEmpty ? '' : '\n${point.notes.first.text}';

    return touchedSpots.map((spot) {
      if (spot != firstSpot) return const LineTooltipItem('', TextStyle());
      return LineTooltipItem(
        '${groups[groupIndex].deviceName}\n'
        '${DateFormat('MMM dd').format(point.date)}\n'
        'Left: $left$unit\nRight: $right$unit$noteLine',
        Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: ResponsiveUtils.responsiveFontScale(context) * 11,
                ) ??
            const TextStyle(),
      );
    }).toList();
  }

  Widget _legend(BuildContext context, int hidden, bool hasNotes) {
    final spacing = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);
    final runSpacing =
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs);
    final xs = SizedBox(
        width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs));
    final primary = Theme.of(context).colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 20, height: 2, color: primary),
              xs,
              Text('Left', style: _small(context, 10)),
            ]),
            Row(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                width: 20,
                child: CustomPaint(
                  painter:
                      _DashedLinePainter(color: primary.withValues(alpha: 0.7)),
                ),
              ),
              xs,
              Text('Right', style: _small(context, 10)),
            ]),
            if (hasNotes)
              Text(MaxPullInsightStrings.noteMarkerHint,
                  style: _small(context, 10)
                      ?.copyWith(color: AppColors.insightAccent)),
            if (hidden > 0)
              Text(MaxPullInsightStrings.daysWithoutBodyWeight(hidden),
                  style: _small(context, 10, alpha: 0.7)),
          ],
        ),
        if (chartData.deviceGroups.length > 1) ...[
          SizedBox(height: runSpacing),
          Wrap(
            spacing: spacing,
            runSpacing: runSpacing,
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
                  xs,
                  Text(group.deviceName, style: _small(context, 10)),
                ],
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

/// Dashed line in the legend.
class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color});

  final Color color;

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
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      color != oldDelegate.color;
}
