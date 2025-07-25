import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    _configureSystemUI();
  }

  void _configureSystemUI() {
    // Configure system UI to match the onboarding gradient theme
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final colorScheme = Theme.of(context).colorScheme;
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light, // White icons on gradient
            systemNavigationBarColor: colorScheme.secondary, // Match gradient end
            systemNavigationBarIconBrightness: Brightness.light, // White nav icons
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _restoreSystemUI();
    super.dispose();
  }

  void _restoreSystemUI() {
    // Restore system UI to default for the main app
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent, // Let main app handle this
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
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
    print('🐛 [ONBOARDING] _completeOnboarding called');
    try {
      final user = ref.read(currentUserProvider);
      print('🐛 [ONBOARDING] Current user: ${user?.id}');
      if (user == null) {
        print('🐛 [ONBOARDING] No current user found');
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

      // Debug logging to track username
      print('🐛 [DEBUG] Onboarding username: "${onboardingState.username}"');
      print('🐛 [DEBUG] Username length: ${onboardingState.username.length}');

      print('🐛 [ONBOARDING] Calling createProfile...');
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
      print('🐛 [ONBOARDING] createProfile completed');
      
      // Check if profile creation was successful by looking at the profile state
      final finalProfileState = ref.read(profileControllerProvider);
      if (finalProfileState.error != null) {
        print('🐛 [ONBOARDING] Profile error detected: ${finalProfileState.error}');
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
      
      print('🐛 [ONBOARDING] Profile creation successful, should navigate now');
    } catch (e) {
      print('🐛 [ONBOARDING] Exception caught: $e');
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
