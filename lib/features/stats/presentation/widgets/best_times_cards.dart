import 'package:flutter/material.dart';

import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/insight_column_bars.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../domain/entities/stats_entities.dart';
import '../stats_strings.dart';
import '../utils/stats_format.dart';

/// The part of the day the user pulls strongest, against their usual.
class TimeOfDayCard extends StatelessWidget {
  const TimeOfDayCard({super.key, required this.stat});

  final StrongestSlot<DayPart> stat;

  @override
  Widget build(BuildContext context) {
    const parts = DayPart.values;
    return _SlotCard(
      title: StatsStrings.timeOfDayTitle,
      lead: StatsFormat.dayPart(stat.best),
      detail: stat.bestPercent.round() <= 0
          ? StatsStrings.atUsual
          : StatsStrings.aboveUsual(StatsFormat.percent(stat.bestPercent)),
      values: [for (final part in parts) stat.percentBySlot[part]],
      labels: [for (final part in parts) StatsFormat.dayPart(part)],
      highlight: parts.indexOf(stat.best),
      semanticsLabel: _slotsLabel(stat.percentBySlot
          .map((part, pct) => MapEntry(StatsFormat.dayPart(part), pct))),
    );
  }
}

/// The weekday the user pulls strongest, and the one they train most.
class WeekdayCard extends StatelessWidget {
  const WeekdayCard({
    super.key,
    required this.stat,
    required this.mostTrained,
  });

  final StrongestSlot<int> stat;
  final int mostTrained;

  @override
  Widget build(BuildContext context) {
    final days = [
      for (var day = DateTime.monday; day <= DateTime.sunday; day++) day
    ];
    return _SlotCard(
      title: StatsStrings.weekdayTitle,
      lead: StatsFormat.weekday(stat.best),
      detail: StatsStrings.weekdayDetail(StatsFormat.percent(stat.bestPercent),
          StatsFormat.weekday(mostTrained)),
      values: [for (final day in days) stat.percentBySlot[day]],
      labels: StatsStrings.weekdayLetters,
      highlight: stat.best - DateTime.monday,
      semanticsLabel: _slotsLabel(stat.percentBySlot
          .map((day, pct) => MapEntry(StatsFormat.weekday(day), pct))),
    );
  }
}

String _slotsLabel(Map<String, double> percentBySlot) =>
    StatsStrings.slotBarsLabel(percentBySlot.entries
        .map((e) =>
            '${e.key} ${e.value < 0 ? '−' : '+'}${StatsFormat.percent(e.value)}')
        .join(', '));

class _SlotCard extends StatelessWidget {
  const _SlotCard({
    required this.title,
    required this.lead,
    required this.detail,
    required this.values,
    required this.labels,
    required this.highlight,
    required this.semanticsLabel,
  });

  final String title;
  final String lead;
  final String detail;
  final List<double?> values;
  final List<String> labels;
  final int highlight;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return InsightCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(lead,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: InsightText.value(context)),
          Text(detail, style: InsightText.label(context)),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          InsightColumnBars(
            values: values,
            labels: labels,
            highlight: highlight,
            semanticsLabel: semanticsLabel,
          ),
        ],
      ),
    );
  }
}

/// Two small cards side by side: rest days before a record and the
/// training streak. Either may be missing.
class RestAndStreakRow extends StatelessWidget {
  const RestAndStreakRow({super.key, this.rest, this.streak});

  final RestBeforeRecord? rest;
  final TrainingStreak? streak;

  @override
  Widget build(BuildContext context) {
    final rest = this.rest;
    final streak = this.streak;
    final cards = [
      if (rest != null)
        _SmallCard(
          title: StatsStrings.restDaysTitle,
          value: StatsStrings.daysOff(rest.daysOff),
          detail: StatsStrings.restDaysDetail(rest.matching, rest.records),
        ),
      if (streak != null)
        _SmallCard(
          title: StatsStrings.streakTitle,
          value: StatsStrings.weeks(streak.longestWeeks),
          detail: StatsStrings.streakDetail(streak.currentWeeks),
        ),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, card) in cards.indexed) ...[
            if (i > 0)
              SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.md)),
            Expanded(child: card),
          ],
        ],
      ),
    );
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.title,
    required this.value,
    required this.detail,
  });

  final String title;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return InsightCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: InsightText.value(context)),
          Text(detail, style: InsightText.label(context)),
        ],
      ),
    );
  }
}
