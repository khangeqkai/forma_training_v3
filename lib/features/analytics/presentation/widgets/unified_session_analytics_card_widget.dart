import 'dart:math' as math;

import '../analytics_strings.dart';
import '../services/session_display_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/services/rep_hand_resolver.dart';

/// Unified Session Analytics Card
/// Combines session completion and target performance metrics
class UnifiedSessionAnalyticsCardWidget extends ConsumerWidget {
  static const double _barWidth = 24;
  static const double _chartHeight = 168;

  /// Each bar's share of the width at least: the bar and a gap.
  static const double _slotWidth = 32;

  /// Room for the "100%" axis label.
  static const double _axisLabelWidth = 40;

  static const double _maxPercent = 150;
  static const double _percentStep = 50;

  final TrainingSessionAnalyticsEntity session;
  final List<TrainingBreakdownAnalyticsEntity> breakdownRecords;

  const UnifiedSessionAnalyticsCardWidget({
    super.key,
    required this.session,
    required this.breakdownRecords,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return GlassCard(
borderRadius: AppBorderRadius.lg,
padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header - Title only
              Text(
                AnalyticsStrings.sessionSummary,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),

              // Rating and Duration on same row (below title)
              Row(
                children: [
                  // Session Rating
                  Icon(
                    Icons.star,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                    size: AppIconSizes.sm,
                  ),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                  Text(
                    SessionDisplayService()
                        .getSessionRatingDisplayName(session.sessionRating),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                  // Duration
                  Icon(
                    Icons.access_time,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                    size: AppIconSizes.sm,
                  ),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                  Text(
                    session.formattedDuration,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Hold time against plan, one bar per work rep
              _buildCompletionBarChart(context, breakdownRecords),
            ],
          ),
);
  }

  /// Get target duration for a specific rep from profile snapshot
  double? _getTargetDuration(TrainingBreakdownAnalyticsEntity rep) {
    final profile = session.trainingProfileSnapshot;

    // Convert 1-based indices to 0-based
    final setIdx = rep.setIndex - 1;
    final repIdx = rep.repIndex - 1;

    if (setIdx < 0 || setIdx >= profile.sets.length) return null;

    final set = profile.sets[setIdx];
    if (repIdx < 0 || repIdx >= set.repetitions.length) return null;

    final repSnapshot = set.repetitions[repIdx];
    return repSnapshot.durationSeconds.toDouble();
  }

  /// Hold time against the planned hold, in percent (0 for a skipped rep).
  double _completion(TrainingBreakdownAnalyticsEntity rep) {
    if (rep.isSkipped) return 0;
    final target = _getTargetDuration(rep);
    if (target == null || target <= 0) return rep.isSuccess ? 100 : 0;
    return (rep.actualDurationSeconds / target * 100).clamp(0.0, _maxPercent);
  }

  /// One bar per work rep, numbered within its set, with each set named once
  /// under its reps. Rests stay in the rep list: their bar would only say
  /// whether a rest was cut short.
  Widget _buildCompletionBarChart(
    BuildContext context,
    List<TrainingBreakdownAnalyticsEntity> allReps,
  ) {
    // Bars and labels read the same list, in playing order
    final reps = allReps.where((r) => !r.isRestRep).toList()
      ..sort((a, b) => a.setIndex != b.setIndex
          ? a.setIndex.compareTo(b.setIndex)
          : a.repIndex.compareTo(b.repIndex));
    if (reps.isEmpty) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;
    final primary = Theme.of(context).colorScheme.primary;
    final axisStyle = textTheme.labelMedium
        ?.copyWith(color: primary.withValues(alpha: AppOpacity.x60));

    // Each set with its number of reps, in order
    final setRuns = <(int, int)>[];
    for (final rep in reps) {
      if (setRuns.isNotEmpty && setRuns.last.$1 == rep.setIndex) {
        setRuns.last = (rep.setIndex, setRuns.last.$2 + 1);
      } else {
        setRuns.add((rep.setIndex, 1));
      }
    }

    final barGroups = [
      for (var i = 0; i < reps.length; i++)
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: _completion(reps[i]),
              // A failed rep is an outline, as on "Where it got hard"
              color: _isFailed(reps[i])
                  ? Colors.transparent
                  : _outcomeColor(context, reps[i]),
              borderSide: _isFailed(reps[i])
                  ? const BorderSide(color: AppColors.danger)
                  : null,
              width: _barWidth,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppBorderRadius.xs),
                topRight: Radius.circular(AppBorderRadius.xs),
              ),
            ),
          ],
        ),
    ];

    final chart = BarChartData(
      // Equal slots: bar i is centred in slot i, so the set row lines up
      alignment: BarChartAlignment.spaceAround,
      maxY: _maxPercent,
      minY: 0,
      barGroups: barGroups,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: _percentStep,
        getDrawingHorizontalLine: (value) => FlLine(
          color: primary.withValues(alpha: AppOpacity.x10),
          strokeWidth: AppBorderWidth.hairline,
        ),
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _axisLabelWidth,
            interval: _percentStep,
            getTitlesWidget: (value, meta) {
              // The top line has no label: it would be cut off at the edge
              if (value >= _maxPercent) return const SizedBox.shrink();
              return Text(
                AnalyticsStrings.percentLabel(value.toInt()),
                style: axisStyle,
                maxLines: 1,
              );
            },
          ),
        ),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: AppSpacing.lg,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= reps.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  '${session.workRepNumber(reps[index])}',
                  style: axisStyle,
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      barTouchData: BarTouchData(enabled: false),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            // Bars keep at least one slot each; a long workout scrolls
            final plotWidth = math.max(
              constraints.maxWidth - _axisLabelWidth,
              reps.length * _slotWidth,
            );
            final slot = plotWidth / reps.length;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: plotWidth + _axisLabelWidth,
                child: Column(
                  children: [
                    SizedBox(height: _chartHeight, child: BarChart(chart)),
                    Padding(
                      padding: const EdgeInsets.only(left: _axisLabelWidth),
                      child: Row(
                        children: [
                          for (final (setIndex, count) in setRuns)
                            SizedBox(
                              width: slot * count,
                              child: _SetSpan(
                                // A one-rep set has one slot: "Set 1"
                                // would not fit
                                label: count == 1
                                    ? AnalyticsStrings.setShort(setIndex)
                                    : AnalyticsStrings.setName(setIndex),
                                style: axisStyle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

        // Legend - centered with proper spacing
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            runSpacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            children: [
              _buildLegendItem(context, Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70), AnalyticsStrings.statusDone),
              _buildLegendItem(context, Colors.transparent, AnalyticsStrings.statusFailed,
                  outline: AppColors.danger),
              _buildLegendItem(context, Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x20), AnalyticsStrings.statusSkipped),
            ],
          ),
        ),
      ],
    );
  }

  bool _isFailed(TrainingBreakdownAnalyticsEntity rep) =>
      !rep.isRestRep && !rep.isSkipped && !rep.isSuccess;

  /// Done white, skipped faint; failed is drawn as a red outline by the
  /// caller.
  Color _outcomeColor(
      BuildContext context, TrainingBreakdownAnalyticsEntity rep) {
    final primary = Theme.of(context).colorScheme.primary;
    if (rep.isSkipped) return primary.withValues(alpha: AppOpacity.x20);
    return primary.withValues(alpha: AppOpacity.x70);
  }

  Widget _buildLegendItem(BuildContext context, Color color, String label,
      {Color? outline}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSpacing.sm,
          height: AppSpacing.sm,
          decoration: BoxDecoration(
            color: color,
            border: outline == null ? null : Border.all(color: outline),
            borderRadius: BorderRadius.circular(AppBorderRadius.xs),
          ),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
              ),
        ),
      ],
    );
  }
}

/// A set's name under its bars, with a hairline over the span.
class _SetSpan extends StatelessWidget {
  final String label;
  final TextStyle? style;

  const _SetSpan({required this.label, required this.style});

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context)
        .colorScheme
        .primary
        .withValues(alpha: AppOpacity.x20);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Container(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: line)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
