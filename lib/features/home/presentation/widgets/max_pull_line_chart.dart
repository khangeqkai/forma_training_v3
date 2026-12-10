import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/constants/training_strings.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import 'max_pull_notes_dialog.dart';
import '../../../../core/theme/app_theme.dart';
import '../home_strings.dart';

/// The Max Pull line chart: left hand solid, right hand dashed, one pair of
/// lines per device. Days with notes get a gold ring; tap one to read them.
class MaxPullLineChart extends StatelessWidget {
  static const double _notedDotRadius = 4;
  static const double _dotRadius = 2;
  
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

  TextStyle? _small(BuildContext context,
      {bool label = false, double alpha = AppOpacity.x80}) {
    final textTheme = Theme.of(context).textTheme;
    return (label ? textTheme.labelMedium : textTheme.bodySmall)?.copyWith(
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: alpha),
        );
  }

  /// Calendar days from [from] to [to]. Counted on UTC dates built from
  /// the local year/month/day: local times differ by 23 or 25 hours across a
  /// daylight saving change, which `inDays` would round down a day.
  static int _calendarDays(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day)
          .difference(DateTime.utc(from.year, from.month, from.day))
          .inDays;

  @override
  Widget build(BuildContext context) {
    final startDate = chartData.startDate;
    final daysDiff = _calendarDays(startDate, chartData.endDate) + 1;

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
          style: _small(context, alpha: AppOpacity.x70),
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
    // The points each bar draws, by bar index: a hand's line only has the
    // days that hand was tested (0 kg means "not tested"), so a bar's spot
    // index is an index into its own list, not into the group's points.
    final barPoints = <List<MaxPullChartPointEntity>>[];
    for (var g = 0; g < groups.length; g++) {
      final group = groups[g];
      final points = plotted[g];
      void addHand(double Function(MaxPullChartPointEntity) kg, Color color,
          {required bool dashed}) {
        final tested = [
          for (final point in points)
            if (kg(point) > 0) point,
        ];
        barPoints.add(tested);
        lineBarsData.add(_line(
            context,
            [
              for (final point in tested)
                FlSpot(_calendarDays(startDate, point.date).toDouble(),
                    _value(point, kg(point))),
            ],
            tested,
            color,
            dashed: dashed));
      }

      addHand((p) => p.maxPullLeft, group.deviceColor, dashed: false);
      addHand((p) => p.maxPullRight,
          group.deviceColor.withValues(alpha: AppOpacity.x70),
          dashed: true);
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
                      .withValues(alpha: AppOpacity.x20),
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
                          style: _small(context, label: true, alpha: AppOpacity.x60));
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: daysDiff > 30 ? 7 : (daysDiff > 14 ? 3 : 1),
                    getTitlesWidget: (value, meta) {
                      final date = DateTime(startDate.year, startDate.month,
                          startDate.day + value.toInt());
                      final format = daysDiff > 30 ? 'MM/dd' : 'dd';
                      return Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Text(DateFormat(format).format(date),
                            style: _small(context, label: true, alpha: AppOpacity.x70)),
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
                        .withValues(alpha: AppOpacity.x30),
                    width: 1,
                  ),
                  bottom: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: AppOpacity.x30),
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
                  final points = barPoints[spot.barIndex];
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
                      _tooltip(context, touchedSpots, groups, barPoints),
                  getTooltipColor: (group) => Theme.of(context)
                      .colorScheme
                      .surface
                      .withValues(alpha: AppOpacity.x90),
                  tooltipBorder: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: AppOpacity.x30),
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
            radius: noted ? _notedDotRadius : _dotRadius,
            color: color,
            strokeWidth: noted ? 2 : 1.5,
            strokeColor: noted
                ? AppColors.gold300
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
    List<List<MaxPullChartPointEntity>> barPoints,
  ) {
    if (touchedSpots.isEmpty) return [];
    final firstSpot = touchedSpots.first;
    final groupIndex = firstSpot.barIndex ~/ 2;
    if (groupIndex >= groups.length) return [];
    final points = barPoints[firstSpot.barIndex];
    if (firstSpot.spotIndex >= points.length) return [];
    final point = points[firstSpot.spotIndex];
    final unit = _bodyWeight ? '%' : ' $_unit';
    String hand(double kg) => kg > 0
        ? '${_value(point, kg).toStringAsFixed(1)}$unit'
        : HomeStrings.handNotTested;
    final noteLine = point.notes.isEmpty ? '' : '\n${point.notes.first.text}';

    return touchedSpots.map((spot) {
      if (spot != firstSpot) return const LineTooltipItem('', TextStyle());
      return LineTooltipItem(
        '${groups[groupIndex].deviceName}\n'
        '${DateFormat('MMM dd').format(point.date)}\n'
        'Left: ${hand(point.maxPullLeft)}\n'
        'Right: ${hand(point.maxPullRight)}$noteLine',
        Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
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
              Container(width: AppSpacing.md, height: 2, color: primary),
              xs,
              Text(HomeStrings.left, style: _small(context, label: true)),
            ]),
            Row(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                width: AppSpacing.md,
                child: CustomPaint(
                  painter:
                      _DashedLinePainter(color: primary.withValues(alpha: AppOpacity.x70)),
                ),
              ),
              xs,
              Text(HomeStrings.right, style: _small(context, label: true)),
            ]),
            if (hasNotes)
              Text(MaxPullInsightStrings.noteMarkerHint,
                  style: _small(context, label: true)
                      ?.copyWith(color: AppColors.gold300)),
            if (hidden > 0)
              Text(MaxPullInsightStrings.daysWithoutBodyWeight(hidden),
                  style: _small(context, label: true, alpha: AppOpacity.x70)),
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
                    width: AppSpacing.sm,
                    height: AppSpacing.sm,
                    decoration: BoxDecoration(
                      color: group.deviceColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  xs,
                  Text(group.deviceName, style: _small(context, label: true)),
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
