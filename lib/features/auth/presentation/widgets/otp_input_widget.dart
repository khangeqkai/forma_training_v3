import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/component_heights.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/durations.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../domain/services/otp_processing_service.dart';
import '../controllers/auth_controller.dart';
import 'otp_digit_box.dart';

class OtpInputWidget extends ConsumerStatefulWidget {
  const OtpInputWidget({super.key});

  @override
  ConsumerState<OtpInputWidget> createState() => _OtpInputWidgetState();
}

class _OtpInputWidgetState extends ConsumerState<OtpInputWidget> {
  /// Font size of the invisible code input. iOS browsers zoom the page when
  /// a focused input's text is smaller than 16px.
  static const double _inputFontSize = 16;

  // One input holds the whole code; the six boxes only display its digits.
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _codeFocusNode = FocusNode();
  String _previousCode = '';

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
    _codeFocusNode.addListener(_handleFocusChanged);
  }

  void _handleFocusChanged() {
    // Rebuild to move the active-box highlight and show/hide the hint
    if (mounted && !_isDisposed) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _autoVerifyTimer?.cancel();
    _codeFocusNode.removeListener(_handleFocusChanged);
    _codeController.dispose();
    _codeFocusNode.dispose();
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
    final authState = ref.watch(authControllerProvider);
    final code = _codeController.text;
    final activeIndex = _codeFocusNode.hasFocus
        ? math.min(code.length, OtpProcessingService.otpLength - 1)
        : null;
    const boxHeight = AppComponentHeights.inputFieldLarge;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        ),
        child: SizedBox(
          height: boxHeight,
          child: Stack(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  OtpProcessingService.otpLength,
                  (index) => OtpDigitBox(
                    digit: index < code.length ? code[index] : '',
                    isActive: index == activeIndex,
                    isLoading: authState.isLoading,
                  ),
                ),
              ),
              // The real input: invisible, covering every box, so a tap
              // anywhere on the row focuses it directly.
              Positioned.fill(
                child: TextField(
                  controller: _codeController,
                  focusNode: _codeFocusNode,
                  enabled: !authState.isLoading,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  maxLength: OtpProcessingService.otpLength,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  showCursor: false,
                  enableInteractiveSelection: false,
                  // Line height equal to the box height makes the field's
                  // tap area as tall as the boxes.
                  style: const TextStyle(
                    color: Colors.transparent,
                    fontSize: _inputFontSize,
                    height: boxHeight / _inputFontSize,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    filled: false,
                    isCollapsed: true,
                    counterText: '',
                    semanticCounterText: AppStrings.otpFieldAccessibility,
                  ),
                  onTap: _moveCaretToEnd,
                  onChanged: _handleCodeChanged,
                  onEditingComplete: _handleEditingComplete,
                  onTapOutside: (_) => _codeFocusNode.unfocus(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeyboardHint() {
    if (_codeFocusNode.hasFocus) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Text(
        'Tap any field to enter your code',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
              fontSize: Theme.of(context).textTheme.bodySmall!.fontSize! *
                  ResponsiveUtils.responsiveFontScale(context),
            ),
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
  void _moveCaretToEnd() {
    // Digits are always appended and removed at the end of the code
    _codeController.selection =
        TextSelection.collapsed(offset: _codeController.text.length);
  }

  void _handleCodeChanged(String code) {
    if (_isDisposed) return;

    final previousCode = _previousCode;
    _previousCode = code;

    if (code.length > previousCode.length) {
      OtpProcessingService.provideHapticFeedback(OtpInputAction.digitEntered);
    } else if (code.length < previousCode.length) {
      OtpProcessingService.provideHapticFeedback(OtpInputAction.backspace);
    }

    // Rebuild so the boxes show the new digits
    if (mounted) {
      setState(() {});
    }

    if (!OtpProcessingService.isOtpComplete(code)) {
      // The code was edited after completion; don't verify a stale value
      _autoVerifyTimer?.cancel();
      return;
    }

    // All digits entered: dismiss keyboard and auto-verify with debounce
    _codeFocusNode.unfocus();
    OtpProcessingService.provideHapticFeedback(OtpInputAction.complete);
    if (!_isVerifying) {
      _scheduleAutoVerify();
    }
  }

  void _handleEditingComplete() {
    if (_isDisposed) return;

    _codeFocusNode.unfocus();

    if (OtpProcessingService.isOtpComplete(_codeController.text) &&
        !_isVerifying) {
      _scheduleAutoVerify();
    }
  }

  void _scheduleAutoVerify() {
    if (_isDisposed) return;

    // Cancel any existing timer
    _autoVerifyTimer?.cancel();

    // Schedule auto-verification using service
    final otp = _codeController.text;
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

    _codeController.clear();
    _previousCode = '';
    OtpProcessingService.provideHapticFeedback(OtpInputAction.clear);

    // Cancel any pending auto-verification
    _autoVerifyTimer?.cancel();
    _isVerifying = false;

    // Rebuild to hide clear button
    if (mounted) {
      setState(() {});
    }
  }
}
