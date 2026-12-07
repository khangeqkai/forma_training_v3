/// Non-web stand-in for the browser Bluetooth bridge.
///
/// Every member throws: callers must guard with `kIsWeb`, and reaching this
/// on a native platform is a programming error, not a recoverable state.
class WebBluetoothBridge {
  WebBluetoothBridge._();

  static bool get isApiAvailable =>
      throw UnsupportedError('WebBluetoothBridge is only available on web');

  static void installDisconnectHook(
    void Function(String deviceId) onDisconnected,
  ) =>
      throw UnsupportedError('WebBluetoothBridge is only available on web');
}
