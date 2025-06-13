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
        Text(
          'Enter the code sent to',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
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
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (index) => _buildOtpField(index)),
          ),
        ),
        const SizedBox(height: 16),
        // Clear OTP button - only show if there's any input
        if (_controllers.any((controller) => controller.text.isNotEmpty))
          TextButton.icon(
            onPressed: _clearOtpInputs,
            icon: Icon(
              Icons.clear_all,
              size: 16,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
            label: Text(
              'Clear',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        const SizedBox(height: 16),
        SizedBox(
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
                : Text(
                    'Verify',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: authState.canResendOtp 
                ? Theme.of(context).colorScheme.surfaceContainer
                : Theme.of(context).colorScheme.surfaceContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                authState.canResendOtp ? Icons.refresh : Icons.timer,
                size: 18,
                color: authState.canResendOtp 
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: authState.canResendOtp ? _handleResendOtp : null,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  authState.canResendOtp
                      ? 'Resend Code'
                      : 'Resend in ${authState.otpCountdown}s',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: authState.canResendOtp 
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: authState.isLoading ? null : _handleBackToEmail,
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_back, size: 16),
              const SizedBox(width: 4),
              const Text('Change Email'),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildOtpField(int index) {
    final authState = ref.watch(authControllerProvider);
    final hasFocus = _focusNodes[index].hasFocus;
    final hasValue = _controllers[index].text.isNotEmpty;
    
    return Expanded(
      child: Container(
        height: 60,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        child: Focus(
          onKeyEvent: (FocusNode node, KeyEvent event) {
            if (event is KeyDownEvent && 
                event.logicalKey == LogicalKeyboardKey.backspace) {
              return _handleBackspaceKey(index);
            }
            return KeyEventResult.ignored;
          },
          child: TextFormField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
        maxLength: 1,
        enabled: !authState.isLoading,
        style: TextStyle(
          fontSize: 20, 
          fontWeight: FontWeight.bold,
          color: authState.isLoading 
              ? Theme.of(context).disabledColor 
              : null,
        ),
        decoration: InputDecoration(
          counterText: '',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: hasValue 
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline,
              width: hasValue ? 2 : 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: hasValue 
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline,
              width: hasValue ? 2 : 1,
            ),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: Theme.of(context).disabledColor,
              width: 1,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          fillColor: hasFocus 
              ? Theme.of(context).colorScheme.primary.withOpacity(0.05)
              : null,
          filled: hasFocus,
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (value) => _handleOtpInput(index, value),
        onTap: () {
          // Select all text when tapped for easy editing
          if (_controllers[index].text.isNotEmpty) {
            _controllers[index].selection = TextSelection(
              baseOffset: 0,
              extentOffset: _controllers[index].text.length,
            );
          }
        },
        onEditingComplete: () {
          // Move to next field when done editing
          if (index < 5 && _controllers[index].text.isNotEmpty) {
            _focusNodes[index + 1].requestFocus();
          }
        },
        onTapOutside: (event) {
          // Handle backspace behavior when field is empty
          FocusScope.of(context).unfocus();
        },
          ),
        ),
      ),
    );
  }
  
  KeyEventResult _handleBackspaceKey(int index) {
    if (_controllers[index].text.isEmpty && index > 0) {
      // Current field is empty and backspace pressed - move to previous field and clear it
      _focusNodes[index - 1].requestFocus();
      _controllers[index - 1].clear();
      _previousValues[index - 1] = '';
      HapticFeedback.selectionClick();
      setState(() {});
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
  
  void _handleOtpInput(int index, String value) {
    final previousValue = _previousValues[index];
    
    if (value.isNotEmpty && previousValue.isEmpty) {
      // New value entered
      _previousValues[index] = value;
      HapticFeedback.lightImpact();
      
      // Move to next field
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        // All fields filled, dismiss keyboard and auto-verify
        FocusScope.of(context).unfocus();
        HapticFeedback.mediumImpact();
      }
    } else if (value.isEmpty && previousValue.isNotEmpty) {
      // Backspace detected - current field was cleared
      _previousValues[index] = '';
      HapticFeedback.selectionClick();
      
      // Stay on current field if it was just cleared
      // Backspace on empty fields is now handled by _handleBackspaceKey
    } else if (value.isNotEmpty && previousValue.isNotEmpty) {
      // Value replaced
      _previousValues[index] = value;
      HapticFeedback.lightImpact();
    }
    
    // Rebuild to show/hide clear button
    setState(() {});
    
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
    // Haptic feedback for button press
    HapticFeedback.selectionClick();
    // Dismiss keyboard first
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
    // Haptic feedback for button press
    HapticFeedback.selectionClick();
    // Dismiss keyboard first
    FocusScope.of(context).unfocus();
    
    final email = ref.read(authControllerProvider).email!;
    ref.read(authControllerProvider.notifier).sendOtp(email);
    
    // Clear existing OTP inputs and focus first field
    for (int i = 0; i < _controllers.length; i++) {
      _controllers[i].clear();
      _previousValues[i] = '';
    }
    
    // Small delay to ensure keyboard is dismissed before focusing
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _focusNodes[0].requestFocus();
      }
    });
  }
  
  void _handleBackToEmail() {
    LoggerService.info('OtpInputWidget: Back to email button pressed');
    // Haptic feedback for button press
    HapticFeedback.selectionClick();
    // Dismiss keyboard first
    FocusScope.of(context).unfocus();
    
    ref.read(authControllerProvider.notifier).resetToEmailInput();
    
    // Clear OTP inputs
    for (int i = 0; i < _controllers.length; i++) {
      _controllers[i].clear();
      _previousValues[i] = '';
    }
  }
  
  void _clearOtpInputs() {
    LoggerService.info('OtpInputWidget: Clear OTP inputs');
    // Haptic feedback for clear action
    HapticFeedback.lightImpact();
    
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