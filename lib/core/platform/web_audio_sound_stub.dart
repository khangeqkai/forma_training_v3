import 'dart:typed_data';

/// Non-web stand-in for [WebAudioSound].
///
/// Every member throws: callers must guard with `kIsWeb`, and reaching this
/// on a native platform is a programming error, not a recoverable state.
class WebAudioSound {
  WebAudioSound(Future<Uint8List> Function() loadBytes);

  void allowFromUserGesture() =>
      throw UnsupportedError('WebAudioSound is only available on web');

  Future<void> play() =>
      throw UnsupportedError('WebAudioSound is only available on web');
}
