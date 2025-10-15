import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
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

          // Session Notes
          if (widget.session.notes != null && widget.session.notes!.isNotEmpty) ...[
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            _buildNotesCard(context),
          ],
        ],
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: ResponsiveUtils.responsiveIconSize(context, 48),
              color: Theme.of(context).colorScheme.error,
            ),
            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Text(
              'Failed to load session data',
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
                    : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
              ),
              iconSize: ResponsiveUtils.responsiveIconSize(context, 32),
            ),

            // Set indicator
            Expanded(
              child: Center(
                child: Text(
                  'Set ${_currentSetIndex + 1}/$totalSets',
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
                    : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
              ),
              iconSize: ResponsiveUtils.responsiveIconSize(context, 32),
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
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: completedWorkReps == totalWorkReps
                            ? Colors.green.withValues(alpha: 0.2)
                            : Colors.orange.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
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
        ),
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

    if (setIdx >= 0 && setIdx < profile.sets.length) {
      final set = profile.sets[setIdx];
      if (repIdx >= 0 && repIdx < set.repetitions.length) {
        final repSnapshot = set.repetitions[repIdx];
        final targetDuration = repSnapshot.durationSeconds;
        return '${rep.formattedDuration} / ${targetDuration.toStringAsFixed(1)}s • Avg: ${rep.formattedAvgForce}';
      }
    }

    // Fallback if target not found
    return '${rep.formattedDuration} • Avg: ${rep.formattedAvgForce}';
  }

  Widget _buildRepRow(BuildContext context, TrainingBreakdownAnalyticsEntity rep) {
    // Determine status text and color
    final String statusText;
    final Color statusColor;

    if (rep.isRestRep) {
      statusText = 'Rest';
      statusColor = Colors.blue;
    } else if (rep.isSkipped) {
      statusText = 'Skipped';
      statusColor = Theme.of(context).colorScheme.primary.withValues(alpha: 0.5);
    } else if (rep.isSuccess) {
      statusText = 'Success';
      statusColor = Colors.green;
    } else {
      statusText = 'Failed';
      statusColor = Colors.orange;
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
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // Rep outcome indicator
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor,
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
                      rep.isRestRep ? 'Rest ${rep.repIndex}' : 'Rep ${rep.repIndex}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                    Text(
                      statusText,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: statusColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 11 * ResponsiveUtils.responsiveFontScale(context),
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      rep.isRestRep
                          ? _getRestTimeDisplay(rep)
                          : _getWorkRepDisplay(rep),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                            fontSize: 11 * ResponsiveUtils.responsiveFontScale(context),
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
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                  size: ResponsiveUtils.responsiveIconSize(context, 20),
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

  Widget _buildNotesCard(BuildContext context) {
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
              Text(
                'Notes',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(
                  height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Text(
                widget.session.notes!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
