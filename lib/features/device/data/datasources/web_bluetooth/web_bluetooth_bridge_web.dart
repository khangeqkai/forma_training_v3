import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('navigator')
external JSObject get _navigator;

/// Direct access to the browser's Web Bluetooth API for the two things the
/// flutter_blue_plus web backend does not provide: an availability check that
/// works in every Web Bluetooth browser (including Bluefy), and notification
/// of device-initiated disconnects.
class WebBluetoothBridge {
  WebBluetoothBridge._();

  static bool _hookInstalled = false;

  static JSObject? get _bluetooth {
    final value = _navigator.getProperty<JSAny?>('bluetooth'.toJS);
    return value.isDefinedAndNotNull ? value as JSObject : null;
  }

  /// Whether this browser exposes `navigator.bluetooth`.
  static bool get isApiAvailable => _bluetooth != null;

  /// Wraps `navigator.bluetooth.requestDevice` so every device the user picks
  /// reports `gattserverdisconnected` to [onDisconnected] with its device id.
  ///
  /// flutter_blue_plus_web never listens for that event, so without this a
  /// device that sleeps, powers off, or walks out of range stays "connected"
  /// forever. Must run before the first `requestDevice` call.
  ///
  /// Throws if the API is missing or the browser refuses the wrapper.
  static void installDisconnectHook(
    void Function(String deviceId) onDisconnected,
  ) {
    if (_hookInstalled) return;

    final bluetooth = _bluetooth;
    if (bluetooth == null) {
      throw StateError('Web Bluetooth API is not available in this browser');
    }

    final original = bluetooth.getProperty<JSFunction>('requestDevice'.toJS);

    JSObject attachListener(JSObject device) {
      final deviceId = device.getProperty<JSString>('id'.toJS).toDart;
      device.callMethod<JSAny?>(
        'addEventListener'.toJS,
        'gattserverdisconnected'.toJS,
        ((JSAny? _) => onDisconnected(deviceId)).toJS,
      );
      return device;
    }

    // Chain with the promise's own `then` so a rejection (picker cancelled,
    // Bluetooth off) reaches the caller untouched.
    JSAny? requestDevice(JSAny? options) {
      final promise = original.callAsFunction(bluetooth, options) as JSObject;
      return promise.callMethod<JSAny?>('then'.toJS, attachListener.toJS);
    }

    final wrapper = requestDevice.toJS;
    bluetooth.setProperty('requestDevice'.toJS, wrapper);

    final installed = bluetooth.getProperty<JSAny?>('requestDevice'.toJS);
    if (!wrapper.strictEquals(installed).toDart) {
      throw StateError(
        'This browser does not allow monitoring Bluetooth disconnects',
      );
    }

    _hookInstalled = true;
  }
}
