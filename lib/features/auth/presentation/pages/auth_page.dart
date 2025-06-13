import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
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
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Dismiss',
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
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _getIcon(authState.currentStep),
                    size: 80,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    _getDescription(authState.currentStep),
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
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
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'Authentication successful!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        );
    }
  }
  
  String _getTitle(AuthStep step) {
    switch (step) {
      case AuthStep.emailInput:
        return 'Sign In';
      case AuthStep.otpVerification:
        return 'Verify Code';
      case AuthStep.authenticated:
        return 'Welcome';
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
        return 'Enter your email address to get started';
      case AuthStep.otpVerification:
        return 'We sent you a 6-digit code';
      case AuthStep.authenticated:
        return 'You are now signed in';
    }
  }
}