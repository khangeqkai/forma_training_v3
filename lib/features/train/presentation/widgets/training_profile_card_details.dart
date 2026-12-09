import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/set_entity.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/services/repetition_format_service.dart';
import '../training_session_strings.dart';

/// Device, target power, sets, reps and duration of an expanded profile card.
class TrainingProfileCardDetails extends StatelessWidget {
  final TrainingProfileEntity profile;
  final TrainingDeviceEntity? device;

  const TrainingProfileCardDetails({
    super.key,
    required this.profile,
    required this.device,
  });

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(
        height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm));

    return _SectionBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DetailRow(
            label: TrainingSessionStrings.deviceLabel,
            value: device?.nickname ?? TrainingSessionStrings.unknownDevice,
          ),
          gap,
          _DetailRow(
            label: TrainingSessionStrings.targetPowerLabel,
            value: _formatTargetPowerMode(profile.targetPowerMode),
          ),
          gap,
          _DetailRow(
              label: TrainingSessionStrings.setsLabel,
              value: '${profile.setCount}'),
          gap,
          _DetailRow(
              label: TrainingSessionStrings.workRepsLabel,
              value: '${profile.workRepCount}'),
          gap,
          _DetailRow(
            label: TrainingSessionStrings.totalDurationLabel,
            value: profile.formattedTotalDuration,
          ),
        ],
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
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          ...setsBreakdown.take(_maxSetsShown).map((entry) => Padding(
                padding: EdgeInsets.only(
                    bottom: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.xs)),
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
                    color:
                        colorScheme.primary.withValues(alpha: AppOpacity.x60),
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
      padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .primary
            .withValues(alpha: AppOpacity.x05),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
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
                color: colorScheme.primary.withValues(alpha: AppOpacity.x70),
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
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
    final badgeSize =
        ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg);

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
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SizedBox(
            width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        Expanded(
          child: Text(
            TrainingSessionStrings.workRepsInSet(workReps),
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.primary.withValues(alpha: AppOpacity.x80),
            ),
          ),
        ),
        Text(
          setDuration,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.primary.withValues(alpha: AppOpacity.x60),
          ),
        ),
      ],
    );
  }
}
