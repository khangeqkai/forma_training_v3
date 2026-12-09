import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/strings.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/entities/session_performance_entity.dart';
import '../../domain/entities/workout_history_entity.dart';
import '../../domain/services/rep_hand_resolver.dart';
import '../providers/workout_insight_providers.dart';
import 'insight_force_format.dart';

/// "Compared with last time": the session's on-target share and each hand's
/// force and reps, next to the previous run of the same workout on the same
/// edge.
class SessionComparisonCard extends ConsumerWidget {
  const SessionComparisonCard({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(workoutHistoryProvider(sessionId));
    final isMetric = ref.watch(profileControllerProvider).isMetricUnits;

    return history.when(
      loading: () => const InsightCard(child: _Loading()),
      error: (error, _) => InsightCard(
        child: Text(SessionInsightStrings.historyFailed(error),
            style: InsightText.body(context)),
      ),
      data: (history) => InsightCard(
        child: _content(context, history, InsightForceFormat(isMetric)),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    WorkoutHistoryEntity history,
    InsightForceFormat force,
  ) {
    final gap = SizedBox(
        height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm));
    final current = history.current;
    final previous = history.previous;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(SessionInsightStrings.onTarget, style: InsightText.label(context)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: InsightValue(
                  value: '${current.onTargetPct.round()}%', hero: true),
            ),
            if (previous != null)
              _PreviousPct(current: current, previous: previous),
          ],
        ),
        if (history.status == WorkoutHistoryStatus.matched &&
            history.earlier.isNotEmpty) ...[
          gap,
          InsightSparkline(
            values: [for (final run in history.chronological) run.onTargetPct],
            semanticsLabel: SessionInsightStrings.sparklineLabel,
          ),
          gap,
          Text(
            SessionInsightStrings.lastRuns(
                history.chronological.length, current.profileName),
            style: InsightText.label(context),
          ),
        ],
        if (history.status == WorkoutHistoryStatus.matched &&
            history.earlier.isEmpty &&
            history.unreadableEarlierCount == 0) ...[
          gap,
          Text(SessionInsightStrings.firstRun(current.profileName),
              style: InsightText.label(context)),
        ],
        if (history.unreadableEarlierCount > 0) ...[
          gap,
          Text(
              SessionInsightStrings.unreadableRuns(
                  history.unreadableEarlierCount),
              style: InsightText.label(context)),
        ],
        if (history.status == WorkoutHistoryStatus.noWorkoutId) ...[
          gap,
          Text(SessionInsightStrings.noWorkoutId,
              style: InsightText.label(context)),
        ],
        if (history.status == WorkoutHistoryStatus.noDevice) ...[
          gap,
          Text(SessionInsightStrings.noDevice,
              style: InsightText.label(context)),
        ],
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        InsightHandBoxes(
          emphasise: _biggestGain(current, previous),
          left: _hand(context, TrainingHand.left, current, previous, force),
          right: _hand(context, TrainingHand.right, current, previous, force),
        ),
      ],
    );
  }

  /// The hand whose force rose most since last time, drawn in gold.
  int? _biggestGain(
    SessionPerformanceEntity current,
    SessionPerformanceEntity? previous,
  ) {
    if (previous == null) return null;
    double? gain(TrainingHand hand) {
      final now = current.hand(hand).avgForceKg;
      final before = previous.hand(hand).avgForceKg;
      if (now == null || before == null) return null;
      return now - before;
    }

    final left = gain(TrainingHand.left);
    final right = gain(TrainingHand.right);
    if (left == null && right == null) return null;
    if (right == null || (left != null && left >= right)) {
      return left! > 0 ? 0 : null;
    }
    return right > 0 ? 1 : null;
  }

  List<Widget> _hand(
    BuildContext context,
    TrainingHand hand,
    SessionPerformanceEntity current,
    SessionPerformanceEntity? previous,
    InsightForceFormat force,
  ) {
    final now = current.hand(hand);
    final before = previous?.hand(hand);
    final small = InsightText.onGold(context);
    final quiet = InsightText.label(context);

    final children = <Widget>[];
    if (now.avgForceKg == null) {
      children.add(Text(SessionInsightStrings.noForceReading, style: small));
    } else {
      children.add(
          InsightValue(value: force.value(now.avgForceKg!), unit: force.unit));
      final delta = before?.avgForceKg == null
          ? null
          : force.signedDelta(now.avgForceKg! - before!.avgForceKg!);
      children.add(Text(
        delta == null
            ? SessionInsightStrings.average
            : '${SessionInsightStrings.average} · $delta',
        style: small,
      ));
    }
    children.add(SizedBox(
        height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)));
    children.add(Text(
        SessionInsightStrings.repsOf(now.repsDone, now.repsPlanned),
        style: small));
    if (before != null) {
      children.add(Text(
          SessionInsightStrings.lastTimeReps(
              before.repsDone, before.repsPlanned),
          style: quiet));
    }
    return children;
  }
}

class _PreviousPct extends StatelessWidget {
  const _PreviousPct({required this.current, required this.previous});

  final SessionPerformanceEntity current;
  final SessionPerformanceEntity previous;

  @override
  Widget build(BuildContext context) {
    final delta = current.onTargetPct.round() - previous.onTargetPct.round();
    final sign = delta > 0 ? '+' : (delta < 0 ? '−' : '±');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
          ),
          decoration: BoxDecoration(
            color: delta > 0 ? AppColors.handActiveEnd : null,
            border: delta > 0
                ? null
                : Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.4)),
            borderRadius: BorderRadius.circular(AppSpacing.md),
          ),
          child: Text('$sign${delta.abs()}', style: InsightText.title(context)),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Text(
          SessionInsightStrings.lastTimePct('${previous.onTargetPct.round()}%'),
          style: InsightText.label(context),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxxl),
      child: Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
