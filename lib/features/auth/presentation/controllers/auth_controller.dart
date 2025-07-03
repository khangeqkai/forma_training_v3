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
    // Generate correlation ID for this authentication journey
    final correlationId = LoggerService.generateCorrelationId();
    LoggerService.setCorrelationId(correlationId);
    LoggerService.setSessionContext('auth_email', _sanitizeEmail(email));
    
    LoggerService.logUserAction(
      action: 'otp_request_initiated',
      feature: 'auth',
      context: {'email': _sanitizeEmail(email)},
      correlationId: correlationId,
    );
    
    // Check if user is rate limited
    if (_isRateLimited()) {
      final waitTime = _getRateLimitWaitTime();
      
      LoggerService.logBusinessEvent(
        event: 'rate_limit_enforced',
        feature: 'auth',
        result: 'blocked',
        context: {
          'email': _sanitizeEmail(email),
          'wait_time': waitTime,
          'failed_attempts': state.failedEmailAttempts,
          'rate_limit_until': state.rateLimitUntil?.toIso8601String(),
        },
      );
      
      state = state.copyWith(
        isLoading: false,
        error: 'Too many attempts. Please wait $waitTime before trying again',
      );
      return;
    }
    
    LoggerService.logBusinessEvent(
      event: 'authentication_flow_started',
      feature: 'auth',
      result: 'initiated',
      context: {
        'email': _sanitizeEmail(email),
        'step': 'otp_request',
        'previous_attempts': state.failedEmailAttempts,
      },
    );
    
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
          LoggerService.logError(
            action: 'otp_request',
            feature: 'auth',
            errorMessage: 'Failed to send OTP',
            error: failure,
            context: {
              'email': _sanitizeEmail(email),
              'error_code': failure.code,
              'error_message': failure.message,
              'failed_attempts': state.failedEmailAttempts + 1,
            },
          );
          
          _trackFailedAttempt('email');
          
          // Set rate limit for certain errors
          if (failure.code == 'too_many_requests' || failure.code == 'email_rate_limit_exceeded') {
            _setRateLimit(failure.message);
            
            LoggerService.logBusinessEvent(
              event: 'rate_limit_triggered',
              feature: 'auth',
              result: 'rate_limited',
              context: {
                'email': _sanitizeEmail(email),
                'error_code': failure.code,
                'rate_limit_duration': _getRateLimitWaitTime(),
              },
            );
          }
          
          state = state.copyWith(
            isLoading: false,
            error: ErrorHandler.getFailureMessage(failure),
          );
        },
        (_) {
          LoggerService.logBusinessEvent(
            event: 'otp_request_completed',
            feature: 'auth',
            result: 'success',
            context: {
              'email': _sanitizeEmail(email),
              'next_step': 'otp_verification',
            },
          );
          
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
      LoggerService.logError(
        action: 'otp_request',
        feature: 'auth',
        errorMessage: 'Exception during OTP request',
        error: e,
        stackTrace: stackTrace,
        context: {
          'email': _sanitizeEmail(email),
          'operation': 'network_timeout_or_exception',
        },
      );
      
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
      LoggerService.logError(
        action: 'verify_otp',
        feature: 'auth',
        errorMessage: 'Cannot verify OTP - email is null',
        context: {'otp_length': otp.length},
      );
      state = state.copyWith(error: 'Email is required for OTP verification');
      return;
    }
    
    LoggerService.logUserAction(
      action: 'otp_verification_attempted',
      feature: 'auth',
      context: {
        'email': _sanitizeEmail(email),
        'otp_length': otp.length,
        'failed_attempts': state.failedOtpAttempts,
      },
    );
    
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
          LoggerService.logBusinessEvent(
            event: 'otp_verification_failed',
            feature: 'auth',
            result: 'failed',
            context: {
              'email': _sanitizeEmail(email),
              'error_code': failure.code,
              'error_message': failure.message,
              'failed_attempts': state.failedOtpAttempts + 1,
              'otp_length': otp.length,
            },
          );
          
          // Get error message before incrementing attempts (for accurate count)
          final errorMessage = ErrorHandler.getFailureMessage(failure);
          
          // Track failed attempt after getting the message
          _trackFailedAttempt('otp');
          
          // Log security event for multiple failed attempts
          if (state.failedOtpAttempts >= 3) {
            LoggerService.logBusinessEvent(
              event: 'security_multiple_failed_otp_attempts',
              feature: 'auth',
              result: 'security_concern',
              context: {
                'email': _sanitizeEmail(email),
                'failed_attempts': state.failedOtpAttempts,
                'will_reset_flow': state.failedOtpAttempts >= 5,
              },
            );
          }
          
          state = state.copyWith(
            isLoading: false,
            error: errorMessage,
          );
        },
        (user) {
          LoggerService.logBusinessEvent(
            event: 'authentication_completed',
            feature: 'auth',
            result: 'success',
            context: {
              'user_id': user.id,
              'user_email': _sanitizeEmail(user.email),
              'authentication_method': 'otp',
              'total_otp_attempts': state.failedOtpAttempts + 1,
              'email_confirmed_at': user.emailConfirmedAt?.toIso8601String(),
            },
          );
          
          // Set user context for subsequent operations
          LoggerService.setSessionContext('user_id', user.id);
          LoggerService.setSessionContext('user_email', _sanitizeEmail(user.email));
          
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
      LoggerService.logError(
        action: 'verify_otp',
        feature: 'auth',
        errorMessage: 'Exception during OTP verification',
        error: e,
        stackTrace: stackTrace,
        context: {
          'email': _sanitizeEmail(email),
          'otp_length': otp.length,
          'operation': 'network_timeout_or_exception',
        },
      );
      
      final errorMessage = ErrorHandler.getUserFriendlyMessage('unknown', e.toString());
      _trackFailedAttempt('otp');
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
    }
  }
  
  Future<void> signOut() async {
    final userId = state.user?.id;
    final userEmail = state.user?.email;
    
    LoggerService.logUserAction(
      action: 'sign_out_initiated',
      feature: 'auth',
      context: {
        'user_id': userId,
        'user_email': userEmail != null ? _sanitizeEmail(userEmail) : null,
      },
    );
    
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
          LoggerService.logError(
            action: 'sign_out',
            feature: 'auth',
            errorMessage: 'Failed to sign out user',
            error: failure,
            context: {
              'user_id': userId,
              'user_email': userEmail != null ? _sanitizeEmail(userEmail) : null,
              'error_code': failure.code,
              'error_message': failure.message,
            },
          );
          
          state = state.copyWith(
            isLoading: false,
            error: ErrorHandler.getFailureMessage(failure),
          );
        },
        (_) {
          LoggerService.logBusinessEvent(
            event: 'user_session_ended',
            feature: 'auth',
            result: 'success',
            context: {
              'user_id': userId,
              'user_email': userEmail != null ? _sanitizeEmail(userEmail) : null,
              'last_sign_in_at': state.user?.lastSignInAt?.toIso8601String(),
            },
          );
          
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
      LoggerService.logError(
        action: 'sign_out',
        feature: 'auth',
        errorMessage: 'Exception during sign out',
        error: e,
        stackTrace: stackTrace,
        context: {
          'user_id': userId,
          'user_email': userEmail != null ? _sanitizeEmail(userEmail) : null,
        },
      );
      
      final errorMessage = ErrorHandler.getUserFriendlyMessage('unknown', e.toString());
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
    }
  }
  
  void resetToEmailInput() {
    LoggerService.logUserAction(
      action: 'auth_flow_reset',
      feature: 'auth',
      context: {
        'current_step': state.currentStep.name,
        'failed_otp_attempts': state.failedOtpAttempts,
        'reason': 'user_requested_reset',
      },
    );
    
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
  
  
  
  
  
  void _trackFailedAttempt(String attemptType) {
    final now = DateTime.now();
    
    if (attemptType == 'otp') {
      state = state.copyWith(
        failedOtpAttempts: state.failedOtpAttempts + 1,
        lastFailedAttemptTime: now,
      );
      
      // Auto-reset OTP after 5 failed attempts
      if (state.failedOtpAttempts >= 5) {
        LoggerService.logBusinessEvent(
          event: 'auth_flow_auto_reset',
          feature: 'auth',
          result: 'security_limit_reached',
          context: {
            'failed_otp_attempts': state.failedOtpAttempts,
            'attempt_type': attemptType,
            'reason': 'too_many_otp_attempts',
          },
        );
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
    LoggerService.logBusinessEvent(
      event: 'user_session_restored',
      feature: 'auth',
      result: 'success',
      context: {
        'user_id': user.id,
        'user_email': _sanitizeEmail(user.email),
        'email_confirmed_at': user.emailConfirmedAt?.toIso8601String(),
      },
    );
    
    // Set session context for restored user
    final correlationId = LoggerService.generateCorrelationId();
    LoggerService.setCorrelationId(correlationId);
    LoggerService.setSessionContext('user_id', user.id);
    LoggerService.setSessionContext('user_email', _sanitizeEmail(user.email));
    LoggerService.setSessionContext('session_type', 'restored');
    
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
    LoggerService.logSystemAction(
      action: 'load_user_profile',
      feature: 'auth',
      context: {'user_id': user.id},
      result: 'initiated',
    );
    
    try {
      await ref.read(profileControllerProvider.notifier).getProfile(user.id);
      
      LoggerService.logSystemAction(
        action: 'load_user_profile',
        feature: 'auth',
        context: {'user_id': user.id},
        result: 'success',
      );
    } catch (e) {
      LoggerService.logError(
        action: 'load_user_profile',
        feature: 'auth',
        errorMessage: 'Failed to load profile during session restoration',
        error: e,
        context: {'user_id': user.id},
      );
    }
  }

  void dispose() {
    LoggerService.info('AuthController: Disposing controller');
    _cancelCountdownTimer();
  }
  
  String _sanitizeEmail(String email) {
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
}