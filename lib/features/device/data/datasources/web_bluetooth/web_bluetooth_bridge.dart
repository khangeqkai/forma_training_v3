import 'package:flutter/foundation.dart';
import '../../../../../core/errors/failures.dart';
import '../../../core/web_bluetooth_failure_codes.dart';

export 'web_bluetooth_bridge_stub.dart'
    if (dart.library.js_interop) 'web_bluetooth_bridge_web.dart';

/// Failure for a browser that has no Web Bluetooth API.
///
/// Safari on iPhone/iPad has no Web Bluetooth, so those users are pointed at
/// the Bluefy browser. iPadOS can report itself as a Mac, so the generic
/// message names Bluefy too.
DeviceFailure webBluetoothUnsupportedFailure() {
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return const DeviceFailure(
      'This browser cannot use Bluetooth. Install the free Bluefy browser '
      'from the App Store and open this page in Bluefy to connect your '
      'Forma device.',
      WebBluetoothFailureCodes.unsupported,
    );
  }

  return const DeviceFailure(
    'This browser cannot use Bluetooth. Open this page in Chrome or Edge '
    '(Android, Windows, Mac), or in the Bluefy browser on iPhone and iPad.',
    WebBluetoothFailureCodes.unsupported,
  );
}
