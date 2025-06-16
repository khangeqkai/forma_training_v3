import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../navigation/presentation/pages/main_navigation_page.dart';
import '../controllers/profile_controller.dart';
import '../pages/onboarding_page.dart';

class OnboardingWrapper extends ConsumerStatefulWidget {
  const OnboardingWrapper({super.key});

  @override
  ConsumerState<OnboardingWrapper> createState() => _OnboardingWrapperState();
}

class _OnboardingWrapperState extends ConsumerState<OnboardingWrapper> {
  bool _isCheckingOnboarding = true;
  bool _needsOnboarding = false;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    final user = ref.read(currentUserProvider);
    
    if (user == null) {
      LoggerService.error('OnboardingWrapper: No current user found');
      setState(() {
        _isCheckingOnboarding = false;
        _needsOnboarding = true;
      });
      return;
    }

    LoggerService.info('OnboardingWrapper: Checking onboarding status for user ${user.id}');

    try {
      final isComplete = await ref
          .read(profileControllerProvider.notifier)
          .checkOnboardingComplete(user.id);
      
      LoggerService.info('OnboardingWrapper: Onboarding complete: $isComplete');
      
      setState(() {
        _isCheckingOnboarding = false;
        _needsOnboarding = !isComplete;
      });
    } catch (e) {
      LoggerService.error('OnboardingWrapper: Error checking onboarding status - $e');
      setState(() {
        _isCheckingOnboarding = false;
        _needsOnboarding = true; // Default to showing onboarding on error
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to profile changes to detect when onboarding is complete
    ref.listen<ProfileState>(profileControllerProvider, (previous, next) {
      if (previous?.profile == null && next.profile != null && next.profile!.onboardComplete) {
        LoggerService.info('OnboardingWrapper: Profile created, navigating to main app');
        setState(() {
          _needsOnboarding = false;
        });
      }
    });

    if (_isCheckingOnboarding) {
      return _buildLoadingScreen();
    }

    if (_needsOnboarding) {
      return const OnboardingPage();
    }

    return const MainNavigationPage();
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Setting up your experience...',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}