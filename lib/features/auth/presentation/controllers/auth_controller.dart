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
          error: null,
        );
        _startOtpCountdown();
      },
    );
  }
  
  Future<void> verifyOtp(String otp) async {
    final email = state.email;
    if (email == null) {
      LoggerService.error('AuthController: Cannot verify OTP - email is null');
      state = state.copyWith(error: 'Email is required for OTP verification');
      return;
    }
    
    LoggerService.info('AuthController: User attempting to verify OTP for $email');
    state = state.copyWith(isLoading: true, error: null);
    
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
        LoggerService.info('AuthController: OTP verified successfully for user ${user.id}');
        _cancelCountdownTimer();
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          currentStep: AuthStep.authenticated,
          user: user,
          error: null,
        );
      },
    );
  }
  
  Future<void> signOut() async {
    LoggerService.info('AuthController: User requested sign out');
    state = state.copyWith(isLoading: true, error: null);
    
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
        // Explicitly reset to initial state with all defaults
        state = const AuthState(
          isLoading: false,
          isAuthenticated: false,
          currentStep: AuthStep.emailInput,
          user: null,
          email: null,
          error: null,
          otpCountdown: 60,
          canResendOtp: false,
        );
      },
    );
  }
  
  void resetToEmailInput() {
    LoggerService.info('AuthController: Resetting to email input step');
    _cancelCountdownTimer();
    state = state.copyWith(
      currentStep: AuthStep.emailInput,
      error: null,
      otpCountdown: 60,
      canResendOtp: false,
    );
  }
  
  void clearError() {
    LoggerService.debug('AuthController: Clearing error message');
    state = state.copyWith(error: null);
  }
  
  void _startOtpCountdown() {
    LoggerService.debug('AuthController: Starting OTP countdown timer');
    _cancelCountdownTimer(); // Cancel any existing timer
    
    state = state.copyWith(otpCountdown: 60, canResendOtp: false);
    
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final newCountdown = state.otpCountdown - 1;
      
      if (newCountdown <= 0) {
        LoggerService.debug('AuthController: OTP countdown completed');
        timer.cancel();
        state = state.copyWith(otpCountdown: 0, canResendOtp: true);
      } else {
        state = state.copyWith(otpCountdown: newCountdown);
      }
    });
  }
  
  void _cancelCountdownTimer() {
    if (_countdownTimer != null) {
      LoggerService.debug('AuthController: Cancelling countdown timer');
      _countdownTimer!.cancel();
      _countdownTimer = null;
    }
  }
  
  String _getErrorMessage(Failure failure) {
    // Return user-friendly messages for UI
    LoggerService.debug('AuthController: Converting failure to user message - Code: ${failure.code}, Message: ${failure.message}');
    
    switch (failure.code) {
      case 'email_not_confirmed':
        return 'Please check your email and try again';
      case 'too_many_requests':
        return 'Too many requests. Please wait before trying again';
      case 'invalid_credentials':
        return 'Invalid verification code. Please try again';
      case 'otp_expired':
        return 'Verification code has expired. Please request a new one';
      case 'signup_disabled': 
        return 'Sign up is currently disabled';
      case 'email_address_invalid':
        return 'Please enter a valid email address';
      default:
        return 'Something went wrong. Please try again';
    }
  }
  
  void dispose() {
    LoggerService.debug('AuthController: Disposing controller');
    _cancelCountdownTimer();
  }
}