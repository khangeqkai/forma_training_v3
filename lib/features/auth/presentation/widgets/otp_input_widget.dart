import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  final List<String> _previousValues = List.generate(6, (index) => '');

  Timer? _autoVerifyTimer;
  bool _isVerifying = false;
  bool _isDisposed = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    // Don't auto-focus - let user tap to show keyboard
    // This provides better UX especially on iOS where keyboard
    // management is more restrictive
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
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(
                context, AppSpacing.xl * 1.5)),
        _buildOtpFields(),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        _buildKeyboardHint(),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        if (authState.error != null)
          _buildErrorMessage(context, authState.error!),
        // Large spacing to match Figma layout - position help text much lower
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(
                context, AppSpacing.xxxl * 2)),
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
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              authState.email ?? '',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize:
                        Theme.of(context).textTheme.bodyMedium!.fontSize! *
                            ResponsiveUtils.responsiveFontScale(context),
                  ),
            ),
            // Show countdown, loading, or resend button in the same location
            if (_isResending)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  SizedBox(
                      width: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.xs)),
                  Text(
                    'Sending...',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.7),
                          fontSize: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .fontSize! *
                              ResponsiveUtils.responsiveFontScale(context),
                        ),
                  ),
                ],
              )
            else if (!ref.watch(authControllerProvider).canResendOtp)
              Text(
                'resend code (${ref.watch(authControllerProvider).otpCountdown}s)',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.7),
                      fontSize:
                          Theme.of(context).textTheme.bodyMedium!.fontSize! *
                              ResponsiveUtils.responsiveFontScale(context),
                    ),
              )
            else
              GestureDetector(
                onTap: _isResending ? null : _handleResendOtp,
                child: Text(
                  'Resend code',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _isResending
                            ? Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.5)
                            : Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        decoration: _isResending
                            ? TextDecoration.none
                            : TextDecoration.underline,
                        fontSize:
                            Theme.of(context).textTheme.bodyMedium!.fontSize! *
                                ResponsiveUtils.responsiveFontScale(context),
                      ),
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

  Widget _buildKeyboardHint() {
    return Focus(
      child: Builder(
        builder: (context) {
          // Check if any OTP field has focus using FocusScope
          final hasFocus = FocusScope.of(context).hasFocus &&
              _focusNodes.any((node) => node.hasFocus);

          if (hasFocus) {
            return const SizedBox.shrink();
          }

          return Center(
            child: Text(
              'Tap any field to enter your code',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.7),
                    fontSize: Theme.of(context).textTheme.bodySmall!.fontSize! *
                        ResponsiveUtils.responsiveFontScale(context),
                  ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorMessage(BuildContext context, String error) {
    return Center(
      child: Text(
        'Incorrect, please try again.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context)
                  .colorScheme
                  .secondaryContainer, // Auth error orange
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
                color: Theme.of(context).colorScheme.primary,
                fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! *
                    ResponsiveUtils.responsiveFontScale(context),
              ),
        ),
        Text(
          'Check your spam folder or try resending.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! *
                    ResponsiveUtils.responsiveFontScale(context),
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
      final nextIndex =
          OtpProcessingService.getNextFocusIndex(index, value, previousValue);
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

    // Ensure field has focus to show keyboard
    if (!_focusNodes[index].hasFocus) {
      _focusNodes[index].requestFocus();
    }
  }

  void _handleEditingComplete(int index) {
    if (_isDisposed) return;

    // On last field or when current field is empty, dismiss keyboard
    if (index == 5 || _controllers[index].text.isEmpty) {
      FocusScope.of(context).unfocus();

      // Check if all fields are filled for auto-verify
      final otp = OtpProcessingService.combineOtpFromControllers(_controllers);
      if (OtpProcessingService.isOtpComplete(otp) && !_isVerifying) {
        _scheduleAutoVerify();
      }
    } else if (_controllers[index].text.isNotEmpty) {
      // Move to next field when done editing current field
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
      return;
    }

    _isVerifying = true;

    // Add timeout handling using the service
    OtpProcessingService.withTimeout(
      operation: ref.read(authControllerProvider.notifier).verifyOtp(otp),
      timeout: AppDurations.timeout,
      operationName: 'OTP Verification',
    ).then((_) {
      if (mounted && !_isDisposed) {
        _isVerifying = false;
      }
    }).catchError((error) {
      if (mounted && !_isDisposed) {
        _isVerifying = false;

        // Handle timeout specifically
        if (error is TimeoutException) {
          // The controller will handle showing the timeout error message
        }
      }
    });
  }

  void _handleResendOtp() {
    if (_isDisposed || _isResending) return;

    setState(() {
      _isResending = true;
    });

    FocusScope.of(context).unfocus();

    final email = ref.read(authControllerProvider).email;
    if (email != null) {
      // Add timeout handling for resend operation
      OtpProcessingService.withTimeout(
        operation: ref.read(authControllerProvider.notifier).sendOtp(email),
        timeout: AppDurations.timeout,
        operationName: 'OTP Resend',
      ).then((_) {
        if (mounted && !_isDisposed) {
          setState(() {
            _isResending = false;
          });
        }
      }).catchError((error) {
        if (mounted && !_isDisposed) {
          setState(() {
            _isResending = false;
          });
        }
      });
    }

    // Clear existing OTP inputs
    _clearOtpInputs();

    // Don't auto-focus after resend - let user tap when ready
    // This prevents keyboard from popping up unexpectedly
  }

  void _clearOtpInputs() {
    if (_isDisposed) return;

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
