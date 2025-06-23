import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/durations.dart';
import '../../../../core/theme/component_heights.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/services/otp_processing_service.dart';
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
      children: [
        _buildEmailInfo(context, authState),
        AppSizedBox.heightXl,
        _buildOtpFields(),
        AppSizedBox.heightMd,
        _buildNavigationSection(),
        AppSizedBox.heightMd,
        _buildVerifyButton(context, authState),
        AppSizedBox.heightLg,
        _buildResendSection(),
      ],
    );
  }
  
  Widget _buildEmailInfo(BuildContext context, authState) {
    return Column(
      children: [
        Text(
          AppStrings.enterCodeSentTo,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          textAlign: TextAlign.center,
        ),
        AppSizedBox.heightXs,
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
      padding: AppEdgeInsets.horizontalLg,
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
      height: AppComponentHeights.buttonLarge,
      child: ElevatedButton(
        onPressed: authState.isLoading ? null : _handleVerifyOtp,
        style: ElevatedButton.styleFrom(
          shape: const RoundedRectangleBorder(
            borderRadius: AppBorderRadii.large,
          ),
          elevation: 0,
        ),
        child: authState.isLoading
            ? SizedBox(
                height: AppIconSizes.medium,
                width: AppIconSizes.medium,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              )
            : Text(
                AppStrings.verify,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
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
  
  void _handleVerifyOtp() {
    if (_isDisposed) return;
    
    LoggerService.info('OtpInputWidget: Verify OTP button pressed');
    OtpProcessingService.provideHapticFeedback(OtpInputAction.fieldTap);
    FocusScope.of(context).unfocus();
    
    final otp = OtpProcessingService.combineOtpFromControllers(_controllers);
    
    // Use centralized validation
    final validationError = FormValidators.validateOtp(otp);
    if (validationError != null) {
      LoggerService.warning('OtpInputWidget: OTP validation failed: $validationError');
      // Show error feedback or re-focus appropriate field
      if (otp.isEmpty) {
        _focusNodes[0].requestFocus();
      } else if (otp.length < 6) {
        final emptyIndex = OtpProcessingService.findFirstEmptyFieldIndex(_controllers);
        if (emptyIndex != null) {
          _focusNodes[emptyIndex].requestFocus();
        }
      } else {
        // Invalid format - clear and restart
        _clearOtpInputs();
      }
      return;
    }
    
    _performVerification(otp);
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
  
  void _handleBackToEmail() {
    if (_isDisposed) return;
    
    LoggerService.info('OtpInputWidget: Back to email button pressed');
    FocusScope.of(context).unfocus();
    
    ref.read(authControllerProvider.notifier).resetToEmailInput();
    _clearOtpInputs();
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