import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/services/rep_hand_resolver.dart';
import '../providers/training_session_analytics_providers.dart';
import 'individual_rep_detail_modal.dart';

/// Training Session Overview Widget
/// Shows completion stats, target comparison, and set-by-set breakdown
class TrainingSessionOverviewWidget extends ConsumerStatefulWidget {
  final TrainingSessionAnalyticsEntity session;

  const TrainingSessionOverviewWidget({
    super.key,
    required this.session,
  });

  @override
  ConsumerState<TrainingSessionOverviewWidget> createState() => _TrainingSessionOverviewWidgetState();
}

class _TrainingSessionOverviewWidgetState extends ConsumerState<TrainingSessionOverviewWidget> {
  int _currentSetIndex = 0; // 0-based index for navigation

  @override
  Widget build(BuildContext context) {
    final breakdownAsync = ref.watch(
      trainingBreakdownBySessionProvider(widget.session.id),
    );

    return breakdownAsync.when(
      data: (breakdownRecords) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Set-by-Set Breakdown
          _buildSetBreakdownSection(context, breakdownRecords),
        ],
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.xl),
              color: Theme.of(context).colorScheme.error,
            ),
            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Text(
              AnalyticsStrings.failedToLoadSessionData,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetBreakdownSection(
    BuildContext context,
    List<TrainingBreakdownAnalyticsEntity> breakdownRecords,
  ) {
    // Group records by set
    final setGroups = <int, List<TrainingBreakdownAnalyticsEntity>>{};
    for (var record in breakdownRecords) {
      if (!setGroups.containsKey(record.setIndex)) {
        setGroups[record.setIndex] = [];
      }
      setGroups[record.setIndex]!.add(record);
    }

    // Sort sets by index
    final sortedSetIndices = setGroups.keys.toList()..sort();

    // Ensure current index is within bounds
    if (_currentSetIndex >= sortedSetIndices.length) {
      _currentSetIndex = sortedSetIndices.length - 1;
    }
    if (_currentSetIndex < 0) {
      _currentSetIndex = 0;
    }

    final totalSets = sortedSetIndices.length;
    final currentSetNumber = sortedSetIndices.isNotEmpty ? sortedSetIndices[_currentSetIndex] : 1;
    final currentSetRecords = sortedSetIndices.isNotEmpty ? setGroups[currentSetNumber]! : <TrainingBreakdownAnalyticsEntity>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with navigation
        Row(
          children: [
            // Left arrow button
            IconButton(
              onPressed: _currentSetIndex > 0
                  ? () {
                      setState(() {
                        _currentSetIndex--;
                      });
                    }
                  : null,
              icon: Icon(
                Icons.chevron_left,
                color: _currentSetIndex > 0
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x30),
              ),
              iconSize: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
            ),

            // Set indicator
            Expanded(
              child: Center(
                child: Text(
                  AnalyticsStrings.setOfTotal(_currentSetIndex + 1, totalSets),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),

            // Right arrow button
            IconButton(
              onPressed: _currentSetIndex < totalSets - 1
                  ? () {
                      setState(() {
                        _currentSetIndex++;
                      });
                    }
                  : null,
              icon: Icon(
                Icons.chevron_right,
                color: _currentSetIndex < totalSets - 1
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x30),
              ),
              iconSize: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
            ),
          ],
        ),

        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

        // Current set card
        if (sortedSetIndices.isNotEmpty)
          _buildSetCard(context, currentSetNumber, currentSetRecords),
      ],
    );
  }

  Widget _buildSetCard(
    BuildContext context,
    int setIndex,
    List<TrainingBreakdownAnalyticsEntity> setRecords,
  ) {
    // Sort all reps (work + rest) by rep_index to maintain order
    final allReps = setRecords.toList()..sort((a, b) => a.repIndex.compareTo(b.repIndex));

    final workReps = allReps.where((r) => r.isWorkRep).toList();
    final completedWorkReps = workReps.where((r) => r.isSuccess).length;
    final totalWorkReps = workReps.length;

    return GlassCard(
borderRadius: AppBorderRadius.lg,
child: Column(
            children: [
              // Set header
              Container(
                padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                ),
                child: Row(
                  children: [
                    // Set number
                    Container(
                      width: AppComponentHeights.buttonSmall,
                      height: AppComponentHeights.buttonSmall,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: AppOpacity.x10),
                        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                      ),
                      child: Center(
                        child: Text(
                          '$setIndex',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),

                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

                    // Set stats - just show completion
                    Expanded(
                      child: Text(
                        '$completedWorkReps/$totalWorkReps reps',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),

              // Reps list (all reps including rest)
              ...allReps.map((rep) => _buildRepRow(context, rep)),
            ],
          ),
);
  }

  /// Get rest time display showing actual vs target
  String _getRestTimeDisplay(TrainingBreakdownAnalyticsEntity rep) {
    // Get target duration from profile snapshot
    final profile = widget.session.trainingProfileSnapshot;
    final setIdx = rep.setIndex - 1;
    final repIdx = rep.repIndex - 1;

    if (setIdx >= 0 && setIdx < profile.sets.length) {
      final set = profile.sets[setIdx];
      if (repIdx >= 0 && repIdx < set.repetitions.length) {
        final repSnapshot = set.repetitions[repIdx];
        final targetDuration = repSnapshot.durationSeconds;
        return '${rep.formattedDuration} / ${targetDuration.toStringAsFixed(1)}s';
      }
    }

    // Fallback if target not found
    return rep.formattedDuration;
  }

  /// Get work rep display showing actual vs target duration and average force
  String _getWorkRepDisplay(TrainingBreakdownAnalyticsEntity rep) {
    // Get target duration from profile snapshot
    final profile = widget.session.trainingProfileSnapshot;
    final setIdx = rep.setIndex - 1;
    final repIdx = rep.repIndex - 1;
    // Called while building, so it follows the unit preference.
    final force = InsightForceFormat.watch(ref);
    final avg = rep.actualAvgForce;
    final avgText = avg == null ? '-' : force.withUnit(avg, gap: '');

    if (setIdx >= 0 && setIdx < profile.sets.length) {
      final set = profile.sets[setIdx];
      if (repIdx >= 0 && repIdx < set.repetitions.length) {
        final repSnapshot = set.repetitions[repIdx];
        final targetDuration = repSnapshot.durationSeconds;
        return '${rep.formattedDuration} / ${targetDuration.toStringAsFixed(1)}s • Avg: $avgText';
      }
    }

    // Fallback if target not found
    return '${rep.formattedDuration} • Avg: $avgText';
  }

  Widget _buildRepRow(BuildContext context, TrainingBreakdownAnalyticsEntity rep) {
    // Determine status text and color
    // One meaning per colour, as on "Where it got hard": failed is red,
    // rest is the live rest blue, done and skipped are white.
    // A rest has no outcome: its name is the whole title
    final String? statusText;
    final Color statusColor;
    final Color dotColor;
    final neutral =
        Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x80);

    if (rep.isRestRep) {
      statusText = null;
      statusColor = neutral;
      dotColor = AppColors.rest;
    } else if (rep.isSkipped) {
      statusText = AnalyticsStrings.statusSkipped;
      statusColor = Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x50);
      dotColor = statusColor;
    } else if (rep.isSuccess) {
      statusText = AnalyticsStrings.statusDone;
      statusColor = neutral;
      dotColor = neutral;
    } else {
      statusText = AnalyticsStrings.statusFailed;
      statusColor = AppColors.danger;
      dotColor = AppColors.danger;
    }

    // Build the content widget
    final contentWidget = Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x10),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // Rep outcome indicator
          Container(
            width: AppSpacing.sm,
            height: AppSpacing.sm,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
            ),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Rep info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      rep.isRestRep
                          ? AnalyticsStrings.restLabel
                          : AnalyticsStrings.repName(
                              widget.session.workRepNumber(rep)),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    if (statusText != null) ...[
                      SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                      Text(
                        statusText,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ],
                ),
                    const SizedBox(height: 2),
                    Text(
                      rep.isRestRep
                          ? _getRestTimeDisplay(rep)
                          : _getWorkRepDisplay(rep),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                          ),
                    ),
                  ],
                ),
              ),

              // Chevron icon - only show for completed/failed work reps (not rest or skipped)
              if (!rep.isRestRep && !rep.isSkipped) ...[
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x50),
                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                ),
              ],
            ],
          ),
    );

    // Only wrap completed/failed work reps with InkWell to make them tappable
    // Rest reps and skipped reps should not be tappable (no force data)
    if (rep.isRestRep || rep.isSkipped) {
      return Material(
        color: Colors.transparent,
        child: contentWidget,
      );
    } else {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Open individual rep detail modal for completed/failed work reps only
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => IndividualRepDetailModal(
                  breakdown: rep,
                  session: widget.session,
                ),
              ),
            );
          },
          child: contentWidget,
        ),
      );
    }
  }
}
