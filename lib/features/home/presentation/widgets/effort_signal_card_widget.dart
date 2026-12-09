import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/component_heights.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/strings.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../train/presentation/pages/training_configuration_page.dart';
import '../../../train/presentation/providers/training_profile_providers.dart';
import '../../domain/entities/effort_signal_entity.dart';
import '../providers/training_insight_providers.dart';
import 'unreadable_sessions_note.dart';

/// Home card: when a workout's last runs all felt easy and went well (or
/// felt hard and fell short), suggests the user looks at its load.
class EffortSignalCardWidget extends ConsumerWidget {
  const EffortSignalCardWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signal = ref.watch(effortSignalProvider);
    return InsightCard(
      title: TrendInsightStrings.effortTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          signal.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text(
              TrendInsightStrings.effortError(error),
              style: InsightText.body(context),
            ),
            data: (signal) => signal == null
                ? Text(TrendInsightStrings.effortQuiet,
                    style: InsightText.label(context))
                : _SignalContent(signal: signal),
          ),
          const UnreadableSessionsNote(),
        ],
      ),
    );
  }
}

class _SignalContent extends ConsumerWidget {
  const _SignalContent({required this.signal});

  final EffortSignalEntity signal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    final easy = signal.kind == EffortSignalKind.readyForMore;
    final dateFormat = DateFormat('d MMM');
    final divider =
        Theme.of(context).colorScheme.primary.withValues(alpha: 0.12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          easy
              ? TrendInsightStrings.effortFeltEasy(signal.profileName)
              : TrendInsightStrings.effortFeltHard(signal.profileName),
          style: InsightText.title(context),
        ),
        SizedBox(height: gap),
        for (var i = 0; i < signal.runs.length; i++)
          Container(
            height: ResponsiveUtils.responsiveSpacing(
                context, AppComponentHeights.buttonSmall),
            decoration: BoxDecoration(
              border: i == signal.runs.length - 1
                  ? null
                  : Border(bottom: BorderSide(color: divider)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.xxxl),
                  child: Text(dateFormat.format(signal.runs[i].completedAt),
                      style: InsightText.label(context)),
                ),
                Expanded(
                  child: Text(
                    TrendInsightStrings.ratingLabels[signal.runs[i].rating] ??
                        signal.runs[i].rating,
                    style: InsightText.body(context),
                  ),
                ),
                Text('${signal.runs[i].onTargetPct.round()}%',
                    style: InsightText.body(context)
                        .copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        SizedBox(height: gap),
        Text(
          easy
              ? TrendInsightStrings.effortReadyForMore
              : TrendInsightStrings.effortBackOff,
          style: InsightText.body(context),
        ),
        SizedBox(height: gap),
        SizedBox(
          width: double.infinity,
          height: ResponsiveUtils.responsiveSpacing(
              context, AppComponentHeights.buttonMedium),
          child: OutlinedButton(
            onPressed: () => _openWorkout(context, ref),
            child: Text(TrendInsightStrings.effortEdit(signal.profileName)),
          ),
        ),
      ],
    );
  }

  Future<void> _openWorkout(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final result = await ref
        .read(trainingProfileRepositoryProvider)
        .getTrainingProfile(signal.profileId);
    result.fold(
      (failure) =>
          messenger.showSnackBar(SnackBar(content: Text(failure.message))),
      (profile) {
        if (profile == null) {
          messenger.showSnackBar(const SnackBar(
              content: Text(TrendInsightStrings.effortWorkoutGone)));
          return;
        }
        navigator.push(MaterialPageRoute(
          builder: (_) => TrainingConfigurationPage(profile: profile),
        ));
      },
    );
  }
}
