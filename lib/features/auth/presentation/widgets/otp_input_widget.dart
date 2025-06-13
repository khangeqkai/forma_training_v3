import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../controllers/auth_controller.dart';

class OtpInputWidget extends ConsumerStatefulWidget {
  const OtpInputWidget({super.key});
  
  @override
  ConsumerState<OtpInputWidget> createState() => _OtpInputWidgetState();
}

class _OtpInputWidgetState extends ConsumerState<OtpInputWidget> {
  final List<TextEditingController> _controllers = 
      List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = 
      List.generate(6, (index) => FocusNode());
  
  Timer? _autoVerifyTimer;
  bool _isVerifying = false;
  
  @override
  void dispose() {
    _autoVerifyTimer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    
    return Column(
      children: [
        Text(
          'Enter the code sent to ${authState.email}',
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(6, (index) => _buildOtpField(index)),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: authState.isLoading ? null : _handleVerifyOtp,
            child: authState.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Verify'),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: authState.canResendOtp ? _handleResendOtp : null,
          child: Text(
            authState.canResendOtp
                ? 'Resend Code'
                : 'Resend in ${authState.otpCountdown}s',
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: authState.isLoading ? null : _handleBackToEmail,
          child: const Text('Change Email'),
        ),
      ],
    );
  }
  
  Widget _buildOtpField(int index) {
    return SizedBox(
      width: 50,
      child: TextFormField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: const InputDecoration(
          counterText: '',
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(vertical: 16),
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (value) => _handleOtpInput(index, value),
      ),
    );
  }
  
  void _handleOtpInput(int index, String value) {
    // Reduced debug logging to prevent log spam
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    
    // Auto-verify with debounce if all fields are filled
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length == 6 && !_isVerifying) {
      _scheduleAutoVerify();
    }
  }
  
  void _scheduleAutoVerify() {
    // Cancel any existing timer
    _autoVerifyTimer?.cancel();
    
    // Schedule auto-verification with a short delay to prevent multiple calls
    _autoVerifyTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted && !_isVerifying) {
        final otp = _controllers.map((c) => c.text).join();
        if (otp.length == 6) {
          LoggerService.info('OtpInputWidget: Auto-verifying OTP');
          _performVerification(otp);
        }
      }
    });
  }
  
  void _handleVerifyOtp() {
    LoggerService.info('OtpInputWidget: Verify OTP button pressed');
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length == 6) {
      _performVerification(otp);
    } else {
      // Remove this SnackBar to prevent conflicts with main error handling
      // Let the main validation handle incomplete OTP
      // OTP incomplete - no action needed
    }
  }
  
  void _performVerification(String otp) {
    if (_isVerifying) {
      LoggerService.debug('OtpInputWidget: Verification already in progress, skipping');
      return;
    }
    
    _isVerifying = true;
    ref.read(authControllerProvider.notifier).verifyOtp(otp).then((_) {
      if (mounted) {
        _isVerifying = false;
      }
    }).catchError((error) {
      if (mounted) {
        _isVerifying = false;
      }
    });
  }
  
  void _handleResendOtp() {
    LoggerService.info('OtpInputWidget: Resend OTP button pressed');
    final email = ref.read(authControllerProvider).email!;
    ref.read(authControllerProvider.notifier).sendOtp(email);
    
    // Clear existing OTP inputs
    for (var controller in _controllers) {
      controller.clear();
    }
    _focusNodes[0].requestFocus();
  }
  
  void _handleBackToEmail() {
    LoggerService.info('OtpInputWidget: Back to email button pressed');
    ref.read(authControllerProvider.notifier).resetToEmailInput();
    
    // Clear OTP inputs
    for (var controller in _controllers) {
      controller.clear();
    }
  }
}