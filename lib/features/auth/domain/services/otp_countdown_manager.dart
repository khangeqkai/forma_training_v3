import 'dart:async';
import '../../domain/entities/auth_state.dart';
import '../../../../core/services/logger_service.dart';

class OtpCountdownManager {
  Timer? _countdownTimer;
  
  void startCountdown({
    required Function(AuthState) onStateUpdate,
    required AuthState initialState,
  }) {
    LoggerService.info('OtpCountdownManager: Starting OTP countdown timer');
    cancelCountdown();
    
    var currentState = initialState.copyWith(otpCountdown: 60, canResendOtp: false);
    onStateUpdate(currentState);
    
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final newCountdown = currentState.otpCountdown - 1;
      
      if (newCountdown <= 0) {
        LoggerService.info('OtpCountdownManager: OTP countdown completed');
        timer.cancel();
        currentState = currentState.copyWith(otpCountdown: 0, canResendOtp: true);
        onStateUpdate(currentState);
      } else {
        currentState = currentState.copyWith(otpCountdown: newCountdown);
        onStateUpdate(currentState);
      }
    });
  }
  
  void cancelCountdown() {
    if (_countdownTimer != null) {
      LoggerService.info('OtpCountdownManager: Cancelling countdown timer');
      _countdownTimer!.cancel();
      _countdownTimer = null;
    }
  }
  
  void dispose() {
    cancelCountdown();
  }
}