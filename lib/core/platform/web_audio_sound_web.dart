import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

@JS('window')
external JSObject get _window;

@JS('navigator')
external JSObject get _navigator;

/// One short sound played through the Web Audio API.
///
/// An `<audio>` element makes phone browsers treat the page as a media
/// player: the lock screen then shows the site with back, play/pause and
/// forward buttons for as long as the tab is open. A Web Audio buffer is not
/// media, so it plays without any of that.
///
/// Browsers only start audio from a user's tap. [allowFromUserGesture] must
/// therefore run inside tap handling, on every tap: iPhone browsers suspend
/// the audio again after a call, the lock screen or switching apps, and the
/// next tap resumes it. Timer-driven [play] calls then work in between.
class WebAudioSound {
  WebAudioSound(this._loadBytes);

  final Future<Uint8List> Function() _loadBytes;

  JSObject? _context;
  Future<JSObject>? _decoded;

  /// Lets later [play] calls be heard. Call from inside a user's tap.
  void allowFromUserGesture() {
    final context = _context ??= _createContext();
    if (_state(context) != 'running') {
      // Not awaited: resume() must be called inside the tap, and its result
      // only matters to the next play().
      context.callMethod<JSPromise<JSAny?>>('resume'.toJS);
      // Older iPhone browsers also need a sound started inside the tap.
      _startSilentFrame(context);
    }
    // A failed load is retried on the next tap rather than kept.
    _decoded ??= _decode(context).catchError((Object error) {
      _decoded = null;
      throw error;
    })
      // Reported by the play() that awaits it, not as an uncaught error.
      ..ignore();
  }

  /// Plays the sound now, or not at all: throws when no tap has allowed
  /// audio yet, or the browser has suspended it since (it resumes on the
  /// next tap). A sound is never held back to play later.
  Future<void> play() async {
    final context = _context;
    final decoded = _decoded;
    if (context == null || decoded == null) {
      throw StateError('The browser has not allowed sound yet: it needs a '
          'tap on the page first');
    }
    final buffer = await decoded;
    if (_state(context) != 'running') {
      // Not awaited: a browser can hold resume() until the next tap, which
      // would play this sound late, at a moment it no longer means anything.
      // The sound is skipped instead; the next tap turns audio back on.
      context.callMethod<JSPromise<JSAny?>>('resume'.toJS);
      throw StateError('The browser has paused sound (state '
          '"${_state(context)}"); the next tap on the page turns it back on');
    }
    final source = context.callMethod<JSObject>('createBufferSource'.toJS);
    source.setProperty('buffer'.toJS, buffer);
    source.callMethod<JSAny?>(
        'connect'.toJS, context.getProperty<JSObject>('destination'.toJS));
    source.callMethod<JSAny?>('start'.toJS, 0.toJS);
  }

  JSObject _createContext() {
    _useSoundSession();
    final constructor = _window.getProperty<JSAny?>('AudioContext'.toJS) ??
        _window.getProperty<JSAny?>('webkitAudioContext'.toJS);
    if (constructor == null) {
      throw UnsupportedError('This browser has no Web Audio API');
    }
    return (constructor as JSFunction).callAsConstructor<JSObject>();
  }

  /// iPhone browsers otherwise treat Web Audio as background sound that the
  /// silent switch mutes. "playback" keeps training sounds audible with the
  /// switch on, as the `<audio>` element was. Only newer browsers have this.
  void _useSoundSession() {
    final session = _navigator.getProperty<JSAny?>('audioSession'.toJS);
    if (session.isDefinedAndNotNull) {
      (session as JSObject).setProperty('type'.toJS, 'playback'.toJS);
    }
  }

  String _state(JSObject context) =>
      context.getProperty<JSString>('state'.toJS).toDart;

  void _startSilentFrame(JSObject context) {
    final buffer = context.callMethod<JSObject>(
        'createBuffer'.toJS, 1.toJS, 1.toJS, 22050.toJS);
    final source = context.callMethod<JSObject>('createBufferSource'.toJS);
    source.setProperty('buffer'.toJS, buffer);
    source.callMethod<JSAny?>(
        'connect'.toJS, context.getProperty<JSObject>('destination'.toJS));
    source.callMethod<JSAny?>('start'.toJS, 0.toJS);
  }

  Future<JSObject> _decode(JSObject context) async {
    final bytes = await _loadBytes();
    // decodeAudioData takes (and detaches) a buffer holding only the file.
    final copy = Uint8List.fromList(bytes);
    return context
        .callMethod<JSPromise<JSObject>>(
            'decodeAudioData'.toJS, copy.buffer.toJS)
        .toDart;
  }
}
