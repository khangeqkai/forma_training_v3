import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../controllers/auth_controller.dart';

class EmailInputWidget extends ConsumerStatefulWidget {
  const EmailInputWidget({super.key});
  
  @override
  ConsumerState<EmailInputWidget> createState() => _EmailInputWidgetState();
}

class _EmailInputWidgetState extends ConsumerState<EmailInputWidget> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'Enter your email address',
            ),
            validator: _validateEmail,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: authState.isLoading ? null : _handleSendOtp,
            child: authState.isLoading
                ? const CircularProgressIndicator()
                : const Text('Send Code'),
          ),
        ],
      ),
    );
  }
  
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!value.contains('@')) {
      return 'Please enter a valid email';
    }
    return null;
  }
  
  void _handleSendOtp() {
    LoggerService.info('EmailInputWidget: Send OTP button pressed');
    if (_formKey.currentState!.validate()) {
      ref.read(authControllerProvider.notifier).sendOtp(_emailController.text);
    }
  }
}