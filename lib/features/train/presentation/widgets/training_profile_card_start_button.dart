import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../training_session_strings.dart';

/// The "Start Training" button of an expanded profile card, with a warning
/// above it when the profile's device is missing. While [isStarting] it shows
/// a spinner and takes no taps.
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
    final colorScheme = Theme.of(context).colorScheme;
    final isEnabled = onTap != null && !isOrphaned;
    final iconSize =
        ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md);
    final radius = BorderRadius.circular(
      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.xl),
    );

    return Column(
      children: [
        // Show device missing warning if profile is orphaned
        if (isOrphaned) ...[
          _DeviceMissingWarning(),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        ],

        Container(
          width: double.infinity,
          height: ResponsiveUtils.isSmallMobile(context)
              ? AppComponentHeights.buttonMedium
              : AppComponentHeights.buttonLarge,
          decoration: BoxDecoration(
            gradient: isEnabled
                ? LinearGradient(
                    colors: [
                      AppColors.accent.withValues(alpha: AppOpacity.x80),
                      AppColors.accent.withValues(alpha: AppOpacity.x60),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [
                      colorScheme.outline.withValues(alpha: AppOpacity.x30),
                      colorScheme.outline.withValues(alpha: AppOpacity.x20),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: radius,
            boxShadow: isEnabled
                ? [
                    BoxShadow(
                      color:
                          colorScheme.primary.withValues(alpha: AppOpacity.x10),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isEnabled && !isStarting
                  ? () {
                      onTap?.call();
                    }
                  : null,
              onTapDown: isEnabled ? (_) {} : null, // Prevent event bubbling
              borderRadius: radius,
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isStarting)
                      SizedBox.square(
                        dimension: iconSize,
                        child: CircularProgressIndicator(
                          strokeWidth: AppBorderWidth.thick,
                          color: colorScheme.primary,
                        ),
                      )
                    else
                      Icon(
                        isOrphaned
                            ? Icons.warning_rounded
                            : Icons.flash_on_rounded,
                        color: isEnabled
                            ? colorScheme.primary
                            : colorScheme.outline,
                        size: iconSize,
                      ),
                    SizedBox(
                        width: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.sm)),
                    Text(
                      isOrphaned
                          ? TrainingSessionStrings.selectDevice
                          : isStarting
                              ? TrainingSessionStrings.startingTraining
                              : TrainingSessionStrings.startTraining,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: isEnabled
                                ? colorScheme.primary
                                : colorScheme.outline,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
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
