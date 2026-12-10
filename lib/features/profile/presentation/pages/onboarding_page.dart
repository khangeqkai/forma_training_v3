import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/profile_controller.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/onboarding_step_one_widget.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  /// Local, so the page (and the form) stays on screen while saving
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: OnboardingStepOneWidget(
        onContinue: _completeOnboarding,
        isSubmitting: _submitting,
      ),
    );
  }

  Future<void> _completeOnboarding() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        if (mounted) {
          SnackBarService.showError(
            context,
            AppStrings.onboardingError,
          );
        }
        return;
      }

      final onboardingState = ref.read(onboardingControllerProvider);

      await ref.read(profileControllerProvider.notifier).createProfile(
            userId: user.id,
            name: onboardingState.fullName,
            username: onboardingState.username,
            dateOfBirth: onboardingState.birthDate!,
            // Non-null guaranteed: form validation requires a gender
            gender: onboardingState.gender!,
            // Non-null guaranteed: the Complete button is gated by form
            // validation that requires height and weight. No fabricated default.
            weight: onboardingState.weight!,
            height: onboardingState.height!,
            // The onboarding pickers are in kg and cm, whatever display
            // unit is stored from an earlier account on this device
            isWeightMetric: true,
            isHeightMetric: true,
            // Dual climbing grades
            boulderingScale: onboardingState.boulderingScale,
            boulderingGrade: onboardingState.boulderingGrade,
            sportClimbingScale: onboardingState.sportClimbingScale,
            sportClimbingGrade: onboardingState.sportClimbingGrade,
          );

      // Check if profile creation was successful by looking at the profile state
      final finalProfileState = ref.read(profileControllerProvider);
      if (finalProfileState.error != null) {
        if (mounted) {
          SnackBarService.showError(
            context,
            finalProfileState.error!,
          );
        }
        return;
      }
    } catch (e) {
      if (mounted) {
        SnackBarService.showError(
          context,
          AppStrings.onboardingError,
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
