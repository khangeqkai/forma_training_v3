import '../../domain/entities/auth_state.dart';
import '../../../../core/services/logger_service.dart';

class AuthAttemptTracker {
  static AuthState trackFailedAttempt(AuthState currentState, String attemptType) {
    final now = DateTime.now();
    
    if (attemptType == 'otp') {
      final newState = currentState.copyWith(
        failedOtpAttempts: currentState.failedOtpAttempts + 1,
        lastFailedAttemptTime: now,
      );
      
      // Auto-reset OTP after 5 failed attempts
      if (newState.failedOtpAttempts >= 5) {
        LoggerService.logBusinessEvent(
          event: 'auth_flow_auto_reset',
          feature: 'auth',
          result: 'security_limit_reached',
          context: {
            'failed_otp_attempts': newState.failedOtpAttempts,
            'attempt_type': attemptType,
            'reason': 'too_many_otp_attempts',
          },
        );
        return resetToEmailInput(newState);
      }
      
      return newState;
    } else if (attemptType == 'email') {
      return currentState.copyWith(
        failedEmailAttempts: currentState.failedEmailAttempts + 1,
        lastFailedAttemptTime: now,
      );
    }
    
    return currentState;
  }
  
  static AuthState resetToEmailInput(AuthState currentState) {
    LoggerService.logUserAction(
      action: 'auth_flow_reset',
      feature: 'auth',
      context: {
        'current_step': currentState.currentStep.name,
        'failed_otp_attempts': currentState.failedOtpAttempts,
        'reason': 'user_requested_reset',
      },
    );
    
    return currentState.copyWith(
      currentStep: AuthStep.emailInput,
      error: null,
      otpCountdown: 60,
      canResendOtp: false,
      failedOtpAttempts: 0,
    );
  }
  
  static void logMultipleFailedAttempts({
    required String email,
    required int failedAttempts,
    required bool willResetFlow,
  }) {
    LoggerService.logBusinessEvent(
      event: 'security_multiple_failed_otp_attempts',
      feature: 'auth',
      result: 'security_concern',
      context: {
        'email': email,
        'failed_attempts': failedAttempts,
        'will_reset_flow': willResetFlow,
      },
    );
  }
}