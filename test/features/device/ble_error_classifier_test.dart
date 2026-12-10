import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/data/services/ble_error_classifier.dart';
import 'package:forma_training/features/device/presentation/controllers/managers/ble_error_handler.dart';

void main() {
  test('the real flutter_blue_plus connect timeout is a retryable timeout', () {
    // Exactly what FlutterBluePlus throws: its text says "Timed out", not
    // "timeout".
    final error = FlutterBluePlusException(ErrorPlatform.fbp, 'connect',
        FbpErrorCode.timeout.index, 'Timed out after 15s');
    final failure = BleErrorClassifier.connection(error);
    expect(failure.code, 'connection_timeout');
    expect(BleErrorHandler.shouldRetryConnection(failure), isTrue);
  });

  test('platform codes map without reading the message', () {
    FlutterBluePlusException fbp(ErrorPlatform p, int c) =>
        FlutterBluePlusException(p, 'connect', c, 'x');
    expect(
        BleErrorClassifier.connection(fbp(ErrorPlatform.android, 8)).code,
        'connection_timeout');
    expect(
        BleErrorClassifier.connection(fbp(ErrorPlatform.android, 133)).code,
        'gatt_error');
    expect(BleErrorClassifier.connection(fbp(ErrorPlatform.apple, 6)).code,
        'connection_timeout');
    expect(
        BleErrorClassifier.connection(
                fbp(ErrorPlatform.fbp, FbpErrorCode.adapterIsOff.index))
            .code,
        'bluetooth_disabled');
    expect(
        BleErrorClassifier.connection(
                fbp(ErrorPlatform.fbp, FbpErrorCode.deviceIsDisconnected.index))
            .code,
        'device_disconnected');
  });

  test('a message containing words does not decide the code', () {
    expect(BleErrorClassifier.connection(StateError('timeout gatt')).code,
        'connection_error');
    expect(BleErrorClassifier.connection(TimeoutException('x')).code,
        'connection_timeout');
  });

  test('disconnecting an already disconnected device is not an error', () {
    final error = FlutterBluePlusException(ErrorPlatform.fbp, 'disconnect',
        FbpErrorCode.deviceIsDisconnected.index, 'Device is disconnected');
    expect(BleErrorClassifier.disconnection(error), isNull);
    final timeout = FlutterBluePlusException(ErrorPlatform.fbp, 'disconnect',
        FbpErrorCode.timeout.index, 'Timed out after 15s');
    expect(BleErrorClassifier.disconnection(timeout)!.code,
        'disconnection_timeout');
  });
}
