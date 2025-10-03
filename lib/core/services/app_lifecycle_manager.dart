import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Manages app lifecycle events and coordinates with training mode lifecycle
class AppLifecycleManager {
  AppLifecycleManager(Ref ref);

  /// Called when app goes to background/inactive state
  Future<void> onAppPaused() async {
    // Max pull and other training modes handle their own background pause logic
    // No automatic training stop needed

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
    await _enableWakeLock();
  }

  /// Called when training mode stops - disables wake lock
  Future<void> onTrainingStopped() async {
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

  /// Cleanup resources
  Future<void> dispose() async {
    await _disableWakeLock();
  }
}
