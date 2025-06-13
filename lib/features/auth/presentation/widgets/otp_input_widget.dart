import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../controllers/auth_controller.dart';
import 'otp_field.dart';
import 'otp_resend_section.dart';
import 'otp_navigation_section.dart';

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
  final List<String> _previousValues = List.generate(6, (index) => '');
  
  Timer? _autoVerifyTimer;
  bool _isVerifying = false;
  
  @override
  void initState() {
    super.initState();
    // Auto-focus the first field when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes[0].requestFocus();
      }
    });
  }
  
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
        _buildEmailInfo(context, authState),
        const SizedBox(height: 32),
        _buildOtpFields(),
        const SizedBox(height: 16),
        _buildNavigationSection(),
        const SizedBox(height: 16),
        _buildVerifyButton(context, authState),
        const SizedBox(height: 24),
        _buildResendSection(),
      ],
    );
  }
  
  Widget _buildEmailInfo(BuildContext context, authState) {
    return Column(
      children: [
        Text(
          'Enter the code sent to',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          authState.email ?? '',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.primary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  
  Widget _buildOtpFields() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(6, (index) => _buildOtpField(index)),
      ),
    );
  }
  
  Widget _buildOtpField(int index) {
    return OtpField(
      controller: _controllers[index],
      focusNode: _focusNodes[index],
      index: index,
      onChanged: _handleOtpInput,
      onBackspace: _handleBackspace,
      onTap: () => _handleFieldTap(index),
      onEditingComplete: () => _handleEditingComplete(index),
    );
  }
  
  Widget _buildNavigationSection() {
    final showClearButton = _controllers.any((controller) => controller.text.isNotEmpty);
    
    return OtpNavigationSection(
      onBackToEmail: _handleBackToEmail,
      onClearOtp: _clearOtpInputs,
      showClearButton: showClearButton,
    );
  }
  
  Widget _buildVerifyButton(BuildContext context, authState) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: authState.isLoading ? null : _handleVerifyOtp,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: authState.isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              )
            : const Text(
                'Verify',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
  
  Widget _buildResendSection() {
    return OtpResendSection(
      onResend: _handleResendOtp,
    );
  }
  
  // Event Handlers
  void _handleOtpInput(int index, String value) {
    final previousValue = _previousValues[index];
    
    if (value.isNotEmpty && previousValue.isEmpty) {
      // New value entered
      _previousValues[index] = value;
      HapticFeedback.vibrate();
      
      // Move to next field
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        // All fields filled, dismiss keyboard and auto-verify
        FocusScope.of(context).unfocus();
        HapticFeedback.heavyImpact();
      }
    } else if (value.isEmpty && previousValue.isNotEmpty) {
      // Backspace detected - current field was cleared
      _previousValues[index] = '';
      HapticFeedback.selectionClick();
    } else if (value.isNotEmpty && previousValue.isNotEmpty) {
      // Value replaced
      _previousValues[index] = value;
      HapticFeedback.vibrate();
    }
    
    // Rebuild to show/hide clear button
    setState(() {});
    
    // Auto-verify with debounce if all fields are filled
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length == 6 && !_isVerifying) {
      _scheduleAutoVerify();
    }
  }
  
  void _handleBackspace(int index) {
    if (index > 0) {
      _focusNodes[index - 1].requestFocus();
      _controllers[index - 1].clear();
      _previousValues[index - 1] = '';
      HapticFeedback.selectionClick();
      setState(() {});
    }
  }
  
  void _handleFieldTap(int index) {
    // Select all text when tapped for easy editing
    if (_controllers[index].text.isNotEmpty) {
      _controllers[index].selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controllers[index].text.length,
      );
    }
  }
  
  void _handleEditingComplete(int index) {
    // Move to next field when done editing
    if (index < 5 && _controllers[index].text.isNotEmpty) {
      _focusNodes[index + 1].requestFocus();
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
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length == 6) {
      _performVerification(otp);
    } else {
      // Re-focus on first empty field if OTP is incomplete
      for (int i = 0; i < 6; i++) {
        if (_controllers[i].text.isEmpty) {
          _focusNodes[i].requestFocus();
          break;
        }
      }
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
    FocusScope.of(context).unfocus();
    
    final email = ref.read(authControllerProvider).email!;
    ref.read(authControllerProvider.notifier).sendOtp(email);
    
    // Clear existing OTP inputs and focus first field
    _clearOtpInputs();
    
    // Small delay to ensure keyboard is dismissed before focusing
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _focusNodes[0].requestFocus();
      }
    });
  }
  
  void _handleBackToEmail() {
    LoggerService.info('OtpInputWidget: Back to email button pressed');
    FocusScope.of(context).unfocus();
    
    ref.read(authControllerProvider.notifier).resetToEmailInput();
    _clearOtpInputs();
  }
  
  void _clearOtpInputs() {
    LoggerService.info('OtpInputWidget: Clear OTP inputs');
    
    // Clear all controllers
    for (int i = 0; i < _controllers.length; i++) {
      _controllers[i].clear();
      _previousValues[i] = '';
    }
    
    // Focus first field
    _focusNodes[0].requestFocus();
    
    // Cancel any pending auto-verification
    _autoVerifyTimer?.cancel();
    _isVerifying = false;
    
    // Rebuild to hide clear button
    setState(() {});
  }
}