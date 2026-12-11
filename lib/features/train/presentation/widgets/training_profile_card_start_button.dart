import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../train_strings.dart';
import '../training_session_strings.dart';

/// The "Start" button of an expanded profile card, with a warning above it
/// when the profile's device is missing. While [isStarting] it shows a
/// spinner and takes no taps.
class TrainingProfileCardStartButton extends StatelessWidget {
  /// The profile's device no longer exists; starting is blocked.
  final bool isOrphaned;

  /// Start was tapped and the workout is getting ready.
  final bool isStarting;
  final VoidCallback? onTap;

  const TrainingProfileCardStartButton({
    super.key,
    required this.isOrphaned,
    required this.onTap,
    this.isStarting = false,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null && !isOrphaned && !isStarting;

    return Column(
      children: [
        if (isOrphaned) ...[
          _DeviceMissingWarning(),
          AppSizedBox.heightSm,
        ],
        SizedBox(
          width: double.infinity,
          height: AppComponentHeights.buttonMedium,
          child: FilledButton.icon(
            onPressed: isEnabled ? onTap : null,
            icon: isStarting
                ? const _StartSpinner()
                : Icon(isOrphaned ? Icons.warning_rounded : Icons.play_arrow),
            label: Text(
              isOrphaned
                  ? TrainingSessionStrings.selectDevice
                  : isStarting
                      ? TrainingSessionStrings.startingTraining
                      : TrainStrings.startShort,
            ),
          ),
        ),
      ],
    );
  }
}

/// The round white play button at the right edge of a collapsed profile card.
/// Starts the workout exactly like the expanded card's Start button; while
/// [isStarting] it shows a spinner and takes no taps.
class TrainingProfileCardPlayButton extends StatelessWidget {
  final String name;
  final bool isOrphaned;
  final bool isStarting;
  final VoidCallback? onTap;

  const TrainingProfileCardPlayButton({
    super.key,
    required this.name,
    required this.isOrphaned,
    required this.onTap,
    this.isStarting = false,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null && !isOrphaned && !isStarting;

    return IconButton.filled(
      tooltip: TrainStrings.startWorkoutNamed(name),
      onPressed: isEnabled ? onTap : null,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(AppComponentHeights.buttonMedium),
      ),
      icon: isStarting ? const _StartSpinner() : const Icon(Icons.play_arrow),
    );
  }
}

class _StartSpinner extends StatelessWidget {
  const _StartSpinner();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppIconSizes.md,
      child: CircularProgressIndicator(
        strokeWidth: AppBorderWidth.thick,
        color: Theme.of(context).colorScheme.onPrimary,
      ),
    );
  }
}

/// Banner shown when the profile's device is missing.
class _DeviceMissingWarning extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer.withValues(alpha: AppOpacity.x80),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
        ),
        border: Border.all(
          color: colorScheme.error.withValues(alpha: AppOpacity.x30),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_rounded,
            color: colorScheme.onErrorContainer,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
          ),
          SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Expanded(
            child: Text(
              TrainingSessionStrings.deviceMissingWarning,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onErrorContainer,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
