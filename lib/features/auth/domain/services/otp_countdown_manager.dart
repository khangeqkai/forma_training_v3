import 'dart:async';
import '../../domain/entities/auth_state.dart';

class OtpCountdownManager {
  Timer? _countdownTimer;

  void startCountdown({
    required Function(AuthState) onStateUpdate,
    required AuthState initialState,
  }) {
    cancelCountdown();

    var currentState =
        initialState.copyWith(otpCountdown: 60, canResendOtp: false);
    onStateUpdate(currentState);

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final newCountdown = currentState.otpCountdown - 1;

      if (newCountdown <= 0) {
        timer.cancel();
        currentState =
            currentState.copyWith(otpCountdown: 0, canResendOtp: true);
        onStateUpdate(currentState);
      } else {
        currentState = currentState.copyWith(otpCountdown: newCountdown);
        onStateUpdate(currentState);
      }
    });
  }

  void cancelCountdown() {
    if (_countdownTimer != null) {
      _countdownTimer!.cancel();
      _countdownTimer = null;
    }
  }

  void dispose() {
    cancelCountdown();
  }
}
