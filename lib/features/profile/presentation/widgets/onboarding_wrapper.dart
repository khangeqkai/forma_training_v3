import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failures.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../navigation/presentation/pages/main_navigation_page.dart';
import '../controllers/profile_controller.dart';
import '../profile_strings.dart';
import '../pages/onboarding_page.dart';
import '../../../../core/theme/app_theme.dart';

class OnboardingWrapper extends ConsumerStatefulWidget {
  const OnboardingWrapper({super.key});

  @override
  ConsumerState<OnboardingWrapper> createState() => _OnboardingWrapperState();
}

class _OnboardingWrapperState extends ConsumerState<OnboardingWrapper> {
  bool? _needsOnboarding;
  bool _isLoading = true;
  String? _statusError;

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
      _statusError = null;
    });

    // Get user from auth state only - no direct Supabase access
    final user = ref.read(currentUserProvider);

    if (user == null) {
      if (mounted) {
        setState(() {
          _needsOnboarding = true;
          _isLoading = false;
        });
      }
      return;
    }

    try {
      // Check if onboarding is complete without loading the full profile
      final isComplete = await ref
          .read(profileControllerProvider.notifier)
          .checkOnboardingComplete(user.id);

      // Only load profile if onboarding is complete
      if (isComplete) {
        await ref.read(profileControllerProvider.notifier).getProfile(user.id);

        // Onboarded, but the profile itself didn't load: don't open the app
        // without it. Show the failure with a retry instead.
        final profileState = ref.read(profileControllerProvider);
        if (profileState.profile == null) {
          if (mounted) {
            setState(() {
              _statusError = profileState.error ??
                  ProfileStrings.profileLoadFailed;
              _isLoading = false;
            });
          }
          return;
        }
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
      // The status is unknown: never guess. Sending an existing user through
      // onboarding again would fail on "profile already exists".
      if (mounted) {
        setState(() {
          _statusError = e is Failure
              ? e.message
              : ProfileStrings.profileCheckFailed;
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
      if (previous?.profile == null &&
          next.profile != null &&
          next.profile!.onboardComplete) {
        if (mounted) {
          setState(() {
            _needsOnboarding = false;
          });
        }
      }
    });

    // If we have a profile in state, use that to determine navigation
    if (profileState.profile != null) {
      return profileState.profile!.onboardComplete
          ? const MainNavigationPage()
          : const OnboardingPage();
    }

    // The onboarding form stays up while its profile is saved, so a failed
    // save can show its error and keep what was typed
    if (_needsOnboarding == true) {
      return const OnboardingPage();
    }

    // If profile is still loading, show loading screen
    if (profileState.isLoading) {
      return _buildLoadingScreen(context);
    }

    if (_isLoading) {
      return _buildLoadingScreen(context);
    }

    if (_statusError != null) {
      return _buildStatusErrorScreen(context, _statusError!);
    }

    // Always show loading screen if we're still checking
    if (_needsOnboarding == null) {
      return _buildLoadingScreen(context);
    }

    // Show appropriate screen based on onboarding status
    if (_needsOnboarding!) {
      return const OnboardingPage();
    }

    return const MainNavigationPage();
  }

  Widget _buildStatusErrorScreen(BuildContext context, String message) {
    return _gradientPage(SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageContent,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off,
                  color: AppColors.textSecondary,
                  size: AppIconSizes.xxxl,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: _checkOnboardingStatus,
                  icon: const Icon(Icons.refresh),
                  label: const Text(AppStrings.retry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Nothing sits behind these screens, so they paint the app gradient.
  Widget _gradientPage(Widget body) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SizedBox.expand(child: body),
      ),
    );
  }

  Widget _buildLoadingScreen(BuildContext context) {
    return _gradientPage(Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppStrings.loading,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
