import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/auth_state.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/send_otp_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../providers/auth_providers.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/services/error_handler.dart';
import '../../../../core/services/network_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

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
    
    // Check if user is rate limited
    if (_isRateLimited()) {
      final waitTime = _getRateLimitWaitTime();
      state = state.copyWith(
        isLoading: false,
        error: 'Too many attempts. Please wait $waitTime before trying again',
      );
      return;
    }
    
    state = state.copyWith(
      isLoading: true, 
      error: null, 
      email: email,
      failedOtpAttempts: 0, // Reset OTP attempts on new email
    );
    
    try {
      // Execute with timeout handling
      final result = await NetworkService.withTimeout(
        _sendOtpUsecase(email),
        timeout: const Duration(seconds: 30),
        operationName: 'Send OTP',
      );
      
      result.fold(
        (failure) {
          LoggerService.warning('AuthController: Failed to send OTP - ${failure.message}');
          _trackFailedAttempt('email');
          
          // Set rate limit for certain errors
          if (failure.code == 'too_many_requests' || failure.code == 'email_rate_limit_exceeded') {
            _setRateLimit(failure.message);
          }
          
          state = state.copyWith(
            isLoading: false,
            error: ErrorHandler.getFailureMessage(failure),
          );
        },
        (_) {
          LoggerService.info('AuthController: OTP sent successfully, starting countdown');
          state = state.copyWith(
            isLoading: false,
            currentStep: AuthStep.otpVerification,
            error: null,
            failedEmailAttempts: 0, // Reset email attempts on success
          );
          _startOtpCountdown();
        },
      );
    } catch (e, stackTrace) {
      LoggerService.error('AuthController: Exception during send OTP', e, stackTrace);
      final errorMessage = ErrorHandler.getUserFriendlyMessage('unknown', e.toString());
      _trackFailedAttempt('email');
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
    }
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
    
    try {
      // Execute with timeout handling
      final result = await NetworkService.withTimeout(
        _verifyOtpUsecase(email, otp),
        timeout: const Duration(seconds: 20),
        operationName: 'Verify OTP',
      );
      
      result.fold(
        (failure) {
          LoggerService.warning('AuthController: Failed to verify OTP - ${failure.message}');
          
          // Get error message before incrementing attempts (for accurate count)
          final errorMessage = ErrorHandler.getFailureMessage(failure);
          
          // Track failed attempt after getting the message
          _trackFailedAttempt('otp');
          
          state = state.copyWith(
            isLoading: false,
            error: errorMessage,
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
            failedOtpAttempts: 0, // Reset attempts on success
            failedEmailAttempts: 0,
            rateLimitUntil: null,
          );
        },
      );
    } catch (e, stackTrace) {
      LoggerService.error('AuthController: Exception during OTP verification', e, stackTrace);
      final errorMessage = ErrorHandler.getUserFriendlyMessage('unknown', e.toString());
      _trackFailedAttempt('otp');
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
    }
  }
  
  Future<void> signOut() async {
    LoggerService.info('AuthController: User requested sign out');
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // Execute with timeout handling
      final result = await NetworkService.withTimeout(
        _signOutUsecase(),
        timeout: const Duration(seconds: 15),
        operationName: 'Sign Out',
      );
      
      result.fold(
        (failure) {
          LoggerService.warning('AuthController: Failed to sign out - ${failure.message}');
          state = state.copyWith(
            isLoading: false,
            error: ErrorHandler.getFailureMessage(failure),
          );
        },
        (_) {
          LoggerService.info('AuthController: User signed out successfully');
          _cancelCountdownTimer();
          
          // Reset profile controller to clear all user data
          // This prevents stale profile data from being accessible after logout
          ref.read(profileControllerProvider.notifier).reset();
          
          // Explicitly reset auth state to initial values with all defaults
          state = const AuthState(
            isLoading: false,
            isAuthenticated: false,
            currentStep: AuthStep.emailInput,
            user: null,
            email: null,
            error: null,
            otpCountdown: 60,
            canResendOtp: false,
            failedOtpAttempts: 0,
            failedEmailAttempts: 0,
            lastFailedAttemptTime: null,
            rateLimitUntil: null,
          );
        },
      );
    } catch (e, stackTrace) {
      LoggerService.error('AuthController: Exception during sign out', e, stackTrace);
      final errorMessage = ErrorHandler.getUserFriendlyMessage('unknown', e.toString());
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
    }
  }
  
  void resetToEmailInput() {
    LoggerService.info('AuthController: Resetting to email input step');
    _cancelCountdownTimer();
    state = state.copyWith(
      currentStep: AuthStep.emailInput,
      error: null,
      otpCountdown: 60,
      canResendOtp: false,
      failedOtpAttempts: 0,
    );
  }
  
  void clearError() {
    // Clear error state without verbose logging
    state = state.copyWith(error: null);
  }
  
  void _startOtpCountdown() {
    LoggerService.info('AuthController: Starting OTP countdown timer');
    _cancelCountdownTimer(); // Cancel any existing timer
    
    state = state.copyWith(otpCountdown: 60, canResendOtp: false);
    
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final newCountdown = state.otpCountdown - 1;
      
      if (newCountdown <= 0) {
        LoggerService.info('AuthController: OTP countdown completed');
        timer.cancel();
        state = state.copyWith(otpCountdown: 0, canResendOtp: true);
      } else {
        state = state.copyWith(otpCountdown: newCountdown);
      }
    });
  }
  
  void _cancelCountdownTimer() {
    if (_countdownTimer != null) {
      LoggerService.info('AuthController: Cancelling countdown timer');
      _countdownTimer!.cancel();
      _countdownTimer = null;
    }
  }
  
  
  String _getOtpErrorMessage() {
    final attempts = state.failedOtpAttempts + 1; // +1 because we increment after this is called
    if (attempts >= 3) {
      return 'Code incorrect. Check your email for the 6-digit verification code';
    } else if (attempts == 2) {
      return 'Code incorrect. ${6 - attempts} attempts remaining';
    }
    return 'Incorrect code. Please try again';
  }
  
  String _getRateLimitMessage(String? originalMessage) {
    final waitTime = _extractWaitTime(originalMessage);
    if (waitTime != null) {
      return 'Too many attempts. Please wait $waitTime before trying again';
    }
    
    // Check if we have rate limit info in state
    final rateLimitUntil = state.rateLimitUntil;
    if (rateLimitUntil != null) {
      final remaining = rateLimitUntil.difference(DateTime.now()).inMinutes;
      if (remaining > 0) {
        return 'Too many attempts. Please wait $remaining minute${remaining > 1 ? 's' : ''} before trying again';
      }
    }
    
    return 'Too many attempts. Please wait a few minutes before trying again';
  }
  
  String? _extractWaitTime(String? message) {
    if (message == null) return null;
    
    // Try to extract wait time from Supabase error messages
    final patterns = [
      RegExp(r'(\d+)\s*minutes?'),
      RegExp(r'(\d+)\s*seconds?'),
      RegExp(r'(\d+)\s*mins?'),
      RegExp(r'(\d+)\s*secs?'),
    ];
    
    for (final pattern in patterns) {
      final match = pattern.firstMatch(message.toLowerCase());
      if (match != null) {
        final number = match.group(1);
        if (message.toLowerCase().contains('minute') || message.toLowerCase().contains('min')) {
          return '$number minute${number != '1' ? 's' : ''}';
        } else {
          return '$number second${number != '1' ? 's' : ''}';
        }
      }
    }
    
    return null;
  }
  
  void _trackFailedAttempt(String attemptType) {
    final now = DateTime.now();
    
    if (attemptType == 'otp') {
      state = state.copyWith(
        failedOtpAttempts: state.failedOtpAttempts + 1,
        lastFailedAttemptTime: now,
      );
      
      // Auto-reset OTP after 5 failed attempts
      if (state.failedOtpAttempts >= 5) {
        LoggerService.warning('AuthController: Too many OTP attempts, resetting to email input');
        resetToEmailInput();
      }
    } else if (attemptType == 'email') {
      state = state.copyWith(
        failedEmailAttempts: state.failedEmailAttempts + 1,
        lastFailedAttemptTime: now,
      );
    }
  }
  
  bool _isRateLimited() {
    final rateLimitUntil = state.rateLimitUntil;
    if (rateLimitUntil == null) return false;
    
    return DateTime.now().isBefore(rateLimitUntil);
  }
  
  String _getRateLimitWaitTime() {
    final rateLimitUntil = state.rateLimitUntil;
    if (rateLimitUntil == null) return 'a few minutes';
    
    final remaining = rateLimitUntil.difference(DateTime.now());
    if (remaining.inMinutes > 0) {
      final minutes = remaining.inMinutes;
      return '$minutes minute${minutes > 1 ? 's' : ''}';
    } else if (remaining.inSeconds > 0) {
      final seconds = remaining.inSeconds;
      return '$seconds second${seconds > 1 ? 's' : ''}';
    }
    
    return 'a few seconds';
  }
  
  void _setRateLimit(String? errorMessage) {
    // Try to extract rate limit duration from error message
    DateTime rateLimitUntil;
    
    if (errorMessage?.toLowerCase().contains('minute') == true) {
      final minutes = _extractNumberFromMessage(errorMessage!, 'minute');
      rateLimitUntil = DateTime.now().add(Duration(minutes: minutes ?? 5));
    } else if (errorMessage?.toLowerCase().contains('second') == true) {
      final seconds = _extractNumberFromMessage(errorMessage!, 'second');
      rateLimitUntil = DateTime.now().add(Duration(seconds: seconds ?? 60));
    } else {
      // Default rate limit based on attempt count
      final emailAttempts = state.failedEmailAttempts;
      if (emailAttempts >= 5) {
        rateLimitUntil = DateTime.now().add(const Duration(minutes: 15));
      } else if (emailAttempts >= 3) {
        rateLimitUntil = DateTime.now().add(const Duration(minutes: 5));
      } else {
        rateLimitUntil = DateTime.now().add(const Duration(minutes: 2));
      }
    }
    
    state = state.copyWith(rateLimitUntil: rateLimitUntil);
  }
  
  int? _extractNumberFromMessage(String message, String unit) {
    final pattern = RegExp('(\\d+)\\s*${unit}s?', caseSensitive: false);
    final match = pattern.firstMatch(message);
    return match != null ? int.tryParse(match.group(1)!) : null;
  }

  void restoreAuthenticatedUserEntity(UserEntity user) async {
    LoggerService.info('AuthController: Restoring authenticated user from domain layer');
    await _restoreUserEntity(user);
  }

  Future<void> _restoreUserEntity(UserEntity user) async {
    state = state.copyWith(
      isAuthenticated: true,
      currentStep: AuthStep.authenticated,
      user: user,
      email: user.email,
      isLoading: false,
      error: null,
    );
    
    // Also load the user's profile to restore profile state
    LoggerService.info('AuthController: Loading user profile for restored session');
    try {
      await ref.read(profileControllerProvider.notifier).getProfile(user.id);
    } catch (e) {
      LoggerService.error('AuthController: Failed to load profile during restoration', e);
    }
  }

  void dispose() {
    LoggerService.info('AuthController: Disposing controller');
    _cancelCountdownTimer();
  }
}