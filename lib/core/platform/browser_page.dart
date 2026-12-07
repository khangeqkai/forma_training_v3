// Browser page features with no Flutter equivalent (storage persistence,
// the leave-page warning). Web only: guard every call with `kIsWeb`.
export 'browser_page_stub.dart'
    if (dart.library.js_interop) 'browser_page_web.dart';
