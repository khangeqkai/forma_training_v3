import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen on while a training session runs.
///
/// Leaving the app releases the screen lock (browsers release it themselves
/// when the page is hidden), so it is taken again every time the app comes
/// back while a session is still running. Without that a phone could lock
/// mid-session after the first interruption, which in a browser suspends
/// the page and its Bluetooth stream.
class AppLifecycleManager {
  AppLifecycleManager(Ref ref);

  bool _isTrainingActive = false;

  /// Called when app goes to background/inactive state
  Future<void> onAppPaused() async {
    // Max pull and other training modes handle their own background pause logic
    // No automatic training stop needed

    // Disable screen wake lock when app is paused
    await _disableWakeLock();
  }

  /// Called when app resumes from background
  Future<void> onAppResumed() async {
    if (_isTrainingActive) await _enableWakeLock();
  }

  /// Called when training mode starts - enables wake lock
  Future<void> onTrainingStarted(String deviceId, {String trainingType = ''}) async {
    _isTrainingActive = true;
    await _enableWakeLock();
  }

  /// Called when training mode stops - disables wake lock
  Future<void> onTrainingStopped() async {
    _isTrainingActive = false;
    await _disableWakeLock();
  }

  /// Whether the screen is being kept on. False when the browser or system
  /// refused, so the user can be told the screen may lock and pause the
  /// session.
  Future<bool> isScreenKeptOn() async {
    try {
      return await WakelockPlus.enabled;
    } catch (e) {
      debugPrint('⚠️ [AppLifecycleManager] Could not read the screen lock: $e');
      return false;
    }
  }

  /// Enable screen wake lock to prevent sleep during training.
  ///
  /// A refusal is logged and training goes on: some browsers do not allow
  /// keeping the screen on. [isScreenKeptOn] tells the user, and the session
  /// pauses properly if the screen locks.
  Future<void> _enableWakeLock() async {
    try {
      if (!await WakelockPlus.enabled) {
        await WakelockPlus.enable();
      }
    } catch (e) {
      debugPrint('⚠️ [AppLifecycleManager] Could not keep the screen on: $e');
    }
  }

  /// Disable screen wake lock when training is not active
  Future<void> _disableWakeLock() async {
    try {
      if (await WakelockPlus.enabled) {
        await WakelockPlus.disable();
      }
    } catch (e) {
      debugPrint('⚠️ [AppLifecycleManager] Could not release the screen lock: $e');
    }
  }

  /// Cleanup resources
  Future<void> dispose() async {
    _isTrainingActive = false;
    await _disableWakeLock();
  }
}
