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
              child: Container(
                width: preferredWidth,
                height: centerHeight,
                decoration: ShapeDecoration(
                  color: isValid
                      ? colorScheme.surface
                      : colorScheme.surface.withValues(alpha: AppOpacity.x30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppBorderRadius.full),
                  ),
                  shadows: isValid
                      ? [
                          BoxShadow(
                            color: colorScheme.shadow.withValues(alpha: AppOpacity.x10),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                            spreadRadius: 0,
                          ),
                        ]
                      : [],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isValid ? () => onContinue?.call() : null,
                    borderRadius: BorderRadius.circular(AppBorderRadius.full),
                    child: Center(
                      child: isSubmitting
                          ? SizedBox.square(
                              dimension: AppIconSizes.md,
                              child: CircularProgressIndicator(
                                strokeWidth: AppBorderWidth.thick,
                                color: colorScheme.onSurface,
                              ),
                            )
                          : Text(
                        ProfileStrings.continueButton,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: isValid
                                      ? colorScheme.onSurface
                                      : colorScheme.onSurface
                                          .withValues(alpha: AppOpacity.x50),
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
