import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/durations.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/auth_state.dart';
import '../controllers/auth_controller.dart';
import '../widgets/email_input_widget.dart';
import '../widgets/otp_input_widget.dart';

class AuthPage extends ConsumerWidget {
  const AuthPage({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    
    ref.listen(authControllerProvider, (previous, next) {
      // Only show error if it's new and different from previous
      if (next.error != null && 
          context.mounted && 
          (previous?.error != next.error)) {
        LoggerService.warning('AuthPage: Showing error to user - ${next.error}');
        
        // Clear any existing SnackBars first
        ScaffoldMessenger.of(context).clearSnackBars();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: AppDurations.notification,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            action: SnackBarAction(
              label: AppStrings.dismiss,
              textColor: Theme.of(context).colorScheme.onError,
              onPressed: () {
                if (context.mounted) {
                  ref.read(authControllerProvider.notifier).clearError();
                  ScaffoldMessenger.of(context).clearSnackBars();
                }
              },
            ),
          ),
        );
      }
    });
    
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && context.mounted) {
          if (authState.currentStep == AuthStep.otpVerification) {
            ref.read(authControllerProvider.notifier).resetToEmailInput();
          } else {
            // On email input step, do nothing - prevent app from minimizing
            LoggerService.info('AuthPage: Back button pressed on email input - ignoring to prevent app minimize');
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_getTitle(authState.currentStep)),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          leading: authState.currentStep == AuthStep.otpVerification
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    if (context.mounted) {
                      ref.read(authControllerProvider.notifier).resetToEmailInput();
                    }
                  },
                )
              : null,
          automaticallyImplyLeading: false,
        ),
        body: Padding(
          padding: AppEdgeInsets.lg,
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _getIcon(authState.currentStep),
                    size: AppIconSizes.massive,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  AppSizedBox.heightXl,
                  Text(
                    _getDescription(authState.currentStep),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  AppSizedBox.heightXl,
                  _buildCurrentStep(authState.currentStep),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildCurrentStep(AuthStep step) {
    // Removed excessive debug logging that was triggering every rebuild
    switch (step) {
      case AuthStep.emailInput:
        return const EmailInputWidget();
      case AuthStep.otpVerification:
        return const OtpInputWidget();
      case AuthStep.authenticated:
        return Builder(
          builder: (context) => Column(
            children: [
              Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
                size: AppIconSizes.huge,
              ),
              AppSizedBox.heightMd,
              Text(
                AppStrings.authenticationSuccessful,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
    }
  }
  
  String _getTitle(AuthStep step) {
    switch (step) {
      case AuthStep.emailInput:
        return AppStrings.signIn;
      case AuthStep.otpVerification:
        return AppStrings.verifyCode;
      case AuthStep.authenticated:
        return AppStrings.welcome;
    }
  }
  
  IconData _getIcon(AuthStep step) {
    switch (step) {
      case AuthStep.emailInput:
        return Icons.email_outlined;
      case AuthStep.otpVerification:
        return Icons.security_outlined;
      case AuthStep.authenticated:
        return Icons.check_circle_outlined;
    }
  }
  
  String _getDescription(AuthStep step) {
    switch (step) {
      case AuthStep.emailInput:
        return AppStrings.enterEmailToGetStarted;
      case AuthStep.otpVerification:
        return AppStrings.weSentYouCode;
      case AuthStep.authenticated:
        return AppStrings.youAreNowSignedIn;
    }
  }
}