import 'package:flutter/material.dart';

import '../../../../core/theme/opacity.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/data_rows.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../domain/entities/stats_entities.dart';
import '../stats_strings.dart';
import '../utils/stats_format.dart';
import 'all_time_card.dart';

/// Which of a hand's max pull attempts tends to be its strongest.
class PullOrderCard extends StatelessWidget {
  const PullOrderCard({super.key, required this.stat});

  final PullOrderStat stat;

  @override
  Widget build(BuildContext context) {
    final winner = stat.winner;
    const ordinals = StatsStrings.pullOrdinals;
    final primary = Theme.of(context).colorScheme.primary;
    final gold = Theme.of(context).colorScheme.tertiary;
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    return InsightCard(
      title: StatsStrings.pullOrderTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(StatsStrings.pullOrderValue(ordinals[winner]),
              style: InsightText.value(context)),
          Text(StatsStrings.pullOrderDetail(stat.counts[winner], stat.total),
              style: InsightText.label(context)),
          for (final (i, count) in stat.counts.indexed) ...[
            SizedBox(height: gap),
            ShareBar(
              label: ordinals[i],
              count: count,
              total: stat.total,
              color: i == winner
                  ? gold
                  : primary.withValues(alpha: AppOpacity.x50),
              semanticsLabel: StatsStrings.pullOrderBarLabel(
                  ordinals[i], count, stat.total),
            ),
          ],
          if (stat.leftOut > 0) ...[
            SizedBox(height: gap),
            Text(StatsStrings.pullOrderLeftOut(stat.leftOut),
                style: InsightText.label(context)),
          ],
        ],
      ),
    );
  }
}

/// Rests as taken against rests as planned.
class RestsCard extends StatelessWidget {
  const RestsCard({super.key, required this.habit});

  final RestHabit habit;

  @override
  Widget build(BuildContext context) {
    final diff = habit.takenSeconds - habit.plannedSeconds;
    return _PlanCard(
      title: StatsStrings.restsTitle,
      lead: diff.round() == 0
          ? Text(StatsStrings.onTime, style: InsightText.value(context))
          : StatsDurationText(
              seconds: diff.abs(),
              suffix:
                  diff < 0 ? StatsStrings.restsShort : StatsStrings.restsLong,
            ),
      detail: StatsStrings.restsDetail(
        StatsFormat.duration(habit.plannedSeconds),
        StatsFormat.duration(habit.takenSeconds),
      ),
    );
  }
}

/// Full workouts' real length against the length the plan adds up to.
class SessionLengthCard extends StatelessWidget {
  const SessionLengthCard({super.key, required this.habit});

  final SessionLengthHabit habit;

  @override
  Widget build(BuildContext context) {
    final diff = habit.realSeconds - habit.plannedSeconds;
    return _PlanCard(
      title: StatsStrings.lengthTitle,
      lead: diff.round() == 0
          ? Text(StatsStrings.onTime, style: InsightText.value(context))
          : StatsDurationText(
              seconds: diff.abs(),
              sign:
                  diff > 0 ? StatsStrings.longerSign : StatsStrings.shorterSign,
            ),
      detail: StatsStrings.lengthDetail(
        StatsFormat.duration(habit.plannedSeconds),
        StatsFormat.duration(habit.realSeconds),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.lead,
    required this.detail,
  });

  final String title;
  final Widget lead;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return InsightCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          lead,
          Text(detail, style: InsightText.label(context)),
        ],
      ),
    );
  }
}
