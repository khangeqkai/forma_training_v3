import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../domain/entities/expected_strength_result_entity.dart';
import '../providers/temporal_data_providers.dart';
import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../domain/entities/climbing_grades.dart';

/// Frosted card with the left/right max pull bars and, when the session has
/// a grade snapshot, the expected strength reference lines.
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

  // Card height with room for the legend row under the chart.
  static const double _chartHeight = 344;
  static const double _legendSwatchWidth = 24;
  static const double _barWidth = 48;
  static const double _titleReserve = 32;
  static const double _groupsSpace = 96;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _buildBarChartWithData(context, ref);
  }

  Widget _buildBarChartWithData(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    return SizedBox(
      height: _chartHeight,
      child: GlassCard(
        borderRadius: AppBorderRadius.lg,
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        child: FutureBuilder<ExpectedStrengthResultEntity?>(
          future: _calculateExpectedStrength(ref),
          builder: (context, expectedStrengthSnapshot) {
            final expectedStrengthResult = expectedStrengthSnapshot.data;
            final maxY = _calculateMaxYWithDualGrades(
                maxLeft, maxRight, expectedStrengthResult);

            return Column(
              children: [
                // Bar Chart
                Expanded(
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceEvenly,
                      maxY: maxY,
                      groupsSpace: _groupsSpace,
                      backgroundColor: Colors.transparent,
                      gridData: const FlGridData(show: false),
                      // Add horizontal reference line(s) if expected strength available
                      extraLinesData: expectedStrengthResult != null
                          ? ExtraLinesData(
                              horizontalLines: _buildExpectedStrengthLines(
                                  context, force, expectedStrengthResult),
                            )
                          : null,
                      borderData: FlBorderData(
                        show: true,
                        border: Border(
                          left: BorderSide.none,
                          bottom: BorderSide(
                              color: Theme.of(context).colorScheme.onSurface,
                              width: 1),
                          top: BorderSide.none,
                          right: BorderSide.none,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: _titleReserve,
                            getTitlesWidget: (value, meta) {
                              String text = '';
                              if (value == 0 && maxLeft > 0) {
                                text = AnalyticsStrings.leftHand;
                              }
                              if (value == 1 && maxRight > 0) {
                                text = AnalyticsStrings.rightHand;
                              }
                              return Text(
                                text,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                              );
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      barGroups: _createBarGroups(maxLeft, maxRight),
                      barTouchData: BarTouchData(
                        enabled: false,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (group) => Colors.transparent,
                          tooltipBorder: BorderSide.none,
                          tooltipRoundedRadius: 0,
                          tooltipPadding: EdgeInsets.zero,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return _buildTooltipWithComparison(context, force,
                                rod.toY, expectedStrengthResult?.strengthKg);
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                if (expectedStrengthSnapshot.hasError)
                  Padding(
                    padding: EdgeInsets.only(
                      top: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.sm),
                    ),
                    child: Text(
                      AnalyticsStrings.expectedStrengthFailed(
                          expectedStrengthSnapshot.error),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                    ),
                  ),

                // Legend at bottom of container
                if (expectedStrengthResult != null)
                  Padding(
                    padding: EdgeInsets.only(
                      top: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.sm),
                    ),
                    child: Row(
                      children: [
                        // Dotted line indicator
                        SizedBox(
                          width: _legendSwatchWidth,
                          height: 2,
                          child: CustomPaint(
                            painter: DottedLinePainter(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: AppOpacity.x70),
                            ),
                          ),
                        ),
                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.sm)),

                        // Legend text
                        Expanded(
                          child: Text(
                            AnalyticsStrings.expectedStrengthLegend,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: AppOpacity.x70),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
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
    final groups = <BarChartGroupData>[];

    // Use simple positions and let groupsSpace handle the spacing
    if (maxLeft > 0) {
      groups.add(
        BarChartGroupData(
          x: 0,
          barRods: [
            BarChartRodData(
              toY: maxLeft,
              color: AppColors.chartLeftHand,
              width: _barWidth,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppBorderRadius.sm),
                topRight: Radius.circular(AppBorderRadius.sm),
              ),
              rodStackItems: [],
              backDrawRodData: BackgroundBarChartRodData(show: false),
            ),
          ],
          showingTooltipIndicators: [0], // Always show tooltip for this bar
        ),
      );
    }

    if (maxRight > 0) {
      groups.add(
        BarChartGroupData(
          x: 1, // Simple sequential positioning
          barRods: [
            BarChartRodData(
              toY: maxRight,
              color: AppColors.chartRightHand,
              width: _barWidth,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppBorderRadius.sm),
                topRight: Radius.circular(AppBorderRadius.sm),
              ),
              rodStackItems: [],
              backDrawRodData: BackgroundBarChartRodData(show: false),
            ),
          ],
          showingTooltipIndicators: [0], // Always show tooltip for this bar
        ),
      );
    }

    return groups;
  }

  BarTooltipItem? _buildTooltipWithComparison(BuildContext context,
      InsightForceFormat force, double actualValue, double? expectedStrength) {
    // Hide values less than 5kg
    if (actualValue < 5.0) {
      return null;
    }

    // If no expected strength, show just the kg value
    if (expectedStrength == null) {
      return BarTooltipItem(
        force.withUnit(actualValue, gap: ''),
        Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
      );
    }

    // Calculate percentage over/under expected: ((actual - expected) / expected) * 100
    final percentageDifference =
        (((actualValue - expectedStrength) / expectedStrength) * 100).round();
    final isAboveExpected = actualValue > expectedStrength;

    // Choose icon text and color based on performance
    final iconText = isAboveExpected
        ? '↗'
        : '↘'; // Unicode arrows as simple trending indicators
    final color = isAboveExpected
        ? AppColors.metricSustained
        : Theme.of(context).colorScheme.error;

    return BarTooltipItem(
      '${force.value(actualValue)} ${percentageDifference.abs()}% $iconText',
      Theme.of(context).textTheme.bodyMedium!.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
    );
  }

  List<HorizontalLine> _buildExpectedStrengthLines(BuildContext context,
      InsightForceFormat force, ExpectedStrengthResultEntity result) {
    final lines = <HorizontalLine>[];

    if (result.shouldDisplayAsSingleLine) {
      // Single line with combined grade display
      lines.addAll([
        // Main dashed line
        HorizontalLine(
          y: result.strengthKg,
          color: Theme.of(context)
              .colorScheme
              .onSurface
              .withValues(alpha: AppOpacity.x80),
          strokeWidth: 2,
          dashArray: [5, 5],
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topRight,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
            labelResolver: (line) =>
                force.withUnit(result.strengthKg, gap: ''),
          ),
        ),
        // Grade label on left
        HorizontalLine(
          y: result.strengthKg,
          color: Colors.transparent,
          strokeWidth: 0,
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topLeft,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
            labelResolver: (line) => result.combinedGradeDisplay,
          ),
        ),
      ]);
    } else {
      // Two separate lines for dual grades (>5kg apart)
      lines.addAll([
        // Primary (higher) strength line
        HorizontalLine(
          y: result.strengthKg,
          color: Theme.of(context)
              .colorScheme
              .onSurface
              .withValues(alpha: AppOpacity.x80),
          strokeWidth: 2,
          dashArray: [5, 5],
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topRight,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
            labelResolver: (line) =>
                force.withUnit(result.strengthKg, gap: ''),
          ),
        ),
        // Primary grade label
        HorizontalLine(
          y: result.strengthKg,
          color: Colors.transparent,
          strokeWidth: 0,
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topLeft,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
            labelResolver: (line) => result.grade,
          ),
        ),
        // Secondary (lower) strength line
        HorizontalLine(
          y: result.secondaryStrengthKg!,
          color: Theme.of(context)
              .colorScheme
              .onSurface
              .withValues(alpha: AppOpacity.x60), // Slightly more transparent
          strokeWidth: 1.5,
          dashArray: [3, 3], // Shorter dashes
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topRight,
            style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: AppOpacity.x70),
                  fontWeight: FontWeight.w500,
                ),
            labelResolver: (line) =>
                force.withUnit(result.secondaryStrengthKg!, gap: ''),
          ),
        ),
        // Secondary grade label
        HorizontalLine(
          y: result.secondaryStrengthKg!,
          color: Colors.transparent,
          strokeWidth: 0,
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topLeft,
            style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: AppOpacity.x70),
                  fontWeight: FontWeight.w500,
                ),
            labelResolver: (line) => result.secondaryGrade!,
          ),
        ),
      ]);
    }

    return lines;
  }

  double _calculateMaxYWithDualGrades(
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

class DottedLinePainter extends CustomPainter {
  const DottedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;

    const dashWidth = 3.0;
    const dashSpace = 2.0;
    double startX = 0;

    while (startX < size.width) {
      final endX = (startX + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(endX, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(DottedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
