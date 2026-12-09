import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/strings.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../domain/entities/session_performance_entity.dart';
import '../../domain/services/fade_analysis_service.dart';
import '../../domain/services/rep_hand_resolver.dart';
import '../providers/workout_insight_providers.dart';
import 'insight_force_format.dart';
import 'rep_force_bars_chart.dart';

/// "Where it got hard": how much force dropped from the first set to the
/// last, which reps failed on which hand, and whether earlier runs of the
/// workout failed in the same place.
class FadeAndFailCard extends ConsumerWidget {
  const FadeAndFailCard({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fade = ref.watch(fadeAnalysisProvider(sessionId));
    final history = ref.watch(workoutHistoryProvider(sessionId));

    return fade.when(
      // The comparison card above already shows loading progress.
      loading: () => const SizedBox.shrink(),
      error: (error, _) => InsightCard(
        title: SessionInsightStrings.fadeTitle,
        child: Text(SessionInsightStrings.fadeFailed(error),
            style: InsightText.body(context)),
      ),
      data: (fade) {
        final session = history.requireValue.current;
        if (fade.heldForce) {
          return InsightCard(
            title: SessionInsightStrings.fadeTitle,
            child: Text(SessionInsightStrings.heldForce,
                style: InsightText.body(context)),
          );
        }
        return InsightCard(
          title: SessionInsightStrings.fadeTitle,
          child: _content(context, fade, session),
        );
      },
    );
  }

  Widget _content(
    BuildContext context,
    FadeAnalysisEntity fade,
    SessionPerformanceEntity session,
  ) {
    final sm = SizedBox(
        height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm));
    final md = SizedBox(
        height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md));
    final change = fade.forceChangePct;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (change != null)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            children: [
              InsightValue(value: _pct(change), hero: true),
              Padding(
                padding: EdgeInsets.only(
                    bottom: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.sm)),
                child: Text(
                  SessionInsightStrings.forceInSet(
                      fade.lastSetNumber, fade.firstSetNumber),
                  style: InsightText.body(context),
                ),
              ),
            ],
          ),
        if (change == null)
          Text(SessionInsightStrings.notEnoughSets,
              style: InsightText.body(context)),
        sm,
        RepForceBarsChart(sets: session.sets),
        sm,
        Text(SessionInsightStrings.chartCaption,
            style: InsightText.label(context)),
        if (fade.hasFailures) ...[
          md,
          InsightHandBoxes(
            emphasise: _mostFailed(fade),
            left: _hand(context, fade.failedFor(TrainingHand.left)),
            right: _hand(context, fade.failedFor(TrainingHand.right)),
          ),
        ],
        if (fade.failuresInLastSet) ...[
          md,
          _Advice(fade: fade),
        ],
      ],
    );
  }

  int? _mostFailed(FadeAnalysisEntity fade) {
    final left = fade.leftFailed.length;
    final right = fade.rightFailed.length;
    if (left == right) return null;
    return left > right ? 0 : 1;
  }

  List<Widget> _hand(BuildContext context, List<RepPerformance> failed) {
    return [
      InsightValue(value: '${failed.length}'),
      Text(SessionInsightStrings.failedReps(failed.length),
          style: InsightText.onGold(context)),
      if (failed.isNotEmpty)
        Text(_positions(failed), style: InsightText.onGold(context)),
    ];
  }

  /// "set 3, rep 5" · "set 3, reps 4 and 6" · "set 2, rep 3 · set 3, rep 5"
  static String _positions(List<RepPerformance> failed) {
    final bySet = <int, List<int>>{};
    for (final rep in failed) {
      bySet.putIfAbsent(rep.setNumber, () => []).add(rep.repNumber);
    }
    return bySet.entries.map((entry) {
      final reps = entry.value..sort();
      if (reps.length == 1) return 'set ${entry.key}, rep ${reps.first}';
      final head = reps.sublist(0, reps.length - 1).join(', ');
      return 'set ${entry.key}, reps $head and ${reps.last}';
    }).join(' · ');
  }

  static String _pct(double change) {
    final rounded = change.round();
    if (rounded == 0) return '0%';
    return rounded > 0 ? '+$rounded%' : '−${rounded.abs()}%';
  }
}

class _Advice extends StatelessWidget {
  const _Advice({required this.fade});

  final FadeAnalysisEntity fade;

  @override
  Widget build(BuildContext context) {
    final set = fade.lastSetNumberPlanned;
    final pattern = fade.recentRunsCompared == 0
        ? ''
        : SessionInsightStrings.samePattern(
            fade.recentRunsWithSamePattern, fade.recentRunsCompared);
    final rest = fade.restBetweenSetsSeconds;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.large),
        border:
            Border.all(color: AppColors.insightAccent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${SessionInsightStrings.allFailuresInSet(set)}$pattern',
              style: InsightText.body(context)),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            rest == null
                ? SessionInsightStrings.noRestAdvice(set)
                : SessionInsightStrings.restAdvice(
                    InsightForceFormat.duration(rest), set),
            style: InsightText.label(context),
          ),
        ],
      ),
    );
  }
}
