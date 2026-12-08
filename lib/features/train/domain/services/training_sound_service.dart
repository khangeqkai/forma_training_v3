import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Service for managing training-related sound effects
/// This is a singleton that lives for the app lifetime - do not dispose
class TrainingSoundService {
  static final TrainingSoundService _instance = TrainingSoundService._internal();
  factory TrainingSoundService() => _instance;
  TrainingSoundService._internal();

  static const String _restCompleteSound =
      'Sounds/456162__bwg2020__correct-2.wav';

  /// Where [_restCompleteSound] has faded below -60 dB (it ends at 1.41 s).
  /// The unlock plays from here: a real play the browser counts, with nothing
  /// to hear. Re-measure if the sound file changes.
  static const Duration _silentTailStart = Duration(milliseconds: 1300);

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isUnlocking = false;

  /// Web only: make training sounds audible in browsers.
  ///
  /// Browsers (iPhone browsers strictly) only let a page start audio from
  /// inside a user's tap, and training sounds fire from timers. A tap
  /// therefore starts and immediately stops the sound once, which unlocks the
  /// browser's audio element for later timer-driven plays. The element is
  /// kept alive (ReleaseMode.stop) because a re-created one is locked again,
  /// and for the same reason the unlock must use the real sound's file: a
  /// different file makes the player build a new element.
  ///
  /// The unlock is silent: it plays only the clip's silent tail, at volume 0
  /// where the browser honours volume (iPhone browsers ignore it).
  ///
  /// Taps that focus a text field are skipped: starting audio while the
  /// on-screen keyboard is opening makes iPhone browsers close the keyboard.
  ///
  /// Call once at app start. Does nothing on native platforms.
  void unlockOnFirstUserGesture() {
    if (!kIsWeb) return;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_handlePointerEvent);
  }

  void _handlePointerEvent(PointerEvent event) {
    // Pointer-up, not pointer-down: browsers count the end of a touch as the
    // user gesture, not its start.
    if (event is! PointerUpEvent || _isUnlocking) return;
    // Focus moves in a microtask after the tap is handled, so look at it one
    // microtask later. This still runs inside the browser's tap handling.
    scheduleMicrotask(() => scheduleMicrotask(_unlockUnlessTyping));
  }

  void _unlockUnlessTyping() {
    final focusedContext = FocusManager.instance.primaryFocus?.context;
    final isTyping =
        focusedContext?.findAncestorWidgetOfExactType<EditableText>() != null;
    if (isTyping || _isUnlocking) return;
    _isUnlocking = true;
    unawaited(_unlockWebAudio());
  }

  Future<void> _unlockWebAudio() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.stop);
      await _audioPlayer.play(
        AssetSource(_restCompleteSound),
        volume: 0,
        position: _silentTailStart,
      );
      await _audioPlayer.stop();
      GestureBinding.instance.pointerRouter
          .removeGlobalRoute(_handlePointerEvent);
    } catch (e) {
      // The browser refused this gesture; the route stays for the next tap.
      debugPrint('Error unlocking web audio, retrying on next tap: $e');
    } finally {
      _isUnlocking = false;
    }
  }

  /// Play the correct sound effect for rest between sets completion
  Future<void> playRestBetweenSetsCompleteSound() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(
        AssetSource(_restCompleteSound),
        volume: 1,
        mode: PlayerMode.lowLatency,
      );
    } catch (e) {
      debugPrint('Error playing rest complete sound: $e');
    }
  }

  // Note: No dispose method - this singleton lives for the app lifetime
}
