import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/auth_state.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/send_otp_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../../domain/services/auth_rate_limiter.dart';
import '../../domain/services/auth_attempt_tracker.dart';
import '../../domain/services/otp_countdown_manager.dart';
import '../../domain/services/auth_logger.dart';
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
  final OtpCountdownManager _countdownManager = OtpCountdownManager();
  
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
    AuthLogger.logOtpRequestInitiated(email);
    
    // Check if user is rate limited
    if (AuthRateLimiter.isRateLimited(state)) {
      final waitTime = AuthRateLimiter.getRateLimitWaitTime(state);
      
      AuthRateLimiter.logRateLimitEnforced(
        email: AuthLogger.sanitizeEmail(email),
        state: state,
        waitTime: waitTime,
      );
      
      state = state.copyWith(
        isLoading: false,
        error: 'Too many attempts. Please wait $waitTime before trying again',
      );
      return;
    }
    
    AuthLogger.logAuthenticationFlowStarted(email, state.failedEmailAttempts);
    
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
              'email': AuthLogger.sanitizeEmail(email),
              'error_code': failure.code,
              'error_message': failure.message,
              'failed_attempts': state.failedEmailAttempts + 1,
            },
          );
          
          state = AuthAttemptTracker.trackFailedAttempt(state, 'email');
          
          // Set rate limit for certain errors
          if (failure.code == 'too_many_requests' || failure.code == 'email_rate_limit_exceeded') {
            final rateLimitUntil = AuthRateLimiter.setRateLimit(state, failure.message);
            state = state.copyWith(rateLimitUntil: rateLimitUntil);
            
            AuthRateLimiter.logRateLimitTriggered(
              email: AuthLogger.sanitizeEmail(email),
              errorCode: failure.code,
              waitTime: AuthRateLimiter.getRateLimitWaitTime(state),
            );
          }
          
          state = state.copyWith(
            isLoading: false,
            error: ErrorHandler.getFailureMessage(failure),
          );
        },
        (_) {
          AuthLogger.logOtpRequestCompleted(email);
          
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
          'email': AuthLogger.sanitizeEmail(email),
          'operation': 'network_timeout_or_exception',
        },
      );
      
      final errorMessage = ErrorHandler.getUserFriendlyMessage('unknown', e.toString());
      state = AuthAttemptTracker.trackFailedAttempt(state, 'email');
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
    
    AuthLogger.logOtpVerificationAttempted(email, otp, state.failedOtpAttempts);
    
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
          AuthLogger.logOtpVerificationFailed(email, failure.code, failure.message, state.failedOtpAttempts + 1, otp.length);
          
          // Get error message before incrementing attempts (for accurate count)
          final errorMessage = ErrorHandler.getFailureMessage(failure);
          
          // Track failed attempt after getting the message
          state = AuthAttemptTracker.trackFailedAttempt(state, 'otp');
          
          // Log security event for multiple failed attempts
          if (state.failedOtpAttempts >= 3) {
            AuthAttemptTracker.logMultipleFailedAttempts(
              email: AuthLogger.sanitizeEmail(email),
              failedAttempts: state.failedOtpAttempts,
              willResetFlow: state.failedOtpAttempts >= 5,
            );
          }
          
          state = state.copyWith(
            isLoading: false,
            error: errorMessage,
          );
        },
        (user) {
          AuthLogger.logAuthenticationCompleted(user, state.failedOtpAttempts + 1);
          
          _countdownManager.cancelCountdown();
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
          'email': AuthLogger.sanitizeEmail(email),
          'otp_length': otp.length,
          'operation': 'network_timeout_or_exception',
        },
      );
      
      final errorMessage = ErrorHandler.getUserFriendlyMessage('unknown', e.toString());
      state = AuthAttemptTracker.trackFailedAttempt(state, 'otp');
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
    }
  }
  
  Future<void> signOut() async {
    final userId = state.user?.id;
    final userEmail = state.user?.email;
    
    AuthLogger.logSignOutInitiated(userId, userEmail);
    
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
              'user_email': userEmail != null ? AuthLogger.sanitizeEmail(userEmail) : null,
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
          AuthLogger.logUserSessionEnded(userId, userEmail, state.user?.lastSignInAt);
          
          _countdownManager.cancelCountdown();
          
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
          'user_email': userEmail != null ? AuthLogger.sanitizeEmail(userEmail) : null,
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
    state = AuthAttemptTracker.resetToEmailInput(state);
    _countdownManager.cancelCountdown();
  }
  
  void clearError() {
    // Clear error state without verbose logging
    state = state.copyWith(error: null);
  }
  
  void _startOtpCountdown() {
    _countdownManager.startCountdown(
      onStateUpdate: (newState) => state = newState,
      initialState: state,
    );
  }
  
  
  
  
  
  
  
  
  
  

  void restoreAuthenticatedUserEntity(UserEntity user) async {
    AuthLogger.logUserSessionRestored(user);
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
    _countdownManager.dispose();
  }
  
}