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
      if (next.error != null) {
        LoggerService.warning('AuthPage: Showing error to user - ${next.error}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!)),
        );
      }
    });
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildCurrentStep(authState.currentStep),
      ),
    );
  }
  
  Widget _buildCurrentStep(AuthStep step) {
    LoggerService.debug('AuthPage: Showing step - $step');
    switch (step) {
      case AuthStep.emailInput:
        return const EmailInputWidget();
      case AuthStep.otpVerification:
        return const OtpInputWidget();
      case AuthStep.authenticated:
        return const Center(child: Text('Authentication successful!'));
    }
  }
}