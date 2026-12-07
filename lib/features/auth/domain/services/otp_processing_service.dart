import 'dart:async';
import 'package:flutter/services.dart';
import '../../../../core/theme/durations.dart';

/// Service responsible for OTP input processing and validation logic
/// This service extracts business logic from the presentation layer widgets
class OtpProcessingService {
  /// Number of digits in a verification code
  static const int otpLength = 6;

  /// Validates if the OTP string is complete and valid
  static bool isOtpComplete(String otp) {
    return otp.length == otpLength && otp.trim().isNotEmpty;
  }

  /// Provides haptic feedback for different OTP input actions
  static void provideHapticFeedback(OtpInputAction action) {
    switch (action) {
      case OtpInputAction.digitEntered:
        HapticFeedback.vibrate();
      case OtpInputAction.backspace:
      case OtpInputAction.clear:
        HapticFeedback.selectionClick();
      case OtpInputAction.complete:
        HapticFeedback.heavyImpact();
    }
  }

  /// Schedules auto-verification with debounce to prevent multiple calls
  static Timer scheduleAutoVerification({
    required String otp,
    required VoidCallback onVerify,
    Duration delay = const Duration(milliseconds: 500),
  }) {
    return Timer(delay, () {
      if (isOtpComplete(otp)) {
        onVerify();
      }
    });
  }

  /// Validates OTP format and content
  static OtpValidationResult validateOtp(String otp) {
    if (otp.isEmpty) {
      return OtpValidationResult.empty;
    }

    if (otp.length < otpLength) {
      return OtpValidationResult.incomplete;
    }

    if (otp.length > otpLength) {
      return OtpValidationResult.tooLong;
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(otp)) {
      return OtpValidationResult.invalidFormat;
    }

    return OtpValidationResult.valid;
  }

  /// Adds timeout handling for OTP operations
  static Future<T> withTimeout<T>({
    required Future<T> operation,
    Duration timeout = AppDurations.timeout,
    required String operationName,
  }) async {
    try {
      return await operation.timeout(timeout);
    } on TimeoutException {
      throw TimeoutException('Operation timed out', timeout);
    } catch (e) {
      rethrow;
    }
  }
}

/// Enum for different OTP input actions for haptic feedback
enum OtpInputAction {
  digitEntered,
  backspace,
  clear,
  complete,
}

/// Enum for OTP validation results
enum OtpValidationResult {
  valid,
  empty,
  incomplete,
  tooLong,
  invalidFormat,
}
