import '../../domain/entities/auth_state.dart';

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
    return currentState.copyWith(
      currentStep: AuthStep.emailInput,
      error: null,
      otpCountdown: 60,
      canResendOtp: false,
      failedOtpAttempts: 0,
    );
  }
  
}