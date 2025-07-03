import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import '../errors/failures.dart';
import 'logger_service.dart';

/// Centralized error handling service for user-friendly error messages and consistent error handling patterns
class ErrorHandler {
  /// Map error codes to user-friendly messages
  static const Map<String, String> _errorMessages = {
    // Authentication errors
    'email_address_invalid': 'Please enter a valid email address',
    'invalid_otp': 'The verification code is incorrect. Please try again',
    'otp_expired': 'The verification code has expired. Please request a new one',
    'otp_used': 'This verification code has already been used. Please request a new one',
    'email_rate_limit_exceeded': 'Too many email requests. Please wait before trying again',
    'too_many_requests': 'Too many requests. Please wait a moment and try again',
    'account_locked': 'Your account has been temporarily locked. Please contact support',
    'email_not_confirmed': 'Please check your email and click the confirmation link',
    'signup_disabled': 'New account registration is currently disabled',
    'session_expired': 'Your session has expired. Please sign in again',
    'email_delivery_failed': 'Failed to send email. Please check your email address and try again',
    
    // Network errors
    'network_error': 'Network connection failed. Please check your internet connection',
    'timeout': 'Request timed out. Please check your connection and try again',
    'server_error': 'Server error occurred. Please try again later',
    'service_unavailable': 'Service is temporarily unavailable. Please try again later',
    
    // Device errors
    'bluetooth_disabled': 'Bluetooth is disabled. Please enable Bluetooth to connect devices',
    'location_disabled': 'Location services are disabled. Please enable location to scan for devices',
    'permission_denied': 'Permission denied. Please grant the required permissions',
    'device_not_found': 'Device not found. Please ensure the device is nearby and turned on',
    'connection_failed': 'Failed to connect to device. Please try again',
    'connection_lost': 'Connection to device was lost. Please reconnect',
    
    // Profile errors
    'profile_not_found': 'Profile not found. Please complete your profile setup',
    'invalid_age': 'Please enter a valid age between 13 and 120 years',
    'invalid_weight': 'Please enter a valid weight',
    'invalid_height': 'Please enter a valid height',
    'profile_update_failed': 'Failed to update profile. Please try again',
    
    // Form validation errors
    'field_required': 'This field is required',
    'invalid_email_format': 'Please enter a valid email address',
    'invalid_phone_format': 'Please enter a valid phone number',
    'invalid_date_format': 'Please enter a valid date',
    'value_too_short': 'Value is too short',
    'value_too_long': 'Value is too long',
    'invalid_number_range': 'Please enter a number within the valid range',
    
    // General errors
    'unknown': 'An unexpected error occurred. Please try again',
    'operation_cancelled': 'Operation was cancelled',
    'insufficient_storage': 'Insufficient storage space',
    'file_not_found': 'File not found',
    'permission_required': 'Permission is required to perform this action',
  };

  /// Get user-friendly message for error code
  static String getUserFriendlyMessage(String errorCode, [String? fallbackMessage]) {
    LoggerService.logAction(
      action: 'get_user_friendly_message',
      feature: 'error_handling',
      result: 'initiated',
      context: {
        'error_code': errorCode,
        'has_fallback': fallbackMessage != null,
      },
    );
    
    final message = _errorMessages[errorCode];
    if (message != null) {
      LoggerService.logAction(
        action: 'get_user_friendly_message',
        feature: 'error_handling',
        result: 'mapped_message_found',
        context: {
          'error_code': errorCode,
          'message': message,
        },
      );
      return message;
    }
    
    // If no mapping found, try to clean up the fallback message
    if (fallbackMessage != null && fallbackMessage.isNotEmpty) {
      final cleanedMessage = _cleanErrorMessage(fallbackMessage);
      LoggerService.logAction(
        action: 'get_user_friendly_message',
        feature: 'error_handling',
        result: 'fallback_message_cleaned',
        context: {
          'error_code': errorCode,
          'original_fallback': fallbackMessage,
          'cleaned_message': cleanedMessage,
        },
      );
      return cleanedMessage;
    }
    
    // Log unmapped error for debugging
    LoggerService.logAction(
      action: 'get_user_friendly_message',
      feature: 'error_handling',
      result: 'unmapped_error_code',
      context: {
        'error_code': errorCode,
        'using_default_message': true,
      },
    );
    
    return _errorMessages['unknown']!;
  }

  /// Get user-friendly message from Failure object
  static String getFailureMessage(Failure failure) {
    return getUserFriendlyMessage(failure.code, failure.message);
  }

  /// Clean up raw error messages to be more user-friendly
  static String _cleanErrorMessage(String message) {
    final cleaned = message
        .replaceAll(RegExp(r'^Error:\s*'), '')
        .replaceAll(RegExp(r'^Exception:\s*'), '')
        .replaceAll(RegExp(r'^Failure:\s*'), '')
        .trim();
    
    // Capitalize first letter
    if (cleaned.isNotEmpty) {
      return cleaned[0].toUpperCase() + cleaned.substring(1);
    }
    
    return cleaned;
  }

  /// Handle and display error to user via SnackBar
  static void showErrorSnackBar(BuildContext context, Failure failure) {
    LoggerService.logUserAction(
      action: 'show_error_snackbar',
      feature: 'error_handling',
      context: {
        'failure_code': failure.code,
        'failure_message': failure.message,
      },
    );
    
    final message = getFailureMessage(failure);
    showErrorMessage(context, message);
  }

  /// Show error message via SnackBar
  static void showErrorMessage(BuildContext context, String message) {
    if (!context.mounted) {
      LoggerService.logAction(
        action: 'show_error_message',
        feature: 'error_handling',
        result: 'context_not_mounted',
        context: {'message': message},
      );
      return;
    }
    
    LoggerService.logUserAction(
      action: 'show_error_message',
      feature: 'error_handling',
      context: {
        'message': message,
        'message_length': message.length,
      },
    );
    
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.onError,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onError,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
    
    LoggerService.logBusinessEvent(
      event: 'error_displayed_to_user',
      feature: 'error_handling',
      result: 'success',
      context: {
        'message': message,
        'display_duration_seconds': 4,
      },
    );
  }

  /// Show success message via SnackBar
  static void showSuccessMessage(BuildContext context, String message) {
    if (!context.mounted) {
      LoggerService.logAction(
        action: 'show_success_message',
        feature: 'error_handling',
        result: 'context_not_mounted',
        context: {'message': message},
      );
      return;
    }
    
    LoggerService.logUserAction(
      action: 'show_success_message',
      feature: 'error_handling',
      context: {
        'message': message,
        'message_length': message.length,
      },
    );
    
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              color: Theme.of(context).colorScheme.onTertiary,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onTertiary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.tertiary,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
    
    LoggerService.logBusinessEvent(
      event: 'success_displayed_to_user',
      feature: 'error_handling',
      result: 'success',
      context: {
        'message': message,
        'display_duration_seconds': 3,
      },
    );
  }

  /// Handle async operations with comprehensive error handling
  static Future<T> handleAsync<T>(
    Future<T> operation, {
    String? operationName,
    Function(String errorCode, String message)? onError,
  }) async {
    final stopwatch = LoggerService.startPerformanceTracking(
      operationName ?? 'async_operation', 
      feature: 'error_handling'
    );
    
    LoggerService.logAction(
      action: 'handle_async_operation',
      feature: 'error_handling',
      result: 'initiated',
      context: {
        'operation_name': operationName ?? 'unnamed',
        'has_error_callback': onError != null,
      },
    );
    
    try {
      final result = await operation;
      
      LoggerService.logAction(
        action: 'handle_async_operation',
        feature: 'error_handling',
        result: 'success',
        context: {
          'operation_name': operationName ?? 'unnamed',
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      return result;
    } on SocketException catch (e, stackTrace) {
      const errorCode = 'network_error';
      final message = getUserFriendlyMessage(errorCode);
      
      LoggerService.logError(
        action: 'handle_async_operation',
        feature: 'error_handling',
        errorMessage: 'Network error occurred',
        error: e,
        stackTrace: stackTrace,
        context: {
          'operation_name': operationName ?? 'unnamed',
          'error_code': errorCode,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      onError?.call(errorCode, message);
      rethrow;
    } on TimeoutException catch (e, stackTrace) {
      const errorCode = 'timeout';
      final message = getUserFriendlyMessage(errorCode);
      
      LoggerService.logError(
        action: 'handle_async_operation',
        feature: 'error_handling',
        errorMessage: 'Operation timed out',
        error: e,
        stackTrace: stackTrace,
        context: {
          'operation_name': operationName ?? 'unnamed',
          'error_code': errorCode,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      onError?.call(errorCode, message);
      rethrow;
    } on AuthException catch (e, stackTrace) {
      final errorCode = _mapSupabaseAuthError(e);
      final message = getUserFriendlyMessage(errorCode, e.message);
      
      LoggerService.logError(
        action: 'handle_async_operation',
        feature: 'error_handling',
        errorMessage: 'Authentication error occurred',
        error: e,
        stackTrace: stackTrace,
        context: {
          'operation_name': operationName ?? 'unnamed',
          'error_code': errorCode,
          'auth_error_message': e.message,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      onError?.call(errorCode, message);
      rethrow;
    } catch (e, stackTrace) {
      const errorCode = 'unknown';
      final message = getUserFriendlyMessage(errorCode, e.toString());
      
      LoggerService.logError(
        action: 'handle_async_operation',
        feature: 'error_handling',
        errorMessage: 'Unexpected error occurred',
        error: e,
        stackTrace: stackTrace,
        context: {
          'operation_name': operationName ?? 'unnamed',
          'error_code': errorCode,
          'error_type': e.runtimeType.toString(),
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      onError?.call(errorCode, message);
      rethrow;
    }
  }

  /// Map Supabase AuthException to error codes
  static String _mapSupabaseAuthError(AuthException e) {
    final message = e.message.toLowerCase();
    
    if (message.contains('invalid email') || message.contains('email not valid')) {
      return 'email_address_invalid';
    }
    if (message.contains('invalid otp') || message.contains('invalid token')) {
      return 'invalid_otp';
    }
    if (message.contains('expired') && message.contains('token')) {
      return 'otp_expired';
    }
    if (message.contains('too many requests') || message.contains('rate limit')) {
      return 'too_many_requests';
    }
    if (message.contains('email not confirmed')) {
      return 'email_not_confirmed';
    }
    if (message.contains('user disabled') || message.contains('account disabled')) {
      return 'account_locked';
    }
    if (message.contains('session expired') || message.contains('invalid session')) {
      return 'session_expired';
    }
    
    return 'unknown';
  }

  /// Check if an error is recoverable (user can retry)
  static bool isRecoverable(String errorCode) {
    const nonRecoverableErrors = {
      'email_address_invalid',
      'account_locked',
      'signup_disabled',
      'permission_denied',
      'invalid_age',
      'invalid_weight',
      'invalid_height',
    };
    
    return !nonRecoverableErrors.contains(errorCode);
  }

  /// Get retry suggestion message for recoverable errors
  static String? getRetrySuggestion(String errorCode) {
    switch (errorCode) {
      case 'network_error':
        return 'Check your internet connection and try again';
      case 'timeout':
        return 'Please check your connection and try again';
      case 'server_error':
      case 'service_unavailable':
        return 'Please try again in a few moments';
      case 'too_many_requests':
      case 'email_rate_limit_exceeded':
        return 'Please wait a moment before trying again';
      case 'bluetooth_disabled':
        return 'Enable Bluetooth in your device settings';
      case 'location_disabled':
        return 'Enable location services in your device settings';
      case 'device_not_found':
        return 'Make sure the device is nearby and turned on';
      case 'connection_failed':
      case 'connection_lost':
        return 'Check the device is in range and try again';
      default:
        return isRecoverable(errorCode) ? 'Please try again' : null;
    }
  }
}