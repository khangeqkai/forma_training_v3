import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/onboarding_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../profile_strings.dart';

/// Continue button for onboarding step one. Positioned to match the main
/// navigation bar exactly, and enabled only once the form is valid.
class OnboardingContinueButton extends ConsumerWidget {
  final VoidCallback? onContinue;

  /// The profile is being saved: the button is disabled and shows progress.
  final bool isSubmitting;

  const OnboardingContinueButton({
    super.key,
    this.onContinue,
    this.isSubmitting = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final isValid =
        ref.watch(onboardingControllerProvider).isFormValid && !isSubmitting;

    // Use responsive design system
    final geometry = BottomBarGeometry.of(context);
    final centerHeight = geometry.buttonSize;
    final preferredWidth = geometry.centerWidth;
    final sideSpacing =
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);
    final buttonSpacing = geometry.centerInset;

    // Match main navigation positioning exactly
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return Container(
      height: centerHeight + AppSpacing.xl, // Extra height for bottom margin
      margin: EdgeInsets.only(
        left: sideSpacing,
        right: sideSpacing,
        bottom:
            bottomPadding + AppSpacing.sm, // Match main navigation positioning
      ),
      child: Stack(
        children: [
          // Position the button exactly like the middle bar in navigation
          Positioned(
            left: buttonSpacing,
            right: buttonSpacing,
            bottom: 0, // Match exact navigation bar positioning
            height: centerHeight,
            child: Center(
              child: SizedBox(
                width: preferredWidth,
                height: centerHeight,
                child: FilledButton(
                  onPressed: isValid ? onContinue : null,
                  child: isSubmitting
                      ? SizedBox.square(
                          dimension: AppIconSizes.md,
                          child: CircularProgressIndicator(
                            strokeWidth: AppBorderWidth.thick,
                            color: colorScheme.onPrimary,
                          ),
                        )
                      : const Text(ProfileStrings.continueButton),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
