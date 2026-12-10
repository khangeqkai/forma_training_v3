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
import '../providers/auth_providers.dart';
import '../../../../core/services/error_handler.dart';
import '../../../../core/services/network_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

part 'auth_controller.g.dart';

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  late final SendOtpUsecase _sendOtpUsecase;
  late final VerifyOtpUsecase _verifyOtpUsecase;
  late final SignOutUsecase _signOutUsecase;
  final OtpCountdownManager _countdownManager = OtpCountdownManager();

  /// Identifies the latest send / verify request. Back to the email step
  /// abandons both: the screen stops waiting, and a late failure of an
  /// abandoned request must not overwrite the email step.
  int _sendRequest = 0;
  int _verifyRequest = 0;

  @override
  AuthState build() {
    _initUseCases();

    // The session can end without the app signing out (refresh token revoked
    // or expired). Show the sign-in screen at once instead of waiting for the
    // next resume.
    final sessionEnded = ref
        .read(authRepositoryProvider)
        .sessionEnded
        .listen((_) => _handleSessionEnded());
    ref.onDispose(sessionEnded.cancel);
    ref.onDispose(_countdownManager.dispose);

    return const AuthState();
  }

  void _handleSessionEnded() {
    if (!state.isAuthenticated) return;
    _countdownManager.cancelCountdown();
    state = const AuthState();
  }

  void _initUseCases() {
    final repository = ref.read(authRepositoryProvider);
    _sendOtpUsecase = SendOtpUsecase(repository);
    _verifyOtpUsecase = VerifyOtpUsecase(repository);
    _signOutUsecase = SignOutUsecase(repository);
  }

  Future<void> sendOtp(String email) async {
    // Check if user is rate limited
    if (AuthRateLimiter.isRateLimited(state)) {
      final waitTime = AuthRateLimiter.getRateLimitWaitTime(state);

      state = state.copyWith(
        isLoading: false,
        error: 'Too many attempts. Please wait $waitTime before trying again',
      );
      return;
    }

    final request = ++_sendRequest;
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
      // Abandoned (Back, or a newer send): nothing here is wanted any more.
      if (request != _sendRequest) return;

      result.fold(
        (failure) {
          state = AuthAttemptTracker.trackFailedAttempt(state, 'email');

          // Set rate limit for certain errors
          if (failure.code == 'too_many_requests' ||
              failure.code == 'email_rate_limit_exceeded') {
            final rateLimitUntil =
                AuthRateLimiter.setRateLimit(state, failure.message);
            state = state.copyWith(rateLimitUntil: rateLimitUntil);
          }

          state = state.copyWith(
            isLoading: false,
            error: ErrorHandler.getFailureMessage(failure),
          );
        },
        (_) {
          state = state.copyWith(
            isLoading: false,
            currentStep: AuthStep.otpVerification,
            error: null,
            failedEmailAttempts: 0, // Reset email attempts on success
          );
          _startOtpCountdown();
        },
      );
    } catch (e) {
      if (request != _sendRequest) return;
      final errorMessage =
          ErrorHandler.getUserFriendlyMessage('unknown', e.toString());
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
      state = state.copyWith(error: 'Email is required for OTP verification');
      return;
    }

    final request = ++_verifyRequest;
    state = state.copyWith(isLoading: true, error: null);

    try {
      // No timeout: giving up the wait doesn't stop the sign-in. gotrue
      // still sets the session and the sync connects as this user, so a
      // "timed out" error would show failure for a sign-in that happens
      // (and the code is already used). The network layer's own errors and
      // the database preparation end this call.
      final result = await _verifyOtpUsecase(email, otp);

      result.fold(
        (failure) {
          // Back abandoned this verify: its failure says nothing about the
          // email step now showing. (A late success still counts: gotrue has
          // set the session, so the user is signed in.)
          if (request != _verifyRequest) return;

          // Get error message before incrementing attempts (for accurate count)
          final errorMessage = ErrorHandler.getFailureMessage(failure);

          // Only a rejected code counts toward the reset to the email step:
          // a network error says nothing about the code, which may still work
          if (AuthAttemptTracker.isRejectedCode(failure.code)) {
            state = AuthAttemptTracker.trackFailedAttempt(state, 'otp');
          }

          state = state.copyWith(
            isLoading: false,
            error: errorMessage,
          );
        },
        (user) {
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
    } catch (e) {
      if (request != _verifyRequest) return;
      final errorMessage =
          ErrorHandler.getUserFriendlyMessage('unknown', e.toString());
      state = AuthAttemptTracker.trackFailedAttempt(state, 'otp');
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
    }
  }

  /// Number of local changes still waiting to upload. Signing out deletes
  /// them, so ask before signing out when this is above zero.
  Future<int> unsyncedChangeCount() async {
    final result = await _signOutUsecase.unsyncedChangeCount();
    return result.fold((failure) => throw failure, (count) => count);
  }

  /// Signs out and clears this device's data. Fails (sets [AuthState.error])
  /// when changes are still waiting to upload, unless
  /// [discardUnsyncedChanges] is true.
  ///
  /// Returns the error shown to the user, or null once signed out. The
  /// caller's widget is usually gone by then, so it can't read [state].
  Future<String?> signOut({required bool discardUnsyncedChanges}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // No timeout here: clearing the device must finish; only the server
      // call is bounded (powersync.serverSignOutTimeout)
      final result =
          await _signOutUsecase(discardUnsyncedChanges: discardUnsyncedChanges);

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: ErrorHandler.getFailureMessage(failure),
          );
        },
        (_) {
          _countdownManager.cancelCountdown();
          // Providers holding user data watch the user id (see
          // currentUserIdProvider), so clearing the user resets them.
          state = const AuthState();
        },
      );
      return state.error;
    } catch (e) {
      final errorMessage =
          ErrorHandler.getUserFriendlyMessage('unknown', e.toString());
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      return errorMessage;
    }
  }

  void resetToEmailInput() {
    // Abandon a send or verify still waiting, and stop showing it as loading
    _sendRequest++;
    _verifyRequest++;
    state = AuthAttemptTracker.resetToEmailInput(state).copyWith(isLoading: false);
    _countdownManager.cancelCountdown();
  }

  void clearError() {
    // Clear error state without verbose logging
    state = state.copyWith(error: null);
  }

  void _startOtpCountdown() {
    _countdownManager.startCountdown(
      onTick: (secondsLeft) => state = state.copyWith(
        otpCountdown: secondsLeft,
        canResendOtp: secondsLeft == 0,
      ),
    );
  }

  void restoreAuthenticatedUserEntity(UserEntity user) async {
    await _restoreUserEntity(user);
  }

  Future<void> _restoreUserEntity(UserEntity user) async {
    // A resume or refocus finds the same user already restored: loading the
    // profile again would swap its card for a spinner and refetch what is
    // shown. Load only for a different user or when no profile is loaded.
    final sameUser = state.isAuthenticated && state.user?.id == user.id;
    final profileState = ref.read(profileControllerProvider);
    final profileLoaded = profileState.profile?.userId == user.id;
    if (sameUser && (profileLoaded || profileState.isLoading)) return;

    state = state.copyWith(
      isAuthenticated: true,
      currentStep: AuthStep.authenticated,
      user: user,
      email: user.email,
      isLoading: false,
      error: null,
    );

    // Also load the user's profile to restore profile state
    try {
      await ref.read(profileControllerProvider.notifier).getProfile(user.id);
    } catch (e) {
      // Profile loading failed - continue without throwing
    }
  }

  void clearAuthenticationState() {
    _countdownManager.cancelCountdown();
    state = const AuthState();
  }
}
