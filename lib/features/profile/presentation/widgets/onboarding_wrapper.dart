import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/logger_service.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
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
    // Check onboarding status immediately
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
    });

    // Wait for auth state to be ready and get user from Supabase directly
    var user = ref.read(currentUserProvider);
    
    // If no user in auth state, try to get from Supabase session
    if (user == null) {
      LoggerService.info('OnboardingWrapper: No user in auth state, checking Supabase session');
      
      // Check Supabase session directly
      final supabaseUser = Supabase.instance.client.auth.currentUser;
      if (supabaseUser != null) {
        LoggerService.info('OnboardingWrapper: Found Supabase user, restoring auth state');
        
        // Use a completer to wait for the state update
        final completer = Completer<void>();
        
        // Restore the user in auth controller after the current frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(authControllerProvider.notifier).restoreAuthenticatedUser(supabaseUser);
          completer.complete();
        });
        
        // Wait for the state to be restored
        await completer.future;
        
        // Add a small delay to ensure state propagation
        await Future.delayed(const Duration(milliseconds: 10));
        user = ref.read(currentUserProvider);
      }
    }
    
    if (user == null) {
      LoggerService.error('OnboardingWrapper: No current user found even after checking Supabase session');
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
      final isComplete = await ref
          .read(profileControllerProvider.notifier)
          .checkOnboardingComplete(user.id);
      
      LoggerService.info('OnboardingWrapper: Onboarding complete: $isComplete');
      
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