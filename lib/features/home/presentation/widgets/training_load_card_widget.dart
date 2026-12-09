import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/constants/training_strings.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../domain/entities/training_load_entity.dart';
import '../providers/training_insight_providers.dart';
import 'unreadable_sessions_note.dart';

/// Home card: time under load in the last 7 days, per hand, against the
/// weeks before.
class TrainingLoadCardWidget extends ConsumerWidget {
  const TrainingLoadCardWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final load = ref.watch(trainingLoadProvider);
    return InsightCard(
      title: TrendInsightStrings.loadTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          load.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text(
              TrendInsightStrings.loadError(error),
              style: InsightText.body(context),
            ),
            data: (load) => _LoadContent(load: load),
          ),
          const UnreadableSessionsNote(),
        ],
      ),
    );
  }
}

class _LoadContent extends StatelessWidget {
  const _LoadContent({required this.load});

  final TrainingLoadEntity load;

  @override
  Widget build(BuildContext context) {
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    final hasWeek = load.totalSeconds > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasWeek) ...[
                    InsightValue(
                        value: formatMinutes(load.totalSeconds), hero: true),
                    Text(
                      TrendInsightStrings.loadSummary(load.sessionCount),
                      style: InsightText.label(context),
                    ),
                  ] else
                    Text(TrendInsightStrings.loadNone,
                        style: InsightText.body(context)),
                ],
              ),
            ),
            if (load.hasAnyTraining)
              InsightMiniBars(
                values: load.weeklySeconds.map((s) => s / 60).toList(),
                semanticsLabel: TrendInsightStrings.loadWeeksLabel,
              ),
          ],
        ),
        if (hasWeek) ...[
          SizedBox(height: gap),
          InsightHandBoxes(
            left: _hand(context, load.leftSeconds),
            right: _hand(context, load.rightSeconds),
          ),
        ],
      ],
    );
  }

  List<Widget> _hand(BuildContext context, double seconds) => [
        InsightValue(value: formatMinutes(seconds)),
        Text(TrendInsightStrings.loadUnit, style: InsightText.label(context)),
      ];
}

/// Seconds as m:ss.
String formatMinutes(double seconds) {
  final total = seconds.round();
  final minutes = total ~/ 60;
  final rest = (total % 60).toString().padLeft(2, '0');
  return '$minutes:$rest';
}
