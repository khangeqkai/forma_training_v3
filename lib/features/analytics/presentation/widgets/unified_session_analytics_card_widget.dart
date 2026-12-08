import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../../../core/theme/typography.dart';

/// Unified Session Analytics Card
/// Combines session completion and target performance metrics
class UnifiedSessionAnalyticsCardWidget extends ConsumerWidget {
  final TrainingSessionAnalyticsEntity session;
  final List<TrainingBreakdownAnalyticsEntity> breakdownRecords;

  const UnifiedSessionAnalyticsCardWidget({
    super.key,
    required this.session,
    required this.breakdownRecords,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return ClipRRect(
      borderRadius: BorderRadius.circular(
        ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
            ),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header - Title only
              Text(
                'Session Summary',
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
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    size: 16,
                  ),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
                  Text(
                    session.sessionRating,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                  // Duration
                  Icon(
                    Icons.access_time,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    size: 16,
                  ),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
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

              // Visual completion bar chart (all reps including rest)
              _buildCompletionBarChart(context, breakdownRecords),
            ],
          ),
        ),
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

  Widget _buildCompletionBarChart(
    BuildContext context,
    List<TrainingBreakdownAnalyticsEntity> allReps,
  ) {
    // Group reps by set and sort by rep_index to maintain order (work + rest)
    final setGroups = <int, List<TrainingBreakdownAnalyticsEntity>>{};
    for (var rep in allReps) {
      if (!setGroups.containsKey(rep.setIndex)) {
        setGroups[rep.setIndex] = [];
      }
      setGroups[rep.setIndex]!.add(rep);
    }

    // Sort reps within each set by rep_index
    for (var reps in setGroups.values) {
      reps.sort((a, b) => a.repIndex.compareTo(b.repIndex));
    }

    final sortedSetIndices = setGroups.keys.toList()..sort();

    // Create bar groups for each rep (including rest)
    final barGroups = <BarChartGroupData>[];
    int xIndex = 0;

    for (var setIndex in sortedSetIndices) {
      final repsInSet = setGroups[setIndex]!;

      for (var rep in repsInSet) {
        // Calculate duration completion percentage
        final targetDuration = _getTargetDuration(rep);
        final double barHeight;
        final Color color;

        if (rep.isSkipped) {
          // Skipped reps = 0%
          barHeight = 0.0;
          color = Theme.of(context).colorScheme.primary.withValues(alpha: 0.3);
        } else if (targetDuration != null && targetDuration > 0) {
          // Show actual_duration / target_duration as percentage
          barHeight = (rep.actualDurationSeconds / targetDuration * 100).clamp(0.0, 150.0);

          // Color based on completion ratio
          if (rep.isRestRep) {
            // Rest reps: blue if completed
            color = Colors.blue.withValues(alpha: 0.6);
          } else {
            // Work reps: green if success, orange if failed
            color = rep.isSuccess ? Colors.green : Colors.orange;
          }
        } else {
          // No target duration available - show as 100% if success
          barHeight = rep.isSuccess ? 100.0 : 0.0;
          color = rep.isRestRep
              ? Colors.blue.withValues(alpha: 0.6)
              : rep.isSuccess
                ? Colors.green
                : Colors.orange;
        }

        barGroups.add(
          BarChartGroupData(
            x: xIndex,
            barRods: [
              BarChartRodData(
                toY: barHeight,
                color: color,
                width: 20,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
              ),
            ],
            barsSpace: 2, // Tight spacing between bars in same set
          ),
        );
        xIndex++;
      }
    }

    // Calculate minimum width needed for bars (20px per bar + 2px spacing)
    final minWidth = allReps.length * 22.0;
    final shouldScroll = minWidth > MediaQuery.of(context).size.width - 64; // Account for padding

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bar chart with horizontal scroll
        SizedBox(
          height: 170,
          child: shouldScroll
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: minWidth,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.start,
                        maxY: 150,
                        minY: 0,
                        barGroups: barGroups,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 50,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: 50,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toInt()}%',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                                  fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                                  height: GridTypography.height10,
                                ),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= allReps.length) {
                            return const SizedBox.shrink();
                          }

                          final rep = allReps[index];

                          // Show rep number within its set
                          return Padding(
                            padding: EdgeInsets.only(top: ResponsiveUtils.responsiveSpacing(context, 4)),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'R${rep.repIndex}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                                        fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                                        height: GridTypography.height10,
                                      ),
                                ),
                                Text(
                                  'S${rep.setIndex}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                                        fontSize: GridTypography.size9 * ResponsiveUtils.responsiveFontScale(context),
                                        height: GridTypography.height9,
                                      ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                        borderData: FlBorderData(show: false),
                        barTouchData: BarTouchData(enabled: false),
                      ),
                    ),
                  ),
                )
              : BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.center,
                    maxY: 150,
                    minY: 0,
                    barGroups: barGroups,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 50,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          strokeWidth: 1,
                        );
                      },
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 32,
                          interval: 50,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              '${value.toInt()}%',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                                    fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                                    height: GridTypography.height10,
                                  ),
                            );
                          },
                        ),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 32,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= allReps.length) {
                              return const SizedBox.shrink();
                            }

                            final rep = allReps[index];

                            // Show rep number within its set
                            return Padding(
                              padding: EdgeInsets.only(top: ResponsiveUtils.responsiveSpacing(context, 4)),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'R${rep.repIndex}',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                                          fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                                          height: GridTypography.height10,
                                        ),
                                  ),
                                  Text(
                                    'S${rep.setIndex}',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                                          fontSize: GridTypography.size9 * ResponsiveUtils.responsiveFontScale(context),
                                          height: GridTypography.height9,
                                        ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barTouchData: BarTouchData(enabled: false),
                  ),
                ),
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
              _buildLegendItem(context, Colors.green, 'Work Complete'),
              _buildLegendItem(context, Colors.orange, 'Work Failed'),
              _buildLegendItem(context, Colors.blue.withValues(alpha: 0.6), 'Rest Complete'),
              _buildLegendItem(context, Theme.of(context).colorScheme.primary.withValues(alpha: 0.3), 'Skipped'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                fontSize: GridTypography.size11 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height11,
              ),
        ),
      ],
    );
  }

}
