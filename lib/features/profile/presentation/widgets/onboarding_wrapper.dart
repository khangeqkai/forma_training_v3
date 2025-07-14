import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/config/app_strings.dart';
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
  bool? _needsOnboarding;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Delay the check to the next frame to ensure context is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkOnboardingStatus();
    });
  }

  Future<void> _checkOnboardingStatus() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
    });

    // Get user from auth state only - no direct Supabase access
    final user = ref.read(currentUserProvider);
    
    if (user == null) {
      LoggerService.error('OnboardingWrapper: No current user found in auth state');
      if (mounted) {
        setState(() {
          _needsOnboarding = true;
          _isLoading = false;
        });
      }
      return;
    }

    LoggerService.info('OnboardingWrapper: Checking onboarding status for user ${user.id}');

    try {
      // Check if onboarding is complete without loading the full profile
      final isComplete = await ref
          .read(profileControllerProvider.notifier)
          .checkOnboardingComplete(user.id);
      
      LoggerService.info('OnboardingWrapper: Onboarding complete: $isComplete');
      
      // Only load profile if onboarding is complete
      if (isComplete) {
        await ref.read(profileControllerProvider.notifier).getProfile(user.id);
      } else {
        // Clear any error state for new users
        ref.read(profileControllerProvider.notifier).clearError();
      }
      
      if (mounted) {
        setState(() {
          _needsOnboarding = !isComplete;
          _isLoading = false;
        });
      }
    } catch (e) {
      LoggerService.error('OnboardingWrapper: Error checking onboarding status - $e');
      if (mounted) {
        setState(() {
          _needsOnboarding = true; // Default to showing onboarding on error
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch the profile state to determine navigation
    final profileState = ref.watch(profileControllerProvider);
    
    // Listen to profile changes
    ref.listen<ProfileState>(profileControllerProvider, (previous, next) {
      if (previous?.profile == null && next.profile != null && next.profile!.onboardComplete) {
        LoggerService.info('OnboardingWrapper: Profile created, navigating to main app');
        if (mounted) {
          setState(() {
            _needsOnboarding = false;
          });
        }
      }
    });

    // If we have a profile in state, use that to determine navigation
    if (profileState.profile != null) {
      LoggerService.info('OnboardingWrapper: Profile found in state, onboardComplete: ${profileState.profile!.onboardComplete}');
      return profileState.profile!.onboardComplete 
          ? const MainNavigationPage() 
          : const OnboardingPage();
    }

    // If profile is still loading, show loading screen
    if (profileState.isLoading) {
      return _buildLoadingScreen(context);
    }

    // Always show loading screen if we're still checking
    if (_isLoading || _needsOnboarding == null) {
      return _buildLoadingScreen(context);
    }

    // Show appropriate screen based on onboarding status
    if (_needsOnboarding!) {
      return const OnboardingPage();
    }

    return const MainNavigationPage();
  }

  Widget _buildLoadingScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
            ),
            AppSizedBox.heightLg,
            Text(
              AppStrings.loading,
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