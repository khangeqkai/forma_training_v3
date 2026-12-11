import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/training_strings.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../domain/entities/stats_inputs.dart';
import '../providers/stats_providers.dart';
import '../stats_strings.dart';
import 'all_time_card.dart';
import 'best_times_cards.dart';
import 'records_group.dart';
import 'session_habits_cards.dart';

/// The cards of the "Your numbers" page, in order. A stat with too little
/// data yet has no card ("nothing to say, no card"); when any is missing,
/// one quiet line says more will come.
class YourNumbersCards extends ConsumerWidget {
  const YourNumbersCards({super.key, required this.runs, required this.tests});

  final TrainingRuns runs;
  final MaxPullTestsRead tests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = <Widget>[];
    var missing = false;
    void add(Widget? card) {
      if (card == null) {
        missing = true;
      } else {
        cards.add(card);
      }
    }

    final hasTraining =
        ref.watch(lifetimeTotalsProvider).valueOrNull?.hasTraining ?? true;
    add(hasTraining ? const AllTimeCard() : null);

    _section(ref.watch(statsRecordsProvider), add,
        (records) => [records.isEmpty ? null : RecordsGroup(records: records)]);

    _section(ref.watch(bestTimesProvider), add, (best) {
      final timeOfDay = best.timeOfDay;
      final weekday = best.weekday;
      final mostTrained = best.mostTrainedWeekday;
      return [
        timeOfDay == null ? null : TimeOfDayCard(stat: timeOfDay),
        weekday == null || mostTrained == null
            ? null
            : WeekdayCard(stat: weekday, mostTrained: mostTrained),
        best.restBeforeRecord == null && best.streak == null
            ? null
            : RestAndStreakRow(
                rest: best.restBeforeRecord, streak: best.streak),
      ];
    });
    final best = ref.watch(bestTimesProvider).valueOrNull;
    if (best != null &&
        (best.restBeforeRecord == null || best.streak == null)) {
      missing = true;
    }

    _section(ref.watch(sessionHabitsProvider), add, (habits) {
      final rests = habits.rests;
      final length = habits.length;
      return [
        rests == null ? null : RestsCard(habit: rests),
        length == null ? null : SessionLengthCard(habit: length),
      ];
    });

    // Decoding every test takes a while, so this card comes last and
    // appears when it is ready.
    final pullOrder = ref.watch(pullOrderStatProvider);
    if (!pullOrder.isLoading || pullOrder.hasValue) {
      _section(pullOrder, add,
          (stat) => [stat == null ? null : PullOrderCard(stat: stat)]);
    }

    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);
    final notes = [
      if (missing) StatsStrings.moreLater,
      if (runs.unreadableCount > 0)
        TrendInsightStrings.unreadableSessions(runs.unreadableCount),
      if (tests.unreadableCount > 0)
        StatsStrings.maxPullUnreadable(tests.unreadableCount),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, card) in cards.indexed) ...[
          if (i > 0) SizedBox(height: gap),
          card,
        ],
        for (final note in notes) ...[
          SizedBox(height: gap),
          Text(note, style: InsightText.label(context)),
        ],
      ],
    );
  }

  /// Adds a section's cards once its data is in; [build] gives null for a
  /// card with nothing to say yet. An error shows in a card of its own.
  void _section<T>(
    AsyncValue<T> value,
    void Function(Widget? card) add,
    List<Widget?> Function(T data) build,
  ) {
    value.when(
      loading: () {},
      error: (error, _) => add(_ErrorCard(error: error)),
      data: (data) => build(data).forEach(add),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return InsightCard(
      child:
          Text(StatsStrings.loadError(error), style: InsightText.body(context)),
    );
  }
}
