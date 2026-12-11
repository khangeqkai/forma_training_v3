import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/constants/training_strings.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import 'max_pull_notes_dialog.dart';
import '../../../../core/theme/app_theme.dart';
import '../home_strings.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

/// The Max Pull line chart: left hand solid, right hand dashed, one pair of
/// lines per device, each named at its last point ("L 45.2", "R 43.1") in
/// its own colour. Days with notes get a gold ring; tap one to read them.
class MaxPullLineChart extends StatelessWidget {
  static const double _notedDotRadius = 4;
  static const double _dotRadius = 2;

  /// Room reserved around the plot: value labels left, dates below, and the
  /// line-end labels at the right.
  static const double _leftReserved = 40;
  static const double _bottomReserved = 32;
  static const double _endLabelWidth = 56;
  static const double _endLabelHeight = AppSpacing.md;

  /// Dates along the bottom: about this many, so "3 Nov" never touches the next.
  static const int _dateLabelCount = 4;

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
    // Where each line ends: its value, label and colour.
    final ends = <_LineEnd>[];
    for (var g = 0; g < groups.length; g++) {
      final group = groups[g];
      final points = plotted[g];
      void addHand(double Function(MaxPullChartPointEntity) kg, Color color,
          {required bool dashed, required String hand}) {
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
        if (tested.isNotEmpty) {
          final last = tested.last;
          final value = _value(last, kg(last));
          ends.add(_LineEnd(
              value: value,
              text: HomeStrings.lineEnd(
                  hand, value.toStringAsFixed(1) + (_bodyWeight ? '%' : '')),
              color: color));
        }
      }

      addHand((p) => p.maxPullLeft, group.deviceColor,
          dashed: false, hand: HomeStrings.leftShort);
      addHand((p) => p.maxPullRight,
          group.deviceColor.withValues(alpha: AppOpacity.x70),
          dashed: true,
          hand: HomeStrings.rightShort);
    }

    final key = _key(context, hidden, hasNotes);
    final dateInterval =
        (daysDiff / _dateLabelCount).ceil().clamp(1, daysDiff).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (key != null)
          Padding(
            padding: EdgeInsets.only(
              bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            child: key,
          ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final plotHeight = constraints.maxHeight - _bottomReserved;
              final tops = _endLabelTops(
                  [for (final e in ends) e.value], maxY, plotHeight);
              return Stack(
                children: [
                  LineChart(_chartData(context,
                      lineBarsData: lineBarsData,
                      barPoints: barPoints,
                      groups: groups,
                      maxY: maxY,
                      daysDiff: daysDiff,
                      dateInterval: dateInterval)),
                  for (var i = 0; i < ends.length; i++)
                    Positioned(
                      right: 0,
                      top: tops[i],
                      width: _endLabelWidth - AppSpacing.xs,
                      height: _endLabelHeight,
                      child: Text(
                        ends[i].text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: ends[i].color,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  LineChartData _chartData(
    BuildContext context, {
    required List<LineChartBarData> lineBarsData,
    required List<List<MaxPullChartPointEntity>> barPoints,
    required List<MaxPullDeviceGroupEntity> groups,
    required double maxY,
    required int daysDiff,
    required double dateInterval,
  }) {
    final startDate = chartData.startDate;
    return LineChartData(
      backgroundColor: Colors.transparent,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: maxY / 2,
        checkToShowHorizontalLine: (value) => value != 0,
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
            reservedSize: _leftReserved,
            interval: maxY / 2,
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
            reservedSize: _bottomReserved,
            interval: dateInterval,
            getTitlesWidget: (value, meta) {
              final date = DateTime(startDate.year, startDate.month,
                  startDate.day + value.toInt());
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(DateFormat('d MMM').format(date),
                    style:
                        _small(context, label: true, alpha: AppOpacity.x70)),
              );
            },
          ),
        ),
        // Room for the line-end labels, which are drawn over this gutter
        rightTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _endLabelWidth,
            interval: maxY,
            getTitlesWidget: (value, meta) => const SizedBox.shrink(),
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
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
          showGlassDialog(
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
    );
  }

  /// Top edge of each line-end label: level with the line's last value, then
  /// pushed apart so two lines that end close together stay readable.
  static List<double> _endLabelTops(
      List<double> values, double maxY, double plotHeight) {
    final order = List<int>.generate(values.length, (i) => i)
      ..sort((a, b) => values[b].compareTo(values[a]));
    final tops = List<double>.filled(values.length, 0);
    var floor = 0.0;
    for (final i in order) {
      final centred = plotHeight * (1 - values[i] / maxY) - _endLabelHeight / 2;
      final top = centred < floor ? floor : centred;
      tops[i] = top;
      floor = top + _endLabelHeight;
    }
    // Pull a stack that ran past the bottom of the plot back up
    var ceiling = plotHeight;
    for (final i in order.reversed) {
      final limit = ceiling - _endLabelHeight;
      if (tops[i] > limit) tops[i] = limit;
      ceiling = tops[i];
    }
    return tops;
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
      isCurved: false,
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

  /// What the lines and rings mean, when there is something to explain: the
  /// device colours (several devices), the note ring, days left out. The hands
  /// are named on the lines themselves.
  Widget? _key(BuildContext context, int hidden, bool hasNotes) {
    final spacing = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);
    final runSpacing =
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs);
    final items = <Widget>[
      if (chartData.deviceGroups.length > 1)
        for (final group in chartData.deviceGroups)
          Row(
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
              AppSizedBox.widthXs,
              Text(group.deviceName, style: _small(context, label: true)),
            ],
          ),
      if (hasNotes)
        Text(MaxPullInsightStrings.noteMarkerHint,
            style: _small(context, label: true)
                ?.copyWith(color: AppColors.gold300)),
      if (hidden > 0)
        Text(MaxPullInsightStrings.daysWithoutBodyWeight(hidden),
            style: _small(context, label: true, alpha: AppOpacity.x70)),
    ];
    if (items.isEmpty) return null;
    return Wrap(spacing: spacing, runSpacing: runSpacing, children: items);
  }
}

/// Where a line ends: the value that sets the label's height, its text and
/// the line's colour.
class _LineEnd {
  const _LineEnd(
      {required this.value, required this.text, required this.color});

  final double value;
  final String text;
  final Color color;
}
