import '../../../../core/widgets/motion/chart_reveal.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/training_strings.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../domain/entities/session_performance_entity.dart';

/// Average force of every work rep, one group of bars per set. Failed reps
/// are drawn as outlines only.
class RepForceBarsChart extends StatelessWidget {
  const RepForceBarsChart({super.key, required this.sets});

  final List<SetPerformance> sets;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final forces = sets
        .expand((set) => set.reps)
        .map((rep) => rep.avgForceKg)
        .whereType<double>();
    final maxY = forces.isEmpty ? 1.0 : forces.reduce((a, b) => a > b ? a : b);
    final repsInWidestSet = sets
        .map((set) => set.reps.length)
        .fold<int>(1, (a, b) => a > b ? a : b);
    // Narrower bars when there are many reps, so large sessions still fit.
    final rodWidth =
        repsInWidestSet * sets.length > 24 ? AppSpacing.xs : AppSpacing.sm;

    return Semantics(
      label: SessionInsightStrings.chartLabel,
      child: SizedBox(
        height: AppComponentSizes.chartCompact,
        child: ChartReveal(axis: Axis.vertical, child: BarChart(
          BarChartData(
            minY: 0,
            maxY: maxY,
            alignment: BarChartAlignment.spaceAround,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(
              show: true,
              border: Border(
                bottom: BorderSide(color: primary.withValues(alpha: AppOpacity.x30)),
              ),
            ),
            barTouchData: BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              topTitles: const AxisTitles(),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: AppSpacing.lg,
                  getTitlesWidget: (value, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(
                      SessionInsightStrings.setLabel(value.toInt()),
                      style: InsightText.label(context),
                    ),
                  ),
                ),
              ),
            ),
            barGroups: [
              for (final set in sets)
                BarChartGroupData(
                  x: set.setNumber,
                  barsSpace: AppSpacing.xs,
                  barRods: [
                    for (final rep in set.reps) _rod(rep, rodWidth, primary),
                  ],
                ),
            ],
          ),
        )),
      ),
    );
  }

  BarChartRodData _rod(RepPerformance rep, double width, Color primary) {
    final value = rep.avgForceKg ?? 0;
    if (rep.isFailed) {
      return BarChartRodData(
        toY: value,
        width: width,
        color: Colors.transparent,
        borderSide: const BorderSide(color: AppColors.danger),
        borderRadius: BorderRadius.circular(AppBorderRadius.xs),
      );
    }
    return BarChartRodData(
      toY: value,
      width: width,
      color: primary.withValues(alpha: rep.isSkipped ? 0.2 : 0.7),
      borderRadius: BorderRadius.circular(AppBorderRadius.xs),
    );
  }
}
