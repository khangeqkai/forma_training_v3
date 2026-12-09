// Short sound effects through the browser's Web Audio API. Web only: guard
// every call with `kIsWeb`.
export 'web_audio_sound_stub.dart'
    if (dart.library.js_interop) 'web_audio_sound_web.dart';
