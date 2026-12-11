import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../../core/widgets/tap_target.dart';
import '../../domain/entities/stats_entities.dart';
import '../providers/stats_providers.dart';
import '../stats_strings.dart';
import '../utils/stats_format.dart';

/// All-time time under load. On the page it shows reps per hand and the
/// load comparison; as the Home [teaser] it shows the total and opens the
/// page.
class AllTimeCard extends ConsumerWidget {
  const AllTimeCard({super.key, this.teaser = false, this.onTap});

  final bool teaser;
  final VoidCallback? onTap;

  /// Mass of the small car in the comparison, kg.
  static const double _carKg = 1000;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = ref.watch(lifetimeTotalsProvider);
    final card = InsightCard(
      title: StatsStrings.allTimeTitle,
      trailing: teaser
          ? Icon(Icons.chevron_right,
              size: AppIconSizes.md,
              color: Theme.of(context).colorScheme.onSurfaceVariant)
          : null,
      child: totals.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Text(StatsStrings.loadError(error),
            style: InsightText.body(context)),
        data: (totals) => _content(context, totals),
      ),
    );
    return teaser ? TapTarget(onTap: onTap, child: card) : card;
  }

  Widget _content(BuildContext context, LifetimeTotals totals) {
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);
    final carSeconds = totals.loadKgSeconds / _carKg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        StatsDurationText(seconds: totals.secondsUnderLoad),
        Text(StatsStrings.allTimeSummary(totals.workoutCount),
            style: InsightText.label(context)),
        if (!teaser) ...[
          SizedBox(height: gap),
          Semantics(
            label: StatsStrings.allTimeHandsLabel(
                totals.leftReps, totals.rightReps),
            excludeSemantics: true,
            child: InsightHandBoxes(
              left: _reps(context, totals.leftReps),
              right: _reps(context, totals.rightReps),
            ),
          ),
          if (carSeconds >= 1) ...[
            SizedBox(height: gap),
            Text(StatsStrings.carLine(StatsFormat.duration(carSeconds)),
                style: InsightText.body(context)),
          ],
        ],
      ],
    );
  }

  List<Widget> _reps(BuildContext context, int reps) => [
        InsightValue(value: '$reps'),
        Text(StatsStrings.repsUnit, style: InsightText.label(context)),
      ];
}

/// A duration as a hero number: "3 h 12 min", numbers large, units small.
/// [sign] goes before the first number ("+6 min"), [suffix] after the last
/// unit ("12 s short").
class StatsDurationText extends StatelessWidget {
  const StatsDurationText({
    super.key,
    required this.seconds,
    this.sign = '',
    this.suffix = '',
  });

  final double seconds;
  final String sign;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final parts = StatsFormat.durationParts(seconds);
    return Text.rich(
      TextSpan(children: [
        for (final (i, (number, unit)) in parts.indexed) ...[
          if (i > 0) TextSpan(text: ' ', style: InsightText.unit(context)),
          TextSpan(
              text: i == 0 ? '$sign$number' : number,
              style: InsightText.hero(context)),
          TextSpan(text: ' $unit', style: InsightText.unit(context)),
        ],
        if (suffix.isNotEmpty)
          TextSpan(text: ' $suffix', style: InsightText.unit(context)),
      ]),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
