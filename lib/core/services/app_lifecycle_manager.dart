
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Manages app lifecycle events and coordinates with training mode lifecycle
class AppLifecycleManager {
  AppLifecycleManager(Ref ref);
  
  bool _isTrainingActive = false;
  String? _activeDeviceId;
  bool _wasPausedByLifecycle = false; // Track if training was paused by app lifecycle
  
  // Callback for accessing TrainingModeController to avoid circular dependency
  Function(String deviceId)? _onResumeTraining;
  Function()? _onPauseTraining;
  
  /// Called when app goes to background/inactive state
  Future<void> onAppPaused() async {
    if (_isTrainingActive && _activeDeviceId != null && _onPauseTraining != null) {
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
    if (_wasPausedByLifecycle && _activeDeviceId != null && _onResumeTraining != null) {
      try {
        await _onResumeTraining!(_activeDeviceId!);
        
        // Re-enable wake lock for active training
        await _enableWakeLock();
        
        // Clear the pause flag since we've resumed
        _wasPausedByLifecycle = false;
      } catch (e) {
        // Handle error silently
      }
    }
  }
  
  /// Called when training mode starts - enables wake lock
  Future<void> onTrainingStarted(String deviceId) async {
    _isTrainingActive = true;
    _activeDeviceId = deviceId;
    
    await _enableWakeLock();
  }
  
  /// Called when training mode stops - disables wake lock  
  Future<void> onTrainingStopped() async {
    _isTrainingActive = false;
    
    // Only clear device ID if NOT paused by lifecycle (so we can resume)
    if (!_wasPausedByLifecycle) {
      _activeDeviceId = null;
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
  }) {
    _onResumeTraining = onResumeTraining;
    _onPauseTraining = onPauseTraining;
  }
  
  /// Reset lifecycle pause flag when training is manually stopped
  void resetLifecyclePauseFlag() {
    _wasPausedByLifecycle = false;
  }
  
  /// Cleanup resources
  Future<void> dispose() async {
    await _disableWakeLock();
    _isTrainingActive = false;
    _activeDeviceId = null;
  }
}