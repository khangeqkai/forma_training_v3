import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/set_entity.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/services/repetition_format_service.dart';
import '../training_session_strings.dart';

/// The target mode of an expanded profile card: the one fact the collapsed
/// summary line does not say.
class TrainingProfileCardDetails extends StatelessWidget {
  final TrainingProfileEntity profile;

  const TrainingProfileCardDetails({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return _SectionBox(
      child: _DetailRow(
        label: TrainingSessionStrings.targetPowerLabel,
        value: _formatTargetPowerMode(profile.targetPowerMode),
      ),
    );
  }

  String _formatTargetPowerMode(TargetPowerMode mode) {
    switch (mode) {
      case TargetPowerMode.percentMaxPull:
        return TrainingSessionStrings.targetPercentMaxPull;
      case TargetPowerMode.percentTodaysMaxPull:
        return TrainingSessionStrings.targetPercentTodaysMax;
      case TargetPowerMode.manual:
        return TrainingSessionStrings.targetManual;
    }
  }
}

/// Work reps and duration of the first five sets of a profile.
class TrainingProfileCardSetsBreakdown extends StatelessWidget {
  static const int _maxSetsShown = 5;

  final TrainingProfileEntity profile;

  const TrainingProfileCardSetsBreakdown({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Count work reps for each set
    final setsBreakdown = profile.sets.asMap().entries.map((entry) {
      final setIndex = entry.key;
      final set = entry.value;
      final workReps =
          set.repetitions.where((r) => r.type != RepetitionType.rest).length;
      return MapEntry(setIndex, workReps);
    }).toList();

    return _SectionBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            TrainingSessionStrings.setsBreakdown,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: colorScheme.primary,
                ),
          ),
          const SizedBox(
              height:
                  AppSpacing.sm),
          ...setsBreakdown.take(_maxSetsShown).map((entry) => Padding(
                padding: const EdgeInsets.only(
                    bottom: AppSpacing.xs),
                child: _SetBreakdownRow(
                  set: profile.sets[entry.key],
                  setNumber: entry.key + 1,
                  workReps: entry.value,
                ),
              )),
          if (profile.setCount > _maxSetsShown)
            Text(
              TrainingSessionStrings.moreSets(profile.setCount - _maxSetsShown),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                    fontStyle: FontStyle.italic,
                  ),
            ),
        ],
      ),
    );
  }
}

class _SectionBox extends StatelessWidget {
  final Widget child;

  const _SectionBox({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(
          AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .primary
            .withValues(alpha: AppOpacity.x05),
        borderRadius: BorderRadius.circular(
          AppBorderRadius.sm,
        ),
      ),
      child: child,
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: AppFontWeight.emphasis,
              ),
        ),
      ],
    );
  }
}

class _SetBreakdownRow extends StatelessWidget {
  final SetEntity set;
  final int setNumber;
  final int workReps;

  const _SetBreakdownRow({
    required this.set,
    required this.setNumber,
    required this.workReps,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final setDuration = RepetitionFormatService.formatTotalDuration(
        RepetitionFormatService.calculateTotalDuration(set.repetitions));
    const badgeSize =
        AppIconSizes.lg;

    return Row(
      children: [
        Container(
          width: badgeSize,
          height: badgeSize,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: AppOpacity.x15),
            borderRadius: BorderRadius.circular(AppBorderRadius.sm),
          ),
          child: Center(
            child: Text(
              '$setNumber',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: AppFontWeight.emphasis,
              ),
            ),
          ),
        ),
        const SizedBox(
            width: AppSpacing.sm),
        Expanded(
          child: Text(
            TrainingSessionStrings.workRepsInSet(workReps),
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          setDuration,
          style: textTheme.bodySmall?.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}
