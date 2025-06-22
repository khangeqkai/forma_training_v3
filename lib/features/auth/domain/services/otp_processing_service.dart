import 'dart:async';
import 'package:flutter/services.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/durations.dart';

/// Service responsible for OTP input processing and validation logic
/// This service extracts business logic from the presentation layer widgets
class OtpProcessingService {
  static const int _otpLength = 6;
  
  /// Validates if the OTP string is complete and valid
  static bool isOtpComplete(String otp) {
    return otp.length == _otpLength && otp.trim().isNotEmpty;
  }
  
  /// Validates if individual OTP digit is numeric
  static bool isValidOtpDigit(String digit) {
    if (digit.isEmpty) return true; // Empty is valid for clearing
    return RegExp(r'^[0-9]$').hasMatch(digit);
  }
  
  /// Combines individual controller values into a complete OTP string
  static String combineOtpFromControllers(List<dynamic> controllers) {
    return controllers.map((controller) => controller.text).join();
  }
  
  /// Determines the next focus index based on input changes
  static int? getNextFocusIndex(int currentIndex, String newValue, String previousValue) {
    // If new value entered and field was empty, move to next
    if (newValue.isNotEmpty && previousValue.isEmpty && currentIndex < _otpLength - 1) {
      return currentIndex + 1;
    }
    return null;
  }
  
  /// Determines the previous focus index for backspace handling
  static int? getPreviousFocusIndex(int currentIndex) {
    if (currentIndex > 0) {
      return currentIndex - 1;
    }
    return null;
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
      case OtpInputAction.fieldTap:
        // No haptic for field tap
        break;
    }
  }
  
  /// Schedules auto-verification with debounce to prevent multiple calls
  static Timer scheduleAutoVerification({
    required String otp,
    required VoidCallback onVerify,
    Duration delay = const Duration(milliseconds: 500),
  }) {
    LoggerService.info('OtpProcessingService: Scheduling auto-verification with ${delay.inMilliseconds}ms delay');
    
    return Timer(delay, () {
      if (isOtpComplete(otp)) {
        LoggerService.info('OtpProcessingService: Executing auto-verification');
        onVerify();
      }
    });
  }
  
  /// Finds the first empty field index for focus management
  static int? findFirstEmptyFieldIndex(List<dynamic> controllers) {
    for (int i = 0; i < controllers.length; i++) {
      if (controllers[i].text.isEmpty) {
        return i;
      }
    }
    return null;
  }
  
  /// Validates OTP format and content
  static OtpValidationResult validateOtp(String otp) {
    if (otp.isEmpty) {
      return OtpValidationResult.empty;
    }
    
    if (otp.length < _otpLength) {
      return OtpValidationResult.incomplete;
    }
    
    if (otp.length > _otpLength) {
      return OtpValidationResult.tooLong;
    }
    
    if (!RegExp(r'^[0-9]+$').hasMatch(otp)) {
      return OtpValidationResult.invalidFormat;
    }
    
    return OtpValidationResult.valid;
  }
  
  /// Clears all OTP input fields
  static void clearAllFields(List<dynamic> controllers, List<String> previousValues) {
    LoggerService.info('OtpProcessingService: Clearing all OTP fields');
    
    for (int i = 0; i < controllers.length; i++) {
      controllers[i].clear();
      if (i < previousValues.length) {
        previousValues[i] = '';
      }
    }
  }
  
  /// Handles field selection for easy editing
  static void selectAllText(dynamic controller) {
    if (controller.text.isNotEmpty) {
      controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: controller.text.length,
      );
    }
  }
  
  /// Adds timeout handling for OTP operations
  static Future<T> withTimeout<T>({
    required Future<T> operation,
    Duration timeout = AppDurations.timeout,
    required String operationName,
  }) async {
    LoggerService.info('OtpProcessingService: Starting $operationName with ${timeout.inSeconds}s timeout');
    
    try {
      return await operation.timeout(timeout);
    } on TimeoutException {
      LoggerService.warning('OtpProcessingService: $operationName timed out after ${timeout.inSeconds}s');
      throw TimeoutException('Operation timed out', timeout);
    } catch (e) {
      LoggerService.error('OtpProcessingService: $operationName failed', e);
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
  fieldTap,
}

/// Enum for OTP validation results
enum OtpValidationResult {
  valid,
  empty,
  incomplete,
  tooLong,
  invalidFormat,
}