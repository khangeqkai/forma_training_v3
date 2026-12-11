import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../domain/entities/expected_strength_result_entity.dart';
import '../providers/temporal_data_providers.dart';
import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../domain/entities/climbing_grades.dart';

/// The max pull of each hand as bars, with the hand values above them and,
/// when the session has a grade snapshot, how each hand compares with the
/// strength expected for that grade (the dashed line).
class ExpectedStrengthChartCard extends ConsumerWidget {
  const ExpectedStrengthChartCard({
    super.key,
    required this.session,
    required this.maxLeft,
    required this.maxRight,
  });

  final MaxPullSessionEntity session;
  final double maxLeft;
  final double maxRight;

  static const double _chartHeight = 240;
  static const double _barWidth = 48;
  static const double _titleReserve = 32;
  static const double _groupsSpace = 96;
  static const double _lineWidth = 2;
  static const double _dash = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    return FutureBuilder<ExpectedStrengthResultEntity?>(
      future: _calculateExpectedStrength(ref),
      builder: (context, snapshot) {
        final expected = snapshot.data;
        final maxY = _calculateMaxY(maxLeft, maxRight, expected);
        return InsightCard(
          title: expected == null
              ? AnalyticsStrings.bestMetrics
              : AnalyticsStrings.againstGrade(_titleGrade(expected)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InsightHandBoxes(
                left: _handBox(context, force, maxLeft, expected),
                right: _handBox(context, force, maxRight, expected),
              ),
              SizedBox(
                  height: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.md)),
              SizedBox(
                height: ResponsiveUtils.responsiveSpacing(
                    context, _chartHeight),
                child: _buildChart(context, force, maxY, expected),
              ),
              if (snapshot.hasError)
                Padding(
                  padding: EdgeInsets.only(
                    top: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.sm),
                  ),
                  child: Text(
                    AnalyticsStrings.expectedStrengthFailed(snapshot.error),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// The grade the percentages are against: the higher line.
  String _titleGrade(ExpectedStrengthResultEntity result) =>
      result.shouldDisplayAsSingleLine
          ? result.combinedGradeDisplay
          : result.grade;

  List<Widget> _handBox(BuildContext context, InsightForceFormat force,
      double kg, ExpectedStrengthResultEntity? expected) {
    if (kg <= 0) {
      return [Text(AnalyticsStrings.notTested, style: InsightText.label(context))];
    }
    return [
      InsightValue(value: force.value(kg), unit: force.unit),
      if (expected != null) ...[
        AppSizedBox.heightXs,
        Text(
          _versusText(kg, expected),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: InsightText.quietNumber(context).copyWith(
            fontWeight: FontWeight.w600,
            color: kg > expected.strengthKg
                ? AppColors.metricSustained
                : Theme.of(context).colorScheme.error,
          ),
        ),
      ],
    ];
  }

  String _versusText(double kg, ExpectedStrengthResultEntity expected) {
    final percent = ((kg - expected.strengthKg) / expected.strengthKg * 100)
        .round();
    return AnalyticsStrings.versusGrade(percent, _titleGrade(expected));
  }

  Widget _buildChart(BuildContext context, InsightForceFormat force,
      double maxY, ExpectedStrengthResultEntity? expected) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceEvenly,
        maxY: maxY,
        groupsSpace: _groupsSpace,
        backgroundColor: Colors.transparent,
        gridData: const FlGridData(show: false),
        extraLinesData: expected == null
            ? null
            : ExtraLinesData(
                horizontalLines:
                    _buildExpectedStrengthLines(context, force, expected)),
        borderData: FlBorderData(
          show: true,
          border: Border(
            bottom: BorderSide(color: onSurface, width: AppBorderWidth.hairline),
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: _titleReserve,
              getTitlesWidget: (value, meta) {
                String text = '';
                if (value == 0 && maxLeft > 0) text = AnalyticsStrings.leftHand;
                if (value == 1 && maxRight > 0) {
                  text = AnalyticsStrings.rightHand;
                }
                return Text(
                  text,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: onSurface),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        barGroups: _createBarGroups(maxLeft, maxRight),
        barTouchData: BarTouchData(enabled: false),
      ),
    );
  }

  /// From the grades and body weight recorded with the session.
  Future<ExpectedStrengthResultEntity?> _calculateExpectedStrength(
      WidgetRef ref) async {
    if (!session.hasClimbingGradeData) return null;
    final bodyWeightKg = session.currentWeight;
    if (bodyWeightKg == null) return null;

    // A failure reaches the FutureBuilder, which says so under the chart
    return ref
        .read(climbingGradeStrengthCalculatorServiceProvider)
        .calculateExpectedStrengthWithGrade(
          grades: ClimbingGrades(
            boulderingScale: session.boulderingScale,
            boulderingGrade: session.boulderingGrade,
            sportScale: session.sportClimbingScale,
            sportGrade: session.sportClimbingGrade,
          ),
          bodyWeightKg: bodyWeightKg,
        );
  }

  List<BarChartGroupData> _createBarGroups(double maxLeft, double maxRight) {
    BarChartGroupData group(int x, double kg, Color color) => BarChartGroupData(
          x: x,
          barRods: [
            BarChartRodData(
              toY: kg,
              color: color,
              width: _barWidth,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppBorderRadius.sm),
                topRight: Radius.circular(AppBorderRadius.sm),
              ),
            ),
          ],
        );
    return [
      if (maxLeft > 0) group(0, maxLeft, AppColors.chartLeftHand),
      if (maxRight > 0) group(1, maxRight, AppColors.chartRightHand),
    ];
  }

  /// The dashed line of the expected strength, named once where it is:
  /// "7a · 40.0 kg". Two grades more than 5 kg apart get a line each.
  List<HorizontalLine> _buildExpectedStrengthLines(BuildContext context,
      InsightForceFormat force, ExpectedStrengthResultEntity result) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    HorizontalLine line(double kg, String grade, double alpha) => HorizontalLine(
          y: kg,
          color: onSurface.withValues(alpha: alpha),
          strokeWidth: _lineWidth,
          dashArray: [_dash.round(), _dash.round()],
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topRight,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: onSurface,
                  fontWeight: FontWeight.w600,
                ),
            labelResolver: (_) =>
                AnalyticsStrings.referenceLine(grade, force.withUnit(kg)),
          ),
        );

    if (result.shouldDisplayAsSingleLine) {
      return [line(result.strengthKg, result.combinedGradeDisplay, AppOpacity.x80)];
    }
    return [
      line(result.strengthKg, result.grade, AppOpacity.x80),
      line(result.secondaryStrengthKg!, result.secondaryGrade!, AppOpacity.x60),
    ];
  }

  double _calculateMaxY(
      double maxLeft, double maxRight, ExpectedStrengthResultEntity? result) {
    final values = [maxLeft, maxRight];

    // Include both expected strength values if available
    if (result != null) {
      values.add(result.strengthKg);
      if (result.secondaryStrengthKg != null) {
        values.add(result.secondaryStrengthKg!);
      }
    }

    final actualMax = values.reduce((a, b) => a > b ? a : b);

    if (actualMax == 0) return 100.0;

    // Add 20% padding above the max value, minimum 10kg more
    return (actualMax * 1.2).clamp(actualMax + 10, double.infinity);
  }
}
