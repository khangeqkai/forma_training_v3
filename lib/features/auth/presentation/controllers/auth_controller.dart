import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/auth_state.dart';
import '../../domain/usecases/send_otp_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../providers/auth_providers.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';

part 'auth_controller.g.dart';

@riverpod
class AuthController extends _$AuthController {
  late final SendOtpUsecase _sendOtpUsecase;
  late final VerifyOtpUsecase _verifyOtpUsecase;
  late final SignOutUsecase _signOutUsecase;
  Timer? _countdownTimer;
  
  @override
  AuthState build() {
    _initUseCases();
    return const AuthState();
  }
  
  void _initUseCases() {
    final repository = ref.read(authRepositoryProvider);
    _sendOtpUsecase = SendOtpUsecase(repository);
    _verifyOtpUsecase = VerifyOtpUsecase(repository);
    _signOutUsecase = SignOutUsecase(repository);
  }
  
  Future<void> sendOtp(String email) async {
    LoggerService.info('AuthController: User requested OTP for $email');
    state = state.copyWith(isLoading: true, error: null, email: email);
    
    final result = await _sendOtpUsecase(email);
    
    result.fold(
      (failure) {
        LoggerService.warning('AuthController: Failed to send OTP - ${failure.message}');
        state = state.copyWith(
          isLoading: false,
          error: _getErrorMessage(failure),
        );
      },
      (_) {
        LoggerService.info('AuthController: OTP sent successfully, starting countdown');
        state = state.copyWith(
          isLoading: false,
          currentStep: AuthStep.otpVerification,
        );
        _startOtpCountdown();
      },
    );
  }
  
  Future<void> verifyOtp(String otp) async {
    LoggerService.info('AuthController: User attempting to verify OTP');
    state = state.copyWith(isLoading: true, error: null);
    
    final email = state.email;
    if (email == null) {
      LoggerService.error('AuthController: No email found in state');
      state = state.copyWith(
        isLoading: false,
        error: 'Session expired. Please start over.',
      );
      return;
    }
    
    final result = await _verifyOtpUsecase(email, otp);
    
    result.fold(
      (failure) {
        LoggerService.warning('AuthController: Failed to verify OTP - ${failure.message}');
        state = state.copyWith(
          isLoading: false,
          error: _getErrorMessage(failure),
        );
      },
      (user) {
        LoggerService.info('AuthController: OTP verified successfully');
        _cancelCountdownTimer();
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          currentStep: AuthStep.authenticated,
          user: user,
        );
      },
    );
  }
  
  Future<void> signOut() async {
    LoggerService.info('AuthController: User signing out');
    state = state.copyWith(isLoading: true);
    
    final result = await _signOutUsecase();
    
    result.fold(
      (failure) {
        LoggerService.warning('AuthController: Failed to sign out - ${failure.message}');
        state = state.copyWith(
          isLoading: false,
          error: _getErrorMessage(failure),
        );
      },
      (_) {
        LoggerService.info('AuthController: User signed out successfully');
        _cancelCountdownTimer();
        state = const AuthState(); // Reset to initial state
      },
    );
  }
  
  void _startOtpCountdown() {
    LoggerService.debug('AuthController: Starting OTP countdown');
    state = state.copyWith(otpCountdown: 60, canResendOtp: false);
    
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final newCountdown = state.otpCountdown - 1;
      
      if (newCountdown <= 0) {
        LoggerService.debug('AuthController: OTP countdown completed');
        timer.cancel();
        state = state.copyWith(canResendOtp: true);
      } else {
        state = state.copyWith(otpCountdown: newCountdown);
      }
    });
  }
  
  void _cancelCountdownTimer() {
    LoggerService.debug('AuthController: Cancelling countdown timer');
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }
  
  String _getErrorMessage(Failure failure) {
    // Return user-friendly messages for UI
    switch (failure.code) {
      case 'email_not_confirmed':
        return 'Please check your email and try again';
      case 'too_many_requests':
        return 'Too many requests. Please wait before trying again';
      case 'invalid_credentials':
        return 'Invalid code. Please try again';
      case 'otp_expired':
        return 'Code has expired. Please request a new one';
      case 'weak_password':
        return 'Password is too weak';
      default:
        return 'Something went wrong. Please try again';
    }
  }
  
  void dispose() {
    _cancelCountdownTimer();
  }
}