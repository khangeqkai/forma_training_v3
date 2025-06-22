import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;
import '../../domain/entities/auth_state.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/send_otp_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../providers/auth_providers.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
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
    
    final result = await _sendOtpUsecase(email);
    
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
          error: _getErrorMessage(failure),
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
        
        // Get error message before incrementing attempts (for accurate count)
        final errorMessage = _getErrorMessage(failure);
        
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
          failedOtpAttempts: 0,
          failedEmailAttempts: 0,
          lastFailedAttemptTime: null,
          rateLimitUntil: null,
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
  
  String _getErrorMessage(Failure failure) {
    LoggerService.debug('AuthController: Converting failure to user message - Code: ${failure.code}, Message: ${failure.message}');
    
    switch (failure.code) {
      // Email validation errors
      case 'email_address_invalid':
      case 'invalid_email':
      case 'email_address_invalid_format':
        return 'Please enter a valid email address';
      
      // Account status errors
      case 'email_not_confirmed':
        return 'Please check your email and verify your account';
      case 'account_locked':
      case 'user_disabled':
        return 'Account temporarily locked for security. Try again later';
      case 'signup_disabled':
        return 'New registrations are temporarily unavailable';
      
      // OTP specific errors
      case 'invalid_credentials':
      case 'invalid_otp':
      case 'otp_invalid':
        return _getOtpErrorMessage();
      case 'otp_expired':
      case 'token_expired':
        return 'Code expired. Tap "Resend" for a new one';
      case 'otp_used':
      case 'token_used':
        return 'Code already used. Request a new verification code';
      case 'weak_password':
        return 'Please choose a stronger password';
      case 'email_address_not_authorized':
        return 'This email address is not authorized';
      
      // Rate limiting errors
      case 'too_many_requests':
      case 'rate_limit_exceeded':
        return _getRateLimitMessage(failure.message);
      case 'email_rate_limit_exceeded':
        return 'Too many email requests. Please wait before requesting another code';
      
      // Network and connection errors
      case 'network_error':
      case 'connection_failed':
      case 'fetch_error':
        return 'Connection problem. Please check your internet and try again';
      case 'timeout':
      case 'request_timeout':
        return 'Request timed out. Please try again';
      
      // Server errors
      case 'server_error':
      case 'internal_error':
      case 'service_unavailable':
        return 'Service temporarily unavailable. Please try again in a moment';
      case 'maintenance_mode':
        return 'System maintenance in progress. Please try again in a few minutes';
      
      // Email delivery issues
      case 'email_delivery_failed':
      case 'email_send_failed':
        return 'Having trouble sending the code? Check your spam folder or try a different email';
      
      // Session errors
      case 'session_expired':
      case 'invalid_session':
        return 'Session expired. Please start over';
      
      default:
        return 'Unable to complete request. Please try again';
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

  void restoreAuthenticatedUser(User supabaseUser) async {
    LoggerService.info('AuthController: Restoring authenticated user from Supabase session');
    
    final user = UserEntity(
      id: supabaseUser.id,
      email: supabaseUser.email!,
      phone: supabaseUser.phone,
      emailConfirmedAt: supabaseUser.emailConfirmedAt != null 
          ? DateTime.tryParse(supabaseUser.emailConfirmedAt!) 
          : null,
      lastSignInAt: supabaseUser.lastSignInAt != null 
          ? DateTime.tryParse(supabaseUser.lastSignInAt!) 
          : null,
    );
    
    await _restoreUserEntity(user);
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