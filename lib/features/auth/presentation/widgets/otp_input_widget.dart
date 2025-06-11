import 'package:flutter/material.dart';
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
  
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    
    return Column(
      children: [
        Text('Enter the code sent to ${authState.email}'),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(6, (index) => _buildOtpField(index)),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: authState.isLoading ? null : _handleVerifyOtp,
          child: authState.isLoading
              ? const CircularProgressIndicator()
              : const Text('Verify'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: authState.canResendOtp ? _handleResendOtp : null,
          child: Text(
            authState.canResendOtp
                ? 'Resend Code'
                : 'Resend in ${authState.otpCountdown}s',
          ),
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
        decoration: const InputDecoration(
          counterText: '',
          border: OutlineInputBorder(),
        ),
        onChanged: (value) => _handleOtpInput(index, value),
      ),
    );
  }
  
  void _handleOtpInput(int index, String value) {
    LoggerService.debug('OtpInputWidget: Digit entered at position $index');
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }
  
  void _handleVerifyOtp() {
    LoggerService.info('OtpInputWidget: Verify OTP button pressed');
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length == 6) {
      ref.read(authControllerProvider.notifier).verifyOtp(otp);
    }
  }
  
  void _handleResendOtp() {
    LoggerService.info('OtpInputWidget: Resend OTP button pressed');
    final email = ref.read(authControllerProvider).email!;
    ref.read(authControllerProvider.notifier).sendOtp(email);
  }
}