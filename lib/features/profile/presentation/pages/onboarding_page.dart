import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/config/app_strings.dart';
import '../../../../core/config/defaults.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../controllers/profile_controller.dart';
import '../widgets/onboarding_step_one_widget.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  
  // Form data
  String _fullName = '';
  DateTime? _dateOfBirth;
  Gender? _gender;
  double? _weight;
  double? _height;
  
  // Dual climbing grades
  String? _boulderingScale;
  String? _boulderingGrade;
  String? _sportClimbingScale;
  String? _sportClimbingGrade;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildStepOne(),
    );
  }

  Widget _buildStepOne() {
    final profileState = ref.watch(profileControllerProvider);
    
    return OnboardingStepOneWidget(
      initialFullName: _fullName.isNotEmpty ? _fullName : null,
      initialBirthDate: _dateOfBirth,
      initialGender: _gender,
      initialHeight: _height,
      initialWeight: _weight,
      isMetricUnits: profileState.isMetricUnits,
      // Climbing grades
      initialBoulderingScale: _boulderingScale,
      initialBoulderingGrade: _boulderingGrade,
      initialSportClimbingScale: _sportClimbingScale,
      initialSportClimbingGrade: _sportClimbingGrade,
      onContinue: _completeOnboarding, // Now complete directly instead of going to step 2
      onFullNameChanged: (name) => setState(() => _fullName = name),
      onBirthDateChanged: (date) => setState(() => _dateOfBirth = date),
      onGenderChanged: (gender) => setState(() => _gender = gender),
      onHeightChanged: (height) => setState(() => _height = height),
      onWeightChanged: (weight) => setState(() => _weight = weight),
      // Climbing grade callbacks
      onBoulderingScaleChanged: (scale) => setState(() => _boulderingScale = scale),
      onBoulderingGradeChanged: (grade) => setState(() => _boulderingGrade = grade),
      onSportClimbingScaleChanged: (scale) => setState(() => _sportClimbingScale = scale),
      onSportClimbingGradeChanged: (grade) => setState(() => _sportClimbingGrade = grade),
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

      final profileState = ref.read(profileControllerProvider);
      final isMetric = profileState.isMetricUnits;

      await ref.read(profileControllerProvider.notifier).createProfile(
        userId: user.id,
        name: _fullName,
        dateOfBirth: _dateOfBirth!,
        gender: _gender ?? const Gender.male(),
        weight: _weight ?? AppDefaults.weightKg,
        height: _height ?? AppDefaults.heightCm,
        isWeightMetric: isMetric,
        isHeightMetric: isMetric,
        // Dual climbing grades
        boulderingScale: _boulderingScale,
        boulderingGrade: _boulderingGrade,
        sportClimbingScale: _sportClimbingScale,
        sportClimbingGrade: _sportClimbingGrade,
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