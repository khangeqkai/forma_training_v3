import '../../domain/entities/auth_state.dart';

class AuthAttemptTracker {
  /// Failure codes meaning the server checked the code and refused it.
  static const _rejectedCodeFailures = {'invalid_otp', 'otp_expired', 'otp_used'};

  static bool isRejectedCode(String? failureCode) =>
      _rejectedCodeFailures.contains(failureCode);

  static AuthState trackFailedAttempt(
      AuthState currentState, String attemptType) {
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
