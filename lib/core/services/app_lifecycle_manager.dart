import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Manages app lifecycle events and coordinates with training mode lifecycle
class AppLifecycleManager {
  AppLifecycleManager(Ref ref);

  bool _isTrainingActive = false;
  String? _activeDeviceId;
  String? _activeTrainingType; // Track the training type for proper resume handling
  bool _wasPausedByLifecycle =
      false; // Track if training was paused by app lifecycle
  DateTime? _backgroundTimestamp; // Track when app went to background
  static const Duration deviceSleepThreshold = Duration(seconds: 150); // 2.5 minutes

  // Callback for accessing TrainingModeController to avoid circular dependency
  Function(String deviceId)? _onResumeTraining;
  Function()? _onPauseTraining;
  Function(String deviceId, String trainingType)? _onDeviceSleptWhileInBackground;

  /// Called when app goes to background/inactive state
  Future<void> onAppPaused() async {
    // Only set timestamp if not already set (prevent duplicate calls from overwriting)
    if (_backgroundTimestamp == null) {
      _backgroundTimestamp = DateTime.now();
    }
    
    if (_isTrainingActive &&
        _activeDeviceId != null &&
        _onPauseTraining != null) {
      try {
        // Mark that training was paused by lifecycle before stopping
        _wasPausedByLifecycle = true;
        await _onPauseTraining!();
      } catch (e) {
        _wasPausedByLifecycle = false; // Reset on failure
      }
    }

    // Disable screen wake lock when app is paused
    await _disableWakeLock();
  }

  /// Called when app resumes from background
  Future<void> onAppResumed() async {
    if (_wasPausedByLifecycle &&
        _activeDeviceId != null) {
      
      // Calculate how long app was in background
      final backgroundDuration = _backgroundTimestamp != null 
          ? DateTime.now().difference(_backgroundTimestamp!)
          : Duration.zero;
      
      // Check if device likely went to sleep while in background
      if (backgroundDuration > deviceSleepThreshold) {
        // Device probably went to sleep - handle accordingly
        if (_onDeviceSleptWhileInBackground != null && _activeTrainingType != null) {
          try {
            await _onDeviceSleptWhileInBackground!(_activeDeviceId!, _activeTrainingType!);
          } catch (e) {
            // Handle error silently
          }
        }
        
        // Clear lifecycle state since we're not resuming normally
        _wasPausedByLifecycle = false;
        _backgroundTimestamp = null;
      } else {
        // Device should still be awake - try to resume normally
        if (_onResumeTraining != null) {
          try {
            await _onResumeTraining!(_activeDeviceId!);

            // Re-enable wake lock for active training
            await _enableWakeLock();

            // Clear the pause flag since we've resumed
            _wasPausedByLifecycle = false;
            _backgroundTimestamp = null;
          } catch (e) {
            // If resume fails, might be because device actually did go to sleep
            // Fall back to device sleep handling
            if (_onDeviceSleptWhileInBackground != null && _activeTrainingType != null) {
              try {
                await _onDeviceSleptWhileInBackground!(_activeDeviceId!, _activeTrainingType!);
              } catch (e2) {
                // Handle error silently
              }
            }
            _wasPausedByLifecycle = false;
            _backgroundTimestamp = null;
          }
        }
      }
    }
  }

  /// Called when training mode starts - enables wake lock
  Future<void> onTrainingStarted(String deviceId, {String trainingType = ''}) async {
    _isTrainingActive = true;
    _activeDeviceId = deviceId;
    _activeTrainingType = trainingType;

    await _enableWakeLock();
  }

  /// Called when training mode stops - disables wake lock
  Future<void> onTrainingStopped() async {
    _isTrainingActive = false;

    // Only clear device ID and training type if NOT paused by lifecycle (so we can resume)
    if (!_wasPausedByLifecycle) {
      _activeDeviceId = null;
      _activeTrainingType = null;
    }

    await _disableWakeLock();
  }

  /// Enable screen wake lock to prevent sleep during training
  Future<void> _enableWakeLock() async {
    try {
      if (!await WakelockPlus.enabled) {
        await WakelockPlus.enable();
      }
    } catch (e) {
      // Handle error silently
    }
  }

  /// Disable screen wake lock when training is not active
  Future<void> _disableWakeLock() async {
    try {
      if (await WakelockPlus.enabled) {
        await WakelockPlus.disable();
      }
    } catch (e) {
      // Handle error silently
    }
  }

  /// Set callback functions to avoid circular dependencies
  void setCallbacks({
    required Function(String deviceId) onResumeTraining,
    required Function() onPauseTraining,
    required Function(String deviceId, String trainingType) onDeviceSleptWhileInBackground,
  }) {
    _onResumeTraining = onResumeTraining;
    _onPauseTraining = onPauseTraining;
    _onDeviceSleptWhileInBackground = onDeviceSleptWhileInBackground;
  }

  /// Reset lifecycle pause flag when training is manually stopped
  void resetLifecyclePauseFlag() {
    _wasPausedByLifecycle = false;
    _backgroundTimestamp = null;
  }

  /// Get current background duration (for debugging)
  Duration? get currentBackgroundDuration {
    return _backgroundTimestamp != null 
        ? DateTime.now().difference(_backgroundTimestamp!)
        : null;
  }

  /// Check if device is likely asleep based on background duration
  bool get isDeviceLikelyAsleep {
    final duration = currentBackgroundDuration;
    return duration != null && duration > deviceSleepThreshold;
  }

  /// Cleanup resources
  Future<void> dispose() async {
    await _disableWakeLock();
    _isTrainingActive = false;
    _activeDeviceId = null;
    _activeTrainingType = null;
    _backgroundTimestamp = null;
  }
}
