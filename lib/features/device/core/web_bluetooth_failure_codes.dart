/// Failure codes raised by the browser (Web Bluetooth) BLE path.
///
/// Each failure carrying one of these codes has a message that is already
/// the exact instruction the user needs, so it is shown verbatim.
class WebBluetoothFailureCodes {
  WebBluetoothFailureCodes._();

  /// Browser without Web Bluetooth (e.g. Safari on iPhone).
  static const String unsupported = 'web_bluetooth_unsupported';

  /// The user dismissed the browser's device picker.
  static const String deviceNotSelected = 'web_device_not_selected';

  /// The browser refused or failed to open its device picker.
  static const String requestFailed = 'web_bluetooth_request_failed';

  /// The picked device is not a Forma device.
  static const String notFormaDevice = 'web_device_not_forma';

  /// Firmware updates are not offered in the browser.
  static const String otaUnsupported = 'web_ota_unsupported';

  static const Set<String> all = {
    unsupported,
    deviceNotSelected,
    requestFailed,
    notFormaDevice,
    otaUnsupported,
  };
}
