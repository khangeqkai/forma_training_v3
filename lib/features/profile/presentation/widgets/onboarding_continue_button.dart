import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../controllers/onboarding_controller.dart';

/// Continue button for onboarding step one. Positioned to match the main
/// navigation bar exactly, and enabled only once the form is valid.
class OnboardingContinueButton extends ConsumerWidget {
  final VoidCallback? onContinue;

  const OnboardingContinueButton({super.key, this.onContinue});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final isValid = ref.watch(onboardingControllerProvider).isFormValid;

    // Use responsive design system
    final isSmallScreen = ResponsiveUtils.isSmallMobile(context);
    final centerHeight = isSmallScreen
        ? AppSpacing.navButtonHeightSmall
        : AppSpacing.navButtonHeightStandard;
    final preferredWidth = isSmallScreen
        ? AppSpacing.navCenterWidthSmall
        : AppSpacing.navCenterWidthStandard;
    final sideSpacing =
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd);
    final buttonSpacing = isSmallScreen
        ? AppSpacing.navigationButtonSpacing
        : AppSpacing.buttonSpace;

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
                      : colorScheme.surface.withValues(alpha: 0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(35),
                  ),
                  shadows: isValid
                      ? [
                          BoxShadow(
                            color: colorScheme.shadow.withValues(alpha: 0.1),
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
                    borderRadius: BorderRadius.circular(35),
                    child: Center(
                      child: Text(
                        'continue',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: isValid
                                      ? colorScheme.onSurface
                                      : colorScheme.onSurface
                                          .withValues(alpha: 0.5),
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
