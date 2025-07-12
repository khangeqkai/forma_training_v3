import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/durations.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../domain/services/otp_processing_service.dart';
import '../controllers/auth_controller.dart';
import 'otp_field.dart';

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
  bool _isDisposed = false;
  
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
    _isDisposed = true;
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildEmailInfo(context, authState),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl * 1.5)),
        _buildOtpFields(),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
        if (authState.error != null) _buildErrorMessage(context, authState.error!),
        // Large spacing to match Figma layout - position help text much lower
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxxl * 2)),
        _buildHelpSection(),
      ],
    );
  }
  
  Widget _buildEmailInfo(BuildContext context, authState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'We\'ve sent a 6 digit code to',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              authState.email ?? '',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                    ResponsiveUtils.responsiveFontScale(context),
              ),
            ),
            if (!ref.watch(authControllerProvider).canResendOtp)
              Text(
                'resend code (${ref.watch(authControllerProvider).otpCountdown}s)',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                  fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                      ResponsiveUtils.responsiveFontScale(context),
                ),
              ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildOtpFields() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(6, (index) => _buildOtpField(index)),
        ),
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
  
  
  
  Widget _buildErrorMessage(BuildContext context, String error) {
    return Center(
      child: Text(
        'Incorrect, please try again.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.secondaryContainer, // Auth error orange
          fontWeight: FontWeight.w500,
          fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
              ResponsiveUtils.responsiveFontScale(context),
        ),
      ),
    );
  }

  Widget _buildHelpSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Didn\'t receive your code?',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white,
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        Text(
          'Check your spam folder or try resending.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white,
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        if (ref.watch(authControllerProvider).canResendOtp)
          Padding(
            padding: EdgeInsets.only(
              top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            child: GestureDetector(
              onTap: _handleResendOtp,
              child: Text(
                'Resend code',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                      ResponsiveUtils.responsiveFontScale(context),
                ),
              ),
            ),
          ),
      ],
    );
  }
  
  // Event Handlers
  void _handleOtpInput(int index, String value) {
    if (_isDisposed) return;
    
    final previousValue = _previousValues[index];
    
    // Validate digit input
    if (value.isNotEmpty && !OtpProcessingService.isValidOtpDigit(value)) {
      return; // Ignore invalid input
    }
    
    if (value.isNotEmpty && previousValue.isEmpty) {
      // New value entered
      _previousValues[index] = value;
      OtpProcessingService.provideHapticFeedback(OtpInputAction.digitEntered);
      
      // Move to next field
      final nextIndex = OtpProcessingService.getNextFocusIndex(index, value, previousValue);
      if (nextIndex != null) {
        _focusNodes[nextIndex].requestFocus();
      } else if (index == 5) {
        // All fields filled, dismiss keyboard and provide completion feedback
        FocusScope.of(context).unfocus();
        OtpProcessingService.provideHapticFeedback(OtpInputAction.complete);
      }
    } else if (value.isEmpty && previousValue.isNotEmpty) {
      // Backspace detected - current field was cleared
      _previousValues[index] = '';
      OtpProcessingService.provideHapticFeedback(OtpInputAction.backspace);
    } else if (value.isNotEmpty && previousValue.isNotEmpty) {
      // Value replaced
      _previousValues[index] = value;
      OtpProcessingService.provideHapticFeedback(OtpInputAction.digitEntered);
    }
    
    // Rebuild to show/hide clear button
    if (mounted) {
      setState(() {});
    }
    
    // Auto-verify with debounce if all fields are filled
    final otp = OtpProcessingService.combineOtpFromControllers(_controllers);
    if (OtpProcessingService.isOtpComplete(otp) && !_isVerifying) {
      _scheduleAutoVerify();
    }
  }
  
  void _handleBackspace(int index) {
    if (_isDisposed) return;
    
    final prevIndex = OtpProcessingService.getPreviousFocusIndex(index);
    if (prevIndex != null) {
      _focusNodes[prevIndex].requestFocus();
      _controllers[prevIndex].clear();
      _previousValues[prevIndex] = '';
      OtpProcessingService.provideHapticFeedback(OtpInputAction.backspace);
      if (mounted) {
        setState(() {});
      }
    }
  }
  
  void _handleFieldTap(int index) {
    if (_isDisposed) return;
    
    // Select all text when tapped for easy editing
    OtpProcessingService.selectAllText(_controllers[index]);
    OtpProcessingService.provideHapticFeedback(OtpInputAction.fieldTap);
  }
  
  void _handleEditingComplete(int index) {
    // Move to next field when done editing
    if (index < 5 && _controllers[index].text.isNotEmpty) {
      _focusNodes[index + 1].requestFocus();
    }
  }
  
  void _scheduleAutoVerify() {
    if (_isDisposed) return;
    
    // Cancel any existing timer
    _autoVerifyTimer?.cancel();
    
    // Schedule auto-verification using service
    final otp = OtpProcessingService.combineOtpFromControllers(_controllers);
    _autoVerifyTimer = OtpProcessingService.scheduleAutoVerification(
      otp: otp,
      onVerify: () {
        if (mounted && !_isVerifying && !_isDisposed) {
          _performVerification(otp);
        }
      },
      delay: AppDurations.slow,
    );
  }
  

  
  void _performVerification(String otp) {
    if (_isVerifying || _isDisposed) {
      LoggerService.debug('OtpInputWidget: Verification already in progress or widget disposed, skipping');
      return;
    }
    
    _isVerifying = true;
    LoggerService.info('OtpInputWidget: Starting OTP verification with timeout handling');
    
    // Add timeout handling using the service
    OtpProcessingService.withTimeout(
      operation: ref.read(authControllerProvider.notifier).verifyOtp(otp),
      timeout: AppDurations.timeout,
      operationName: 'OTP Verification',
    ).then((_) {
      if (mounted && !_isDisposed) {
        _isVerifying = false;
        LoggerService.info('OtpInputWidget: OTP verification completed successfully');
      }
    }).catchError((error) {
      if (mounted && !_isDisposed) {
        _isVerifying = false;
        LoggerService.error('OtpInputWidget: OTP verification failed', error);
        
        // Handle timeout specifically
        if (error is TimeoutException) {
          // The controller will handle showing the timeout error message
          LoggerService.warning('OtpInputWidget: OTP verification timed out');
        }
      }
    });
  }
  
  void _handleResendOtp() {
    if (_isDisposed) return;
    
    LoggerService.info('OtpInputWidget: Resend OTP button pressed');
    FocusScope.of(context).unfocus();
    
    final email = ref.read(authControllerProvider).email;
    if (email != null) {
      // Add timeout handling for resend operation
      OtpProcessingService.withTimeout(
        operation: ref.read(authControllerProvider.notifier).sendOtp(email),
        timeout: AppDurations.timeout,
        operationName: 'OTP Resend',
      ).catchError((error) {
        if (mounted && !_isDisposed) {
          LoggerService.error('OtpInputWidget: Failed to resend OTP', error);
        }
      });
    }
    
    // Clear existing OTP inputs and focus first field
    _clearOtpInputs();
    
    // Small delay to ensure keyboard is dismissed before focusing
    Future.delayed(AppDurations.fast, () {
      if (mounted && !_isDisposed) {
        _focusNodes[0].requestFocus();
      }
    });
  }
  

  
  void _clearOtpInputs() {
    if (_isDisposed) return;
    
    LoggerService.info('OtpInputWidget: Clear OTP inputs');
    
    // Use service to clear all fields
    OtpProcessingService.clearAllFields(_controllers, _previousValues);
    OtpProcessingService.provideHapticFeedback(OtpInputAction.clear);
    
    // Focus first field
    _focusNodes[0].requestFocus();
    
    // Cancel any pending auto-verification
    _autoVerifyTimer?.cancel();
    _isVerifying = false;
    
    // Rebuild to hide clear button
    if (mounted) {
      setState(() {});
    }
  }
}