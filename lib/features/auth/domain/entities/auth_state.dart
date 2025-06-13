import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_entity.dart';

part 'auth_state.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    @Default(false) bool isLoading,
    @Default(false) bool isAuthenticated,
    @Default(AuthStep.emailInput) AuthStep currentStep,
    UserEntity? user,
    String? email,
    String? error,
    @Default(60) int otpCountdown,
    @Default(false) bool canResendOtp,
    @Default(0) int failedOtpAttempts,
    @Default(0) int failedEmailAttempts,
    DateTime? lastFailedAttemptTime,
    DateTime? rateLimitUntil,
  }) = _AuthState;
}

enum AuthStep {
  emailInput,
  otpVerification,
  authenticated,
}