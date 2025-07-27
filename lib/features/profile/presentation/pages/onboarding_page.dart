import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/app_strings.dart';
import '../../../../core/config/defaults.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../controllers/profile_controller.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/onboarding_step_one_widget.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: OnboardingStepOneWidget(
        onContinue: _completeOnboarding,
      ),
    );
  }

  Future<void> _completeOnboarding() async {
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(AppStrings.onboardingError),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        return;
      }

      final onboardingState = ref.read(onboardingControllerProvider);
      final profileState = ref.read(profileControllerProvider);
      final isMetric = profileState.isMetricUnits;

      await ref.read(profileControllerProvider.notifier).createProfile(
            userId: user.id,
            name: onboardingState.fullName,
            username: onboardingState.username,
            dateOfBirth: onboardingState.birthDate!,
            gender: onboardingState.gender ?? const Gender.male(),
            weight: onboardingState.weight ?? AppDefaults.weightKg,
            height: onboardingState.height ?? AppDefaults.heightCm,
            isWeightMetric: isMetric,
            isHeightMetric: isMetric,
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(finalProfileState.error!),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        return;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(AppStrings.onboardingError),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}
