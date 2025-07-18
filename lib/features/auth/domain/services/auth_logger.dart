import '../../domain/entities/user_entity.dart';
import '../../../../core/services/logger_service.dart';

class AuthLogger {
  static String sanitizeEmail(String email) {
    if (email.isEmpty) return '[empty]';
    final parts = email.split('@');
    if (parts.length != 2) return '[invalid]';
    final username = parts[0];
    final domain = parts[1];
    final maskedUsername = username.length <= 2 
        ? '*' * username.length 
        : '${username.substring(0, 2)}${'*' * (username.length - 2)}';
    return '$maskedUsername@$domain';
  }
  
  static void logOtpRequestInitiated(String email) {
    final correlationId = LoggerService.generateCorrelationId();
    LoggerService.setCorrelationId(correlationId);
    LoggerService.setSessionContext('auth_email', sanitizeEmail(email));
    
    LoggerService.logUserAction(
      action: 'otp_request_initiated',
      feature: 'auth',
      context: {'email': sanitizeEmail(email)},
      correlationId: correlationId,
    );
  }
  
  static void logAuthenticationFlowStarted(String email, int previousAttempts) {
    LoggerService.logBusinessEvent(
      event: 'authentication_flow_started',
      feature: 'auth',
      result: 'initiated',
      context: {
        'email': sanitizeEmail(email),
        'step': 'otp_request',
        'previous_attempts': previousAttempts,
      },
    );
  }
  
  static void logOtpRequestCompleted(String email) {
    LoggerService.logBusinessEvent(
      event: 'otp_request_completed',
      feature: 'auth',
      result: 'success',
      context: {
        'email': sanitizeEmail(email),
        'next_step': 'otp_verification',
      },
    );
  }
  
  static void logOtpVerificationAttempted(String email, String otp, int failedAttempts) {
    LoggerService.logUserAction(
      action: 'otp_verification_attempted',
      feature: 'auth',
      context: {
        'email': sanitizeEmail(email),
        'otp_length': otp.length,
        'failed_attempts': failedAttempts,
      },
    );
  }
  
  static void logOtpVerificationFailed(String email, String errorCode, String errorMessage, int failedAttempts, int otpLength) {
    LoggerService.logBusinessEvent(
      event: 'otp_verification_failed',
      feature: 'auth',
      result: 'failed',
      context: {
        'email': sanitizeEmail(email),
        'error_code': errorCode,
        'error_message': errorMessage,
        'failed_attempts': failedAttempts,
        'otp_length': otpLength,
      },
    );
  }
  
  static void logAuthenticationCompleted(UserEntity user, int totalOtpAttempts) {
    LoggerService.logBusinessEvent(
      event: 'authentication_completed',
      feature: 'auth',
      result: 'success',
      context: {
        'user_id': user.id,
        'user_email': sanitizeEmail(user.email),
        'authentication_method': 'otp',
        'total_otp_attempts': totalOtpAttempts,
        'email_confirmed_at': user.emailConfirmedAt?.toIso8601String(),
      },
    );
    
    // Set user context for subsequent operations
    LoggerService.setSessionContext('user_id', user.id);
    LoggerService.setSessionContext('user_email', sanitizeEmail(user.email));
  }
  
  static void logSignOutInitiated(String? userId, String? userEmail) {
    LoggerService.logUserAction(
      action: 'sign_out_initiated',
      feature: 'auth',
      context: {
        'user_id': userId,
        'user_email': userEmail != null ? sanitizeEmail(userEmail) : null,
      },
    );
  }
  
  static void logUserSessionEnded(String? userId, String? userEmail, DateTime? lastSignInAt) {
    LoggerService.logBusinessEvent(
      event: 'user_session_ended',
      feature: 'auth',
      result: 'success',
      context: {
        'user_id': userId,
        'user_email': userEmail != null ? sanitizeEmail(userEmail) : null,
        'last_sign_in_at': lastSignInAt?.toIso8601String(),
      },
    );
  }
  
  static void logUserSessionRestored(UserEntity user) {
    LoggerService.logBusinessEvent(
      event: 'user_session_restored',
      feature: 'auth',
      result: 'success',
      context: {
        'user_id': user.id,
        'user_email': sanitizeEmail(user.email),
        'email_confirmed_at': user.emailConfirmedAt?.toIso8601String(),
      },
    );
    
    // Set session context for restored user
    final correlationId = LoggerService.generateCorrelationId();
    LoggerService.setCorrelationId(correlationId);
    LoggerService.setSessionContext('user_id', user.id);
    LoggerService.setSessionContext('user_email', sanitizeEmail(user.email));
    LoggerService.setSessionContext('session_type', 'restored');
  }
}