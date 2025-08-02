import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_sleep_state_entity.freezed.dart';
part 'device_sleep_state_entity.g.dart';

/// Entity representing the device sleep timer state for countdown functionality
/// Uses a fixed 150-second (2.5 minute) timer to avoid BLE read complexity
@freezed
class DeviceSleepState with _$DeviceSleepState {
  const factory DeviceSleepState({
    /// Duration of the device's sleep timer (fixed at 150 seconds)
    required Duration deviceSleepTimer,
    
    /// Timestamp when the stop command was sent to the device
    required DateTime stopCommandTimestamp,
    
    /// Whether the back button should be available for navigation
    required bool isBackButtonAvailable,
    
    /// Remaining time before back button becomes disabled (75% threshold)
    required Duration remainingBackButtonTime,
    
    /// Total time window where back button is allowed (75% of sleep timer)
    required Duration allowedBackButtonWindow,
  }) = _DeviceSleepState;

  factory DeviceSleepState.fromJson(Map<String, dynamic> json) =>
      _$DeviceSleepStateFromJson(json);
}

/// Extension for DeviceSleepState calculations
extension DeviceSleepStateCalculations on DeviceSleepState {
  /// Calculate the current state based on the current time
  DeviceSleepState calculateCurrentState() {
    final now = DateTime.now();
    final timeSinceStop = now.difference(stopCommandTimestamp);
    final remainingWindow = allowedBackButtonWindow - timeSinceStop;
    
    return copyWith(
      isBackButtonAvailable: remainingWindow.inMilliseconds > 0,
      remainingBackButtonTime: remainingWindow.inMilliseconds > 0 
          ? remainingWindow 
          : Duration.zero,
    );
  }
  
  /// Create initial state when stop command is sent
  static DeviceSleepState createInitialState({
    required Duration deviceSleepTimer,
    required DateTime stopTimestamp,
  }) {
    final allowedWindow = Duration(
      milliseconds: (deviceSleepTimer.inMilliseconds * 0.75).round(),
    );
    
    return DeviceSleepState(
      deviceSleepTimer: deviceSleepTimer,
      stopCommandTimestamp: stopTimestamp,
      isBackButtonAvailable: true,
      remainingBackButtonTime: allowedWindow,
      allowedBackButtonWindow: allowedWindow,
    );
  }
}