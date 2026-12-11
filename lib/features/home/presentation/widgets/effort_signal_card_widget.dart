import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/training_strings.dart';
import '../../../../core/widgets/insight_placeholder.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../train/presentation/pages/training_configuration_page.dart';
import '../../../train/presentation/providers/training_profile_providers.dart';
import '../../domain/entities/effort_signal_entity.dart';
import '../providers/training_insight_providers.dart';
import 'unreadable_sessions_note.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/snackbar_service.dart';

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
          ContentSwap(
            child: signal.when(
              loading: () => const InsightPlaceholder.rows(
                  key: ValueKey('loading'), count: 3),
              error: (error, _) => Text(
                TrendInsightStrings.effortError(error),
                key: const ValueKey('error'),
                style: InsightText.body(context),
              ),
              // Home hides the card when there is no signal
              data: (signal) => signal == null
                  ? const SizedBox.shrink(key: ValueKey('none'))
                  : _SignalContent(
                      key: const ValueKey('content'), signal: signal),
            ),
          ),
          const UnreadableSessionsNote(),
        ],
      ),
    );
  }
}

class _SignalContent extends ConsumerWidget {
  /// Width of the date at the start of each row.
  static const double _dateColumnWidth = 64;

  const _SignalContent({super.key, required this.signal});

  final EffortSignalEntity signal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const gap = AppSpacing.sm;
    final easy = signal.kind == EffortSignalKind.readyForMore;
    final dateFormat = DateFormat('d MMM');
    final divider =
        Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          easy
              ? TrendInsightStrings.effortFeltEasy(signal.profileName)
              : TrendInsightStrings.effortFeltHard(signal.profileName),
          style: InsightText.title(context),
        ),
        const SizedBox(height: gap),
        for (var i = 0; i < signal.runs.length; i++)
          Container(
            height: AppComponentHeights.buttonSmall,
            decoration: BoxDecoration(
              border: i == signal.runs.length - 1
                  ? null
                  : Border(bottom: BorderSide(color: divider)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: _dateColumnWidth,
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
                        .copyWith(fontWeight: AppFontWeight.emphasis)),
              ],
            ),
          ),
        const SizedBox(height: gap),
        Text(
          easy
              ? TrendInsightStrings.effortReadyForMore
              : TrendInsightStrings.effortBackOff,
          style: InsightText.body(context),
        ),
        const SizedBox(height: gap),
        SizedBox(
          width: double.infinity,
          height: AppComponentHeights.buttonMedium,
          child: OutlinedButton(
            onPressed: () => _openWorkout(context, ref),
            child: Text(TrendInsightStrings.effortEdit(signal.profileName)),
          ),
        ),
      ],
    );
  }

  Future<void> _openWorkout(BuildContext context, WidgetRef ref) async {
    final navigator = Navigator.of(context);
    final result = await ref
        .read(trainingProfileRepositoryProvider)
        .getTrainingProfile(signal.profileId);
    if (!context.mounted) return;
    result.fold(
      (failure) => SnackBarService.showError(context, failure.message),
      (profile) {
        if (profile == null) {
          SnackBarService.showWarning(
              context, TrendInsightStrings.effortWorkoutGone);
          return;
        }
        navigator.push(MaterialPageRoute(
          builder: (_) => TrainingConfigurationPage(profile: profile),
        ));
      },
    );
  }
}
