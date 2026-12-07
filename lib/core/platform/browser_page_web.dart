import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('navigator')
external JSObject get _navigator;

@JS('window')
external JSObject get _window;

/// Direct access to browser page features Flutter does not expose.
class BrowserPage {
  BrowserPage._();

  static int _leaveWarningHolders = 0;

  static final JSFunction _beforeUnloadListener = ((JSObject event) {
    // Both are needed: current browsers act on preventDefault, older ones
    // on returnValue. The browser shows its own fixed wording.
    event.callMethod<JSAny?>('preventDefault'.toJS);
    event.setProperty('returnValue'.toJS, ''.toJS);
  }).toJS;

  /// Asks the browser to keep this site's storage (the local database) out
  /// of automatic eviction. Returns whether the browser agreed.
  ///
  /// Throws if the browser has no Storage API.
  static Future<bool> requestPersistentStorage() async {
    final storage = _navigator.getProperty<JSAny?>('storage'.toJS);
    if (!storage.isDefinedAndNotNull ||
        !(storage as JSObject).has('persist')) {
      throw StateError('This browser has no persistent storage API');
    }
    final granted =
        await storage.callMethod<JSPromise<JSBoolean>>('persist'.toJS).toDart;
    return granted.toDart;
  }

  /// Makes the browser ask "Leave site?" before a reload or tab close.
  /// Stays on until every holder has called [releaseLeaveWarning].
  static void holdLeaveWarning() {
    if (_leaveWarningHolders++ == 0) {
      _window.callMethod<JSAny?>(
        'addEventListener'.toJS,
        'beforeunload'.toJS,
        _beforeUnloadListener,
      );
    }
  }

  static void releaseLeaveWarning() {
    if (_leaveWarningHolders == 0) {
      throw StateError('releaseLeaveWarning called without a matching hold');
    }
    if (--_leaveWarningHolders == 0) {
      _window.callMethod<JSAny?>(
        'removeEventListener'.toJS,
        'beforeunload'.toJS,
        _beforeUnloadListener,
      );
    }
  }
}
