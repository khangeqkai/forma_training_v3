import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Manages app lifecycle events and coordinates with training mode lifecycle
class AppLifecycleManager {
  AppLifecycleManager(Ref ref);

  bool _isTrainingActive = false;
  String _currentTrainingType = '';

  // Callback for stopping training when app goes to background
  Function()? _onStopTraining;

  /// Called when app goes to background/inactive state
  Future<void> onAppPaused() async {
    if (_isTrainingActive && _onStopTraining != null) {
      // Only stop training for endurance mode - max pull handles its own pause
      if (_currentTrainingType == 'endurance') {
        try {
          // Stop endurance training and preserve session when app goes to background
          await _onStopTraining!();
        } catch (e) {
          // Handle error silently
        }
      }
      // Max pull training handles its own background pause logic
    }

    // Disable screen wake lock when app is paused
    await _disableWakeLock();
  }

  /// Called when app resumes from background
  Future<void> onAppResumed() async {
    // Simple approach: if there was active training, user will see save page when they return
    // No complex logic needed - the save page handles everything
  }

  /// Called when training mode starts - enables wake lock
  Future<void> onTrainingStarted(String deviceId, {String trainingType = ''}) async {
    _isTrainingActive = true;
    _currentTrainingType = trainingType;
    await _enableWakeLock();
  }

  /// Called when training mode stops - disables wake lock
  Future<void> onTrainingStopped() async {
    _isTrainingActive = false;
    _currentTrainingType = '';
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

  /// Set callback function to avoid circular dependencies
  void setCallbacks({
    required Function() onStopTraining,
  }) {
    _onStopTraining = onStopTraining;
  }

  /// Cleanup resources
  Future<void> dispose() async {
    await _disableWakeLock();
    _isTrainingActive = false;
    _currentTrainingType = '';
  }
}
