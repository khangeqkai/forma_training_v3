import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/data_rows.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/insight_widgets.dart';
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
              // Set header: how many reps held, and what the column at the
              // right shows
              Padding(
                padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$completedWorkReps/$totalWorkReps reps',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    Text(
                      AnalyticsStrings.avgForceColumn,
                      style: InsightText.label(context),
                    ),
                    // Room for the chevron the rep rows end with
                    SizedBox(
                        width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.xs) +
                            ResponsiveUtils.responsiveIconSize(
                                context, AppIconSizes.md)),
                  ],
                ),
              ),

              // Reps list (all reps including rest)
              ...allReps.map((rep) => _buildRepRow(context, rep)),
            ],
          ),
);
  }

  Widget _buildRepRow(
      BuildContext context, TrainingBreakdownAnalyticsEntity rep) {
    const resolver = RepHandResolver();
    final planned =
        resolver.plannedRep(widget.session.trainingProfileSnapshot, rep);
    final horizontal =
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);

    // A rest is a line in the list, not a row
    if (rep.isRestRep) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontal),
        child: LabelledDivider(
            AnalyticsStrings.restDivider(planned.durationSeconds)),
      );
    }

    final primary = Theme.of(context).colorScheme.primary;
    final force = InsightForceFormat.watch(ref);
    final hand = resolver.handOfPlanned(planned);
    final opensDetail = !rep.isSkipped;

    final Widget lead;
    if (rep.isSkipped) {
      lead = Text(AnalyticsStrings.statusSkipped,
          style: InsightText.label(context));
    } else {
      final avg = rep.actualAvgForce;
      final times = rep.actualDurationSeconds.toStringAsFixed(1);
      final target = planned.durationSeconds.toStringAsFixed(1);
      lead = LeadValue(
        value: avg == null ? '-' : force.value(avg),
        unit: avg == null ? null : force.unit,
        label: rep.isSuccess
            ? AnalyticsStrings.repDurations(times, target)
            : AnalyticsStrings.failedRepDurations(times, target),
        labelColor: rep.isSuccess ? null : AppColors.danger,
      );
    }

    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontal,
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AnalyticsStrings.repName(widget.session.workRepNumber(rep)),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  hand == TrainingHand.left
                      ? AnalyticsStrings.left
                      : AnalyticsStrings.right,
                  style: InsightText.label(context),
                ),
              ],
            ),
          ),
          lead,
          SizedBox(
              width:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
          SizedBox(
            width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
            child: opensDetail
                ? Icon(
                    Icons.chevron_right,
                    color: primary.withValues(alpha: AppOpacity.x50),
                    size: ResponsiveUtils.responsiveIconSize(
                        context, AppIconSizes.md),
                  )
                : null,
          ),
        ],
      ),
    );

    // Skipped reps have no force data to open
    if (!opensDetail) {
      return Material(color: Colors.transparent, child: content);
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => IndividualRepDetailModal(
              breakdown: rep,
              session: widget.session,
            ),
          ),
        ),
        child: content,
      ),
    );
  }
}
