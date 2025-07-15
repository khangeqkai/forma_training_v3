import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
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
  Widget build(BuildContext context) {
    return Scaffold(
      body: OnboardingStepOneWidget(
        onContinue: _completeOnboarding,
      ),
    );
  }


  Future<void> _completeOnboarding() async {
    LoggerService.info('OnboardingPage: Completing onboarding process');
    
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        LoggerService.error('OnboardingPage: No current user found');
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
      
      LoggerService.info('OnboardingPage: Profile created successfully');
    } catch (e) {
      LoggerService.error('OnboardingPage: Failed to complete onboarding - $e');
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