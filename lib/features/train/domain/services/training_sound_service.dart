import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/platform/web_audio_sound.dart';

/// Service for managing training-related sound effects
/// This is a singleton that lives for the app lifetime - do not dispose
class TrainingSoundService {
  static final TrainingSoundService _instance = TrainingSoundService._internal();
  factory TrainingSoundService() => _instance;
  TrainingSoundService._internal();

  static const String _restCompleteSound =
      'Sounds/456162__bwg2020__correct-2.wav';

  /// Native only. Created on first use so the web build never makes an
  /// `<audio>` element (see [_webSound]).
  late final AudioPlayer _audioPlayer = AudioPlayer();

  /// Web only. Plays through Web Audio, not an `<audio>` element: phone
  /// browsers show a page that used one as a media player on the lock screen
  /// (back, play/pause, forward) for as long as the tab stays open.
  late final WebAudioSound _webSound = WebAudioSound(() async {
    final data = await rootBundle.load('assets/$_restCompleteSound');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  });

  /// Web only: make training sounds audible in browsers.
  ///
  /// Browsers only let a page start audio from inside a user's tap, and
  /// training sounds fire from timers. Every tap therefore allows audio
  /// again: iPhone browsers suspend it after a call, the lock screen or an
  /// app switch, and the next tap (any tap during training) resumes it.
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
    if (event is! PointerUpEvent) return;
    // Focus moves in a microtask after the tap is handled, so look at it one
    // microtask later. This still runs inside the browser's tap handling.
    scheduleMicrotask(() => scheduleMicrotask(_allowUnlessTyping));
  }

  void _allowUnlessTyping() {
    final focusedContext = FocusManager.instance.primaryFocus?.context;
    final isTyping =
        focusedContext?.findAncestorWidgetOfExactType<EditableText>() != null;
    if (isTyping) return;
    try {
      _webSound.allowFromUserGesture();
    } catch (e) {
      debugPrint('Error allowing web audio, retrying on next tap: $e');
    }
  }

  /// Play the correct sound effect for rest between sets completion
  Future<void> playRestBetweenSetsCompleteSound() async {
    try {
      if (kIsWeb) {
        await _webSound.play();
        return;
      }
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
