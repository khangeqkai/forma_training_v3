import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../../../core/errors/failures.dart';

/// The single place that maps a BLE exception to a [DeviceFailure] code.
///
/// Classification goes by exception type and by the platform/code the
/// exception carries, never by searching its message text: flutter_blue_plus
/// words its own timeout "Timed out after 15s", which no keyword search for
/// "timeout" finds.
class BleErrorClassifier {
  BleErrorClassifier._();

  /// Android `BluetoothGatt` status codes with a fixed meaning.
  static const int androidConnectionTimeout = 8;
  static const int androidPeerTerminated = 19;
  static const int androidLocalTerminated = 22;

  /// `CBError` codes on iOS / macOS.
  static const int appleOperationCancelled = 5;
  static const int appleConnectionTimeout = 6;
  static const int applePeripheralDisconnected = 7;
  static const int appleNotConnected = 3;
  static const int appleUnknownDevice = 12;

  static DeviceFailure connection(Object error) {
    if (error is DeviceFailure) return error;
    if (error is TimeoutException) return _timeout;
    if (error is FlutterBluePlusException) {
      return _connectionFromFbp(error);
    }
    return DeviceFailure('Failed to connect to device: $error', 'connection_error');
  }

  /// Null when the device was already disconnected: not an error.
  static DeviceFailure? disconnection(Object error) {
    if (error is DeviceFailure) return error;
    if (error is TimeoutException) return _disconnectTimeout;
    if (error is FlutterBluePlusException) {
      if (error.platform == ErrorPlatform.fbp) {
        if (error.code == FbpErrorCode.deviceIsDisconnected.index) return null;
        if (error.code == FbpErrorCode.timeout.index) return _disconnectTimeout;
      }
      if (error.platform == ErrorPlatform.apple &&
          error.code == appleNotConnected) {
        return null;
      }
      if (error.platform == ErrorPlatform.apple &&
          error.code == appleConnectionTimeout) {
        return _disconnectTimeout;
      }
      if (error.platform == ErrorPlatform.android) {
        return const DeviceFailure('GATT disconnection error', 'gatt_error');
      }
    }
    return DeviceFailure(
        'Failed to disconnect device: $error', 'disconnection_error');
  }

  static const DeviceFailure _timeout = DeviceFailure(
      'Connection timed out - device may be too far away',
      'connection_timeout');
  static const DeviceFailure _disconnectTimeout =
      DeviceFailure('Disconnection timed out', 'disconnection_timeout');
  static const DeviceFailure _disconnected = DeviceFailure(
      'Device disconnected during connection attempt', 'device_disconnected');
  static const DeviceFailure _gatt = DeviceFailure(
      'GATT connection error - device may be busy or out of range',
      'gatt_error');

  static DeviceFailure _connectionFromFbp(FlutterBluePlusException e) {
    final code = e.code;
    switch (e.platform) {
      case ErrorPlatform.fbp:
        if (code == FbpErrorCode.timeout.index) return _timeout;
        if (code == FbpErrorCode.deviceIsDisconnected.index ||
            code == FbpErrorCode.connectionCanceled.index) {
          return _disconnected;
        }
        if (code == FbpErrorCode.adapterIsOff.index) {
          return const DeviceFailure(
              'Bluetooth is disabled', 'bluetooth_disabled');
        }
        if (code == FbpErrorCode.createBondFailed.index ||
            code == FbpErrorCode.userRejected.index) {
          return const DeviceFailure('Pairing failed', 'pairing_failed');
        }
        if (code == FbpErrorCode.serviceNotFound.index ||
            code == FbpErrorCode.characteristicNotFound.index) {
          return _gatt;
        }
      case ErrorPlatform.android:
        if (code == androidConnectionTimeout) return _timeout;
        if (code == androidPeerTerminated || code == androidLocalTerminated) {
          return _disconnected;
        }
        return _gatt;
      case ErrorPlatform.apple:
        if (code == appleConnectionTimeout) return _timeout;
        if (code == applePeripheralDisconnected ||
            code == appleOperationCancelled) {
          return _disconnected;
        }
        if (code == appleUnknownDevice) {
          return const DeviceFailure(
              'Device not found or not available', 'device_not_found');
        }
        return _gatt;
      case ErrorPlatform.linux:
      case ErrorPlatform.web:
        break;
    }
    return DeviceFailure('Failed to connect to device: $e', 'connection_error');
  }
}
