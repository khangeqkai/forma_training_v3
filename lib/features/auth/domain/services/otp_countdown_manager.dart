import 'dart:async';

/// Counts down the seconds until a new code may be sent.
///
/// It reports only the countdown, never a whole auth state: the auth state
/// keeps changing while it runs (verifying, errors, attempt counts), and a
/// snapshot taken at the start would overwrite those changes every tick.
class OtpCountdownManager {
  static const int seconds = 60;

  Timer? _countdownTimer;

  /// Calls [onTick] at once with [seconds], then every second with the
  /// seconds left, ending with 0.
  void startCountdown({required void Function(int secondsLeft) onTick}) {
    cancelCountdown();

    var secondsLeft = seconds;
    onTick(secondsLeft);

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      secondsLeft -= 1;
      if (secondsLeft <= 0) {
        timer.cancel();
        _countdownTimer = null;
        onTick(0);
      } else {
        onTick(secondsLeft);
      }
    });
  }

  void cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  void dispose() {
    cancelCountdown();
  }
}
