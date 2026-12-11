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
///
/// Lifecycle events arrive without waiting for each other (a tab hidden and
/// shown again within a moment), so changes to the lock run one at a time
/// and each applies the latest wish, not the one it was started with.
class AppLifecycleManager {
  AppLifecycleManager(Ref ref);

  bool _isTrainingActive = false;

  /// Whether the screen should be kept on right now.
  bool _keepScreenOn = false;

  /// The lock change under way; the next one waits for it.
  Future<void> _applying = Future.value();

  /// Called when the app leaves the foreground: the screen may lock.
  Future<void> onAppPaused() => _setKeepScreenOn(false);

  /// Called when the app comes back: keep the screen on again if a session
  /// is still running.
  Future<void> onAppResumed() => _setKeepScreenOn(_isTrainingActive);

  /// Called when training mode starts - keeps the screen on.
  Future<void> onTrainingStarted(String deviceId, {String trainingType = ''}) {
    _isTrainingActive = true;
    return _setKeepScreenOn(true);
  }

  /// Called when training mode stops - lets the screen lock.
  Future<void> onTrainingStopped() {
    _isTrainingActive = false;
    return _setKeepScreenOn(false);
  }

  /// Whether the screen is being kept on. False when the browser or system
  /// refused, so the user can be told the screen may lock and pause the
  /// session.
  Future<bool> isScreenKeptOn() async {
    try {
      return await readScreenLock();
    } catch (e) {
      debugPrint('⚠️ [AppLifecycleManager] Could not read the screen lock: $e');
      return false;
    }
  }

  /// Whether the platform is keeping the screen on.
  @protected
  Future<bool> readScreenLock() => WakelockPlus.enabled;

  /// Ask the platform to keep the screen on, or to let it lock.
  @protected
  Future<void> writeScreenLock(bool keepOn) =>
      WakelockPlus.toggle(enable: keepOn);

  Future<void> _setKeepScreenOn(bool keepOn) {
    _keepScreenOn = keepOn;
    return _applying = _applying.then((_) => _applyScreenLock());
  }

  /// A refusal is logged and training goes on: some browsers do not allow
  /// keeping the screen on. [isScreenKeptOn] tells the user, and the session
  /// pauses properly if the screen locks.
  Future<void> _applyScreenLock() async {
    final keepOn = _keepScreenOn;
    try {
      if (await readScreenLock() != keepOn) {
        await writeScreenLock(keepOn);
      }
    } catch (e) {
      debugPrint(keepOn
          ? '⚠️ [AppLifecycleManager] Could not keep the screen on: $e'
          : '⚠️ [AppLifecycleManager] Could not release the screen lock: $e');
    }
  }

  /// Cleanup resources
  Future<void> dispose() {
    _isTrainingActive = false;
    return _setKeepScreenOn(false);
  }
}
