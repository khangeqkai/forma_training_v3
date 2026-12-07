// Browser-only tests for the Web Bluetooth scan/connect path.
//
// Run with: flutter test --platform chrome test/features/device/data/web_bluetooth_scan_test.dart
//
// `navigator.bluetooth` is replaced with a scripted fake so the real
// flutter_blue_plus web backend and the app's WebBluetoothBridge run
// unmodified against it.
@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/features/device/core/ble_constants.dart';
import 'package:forma_training/features/device/core/web_bluetooth_failure_codes.dart';
import 'package:forma_training/features/device/data/models/ble_device_model.dart';
import 'package:forma_training/features/device/data/services/ble_connection_manager.dart';
import 'package:forma_training/features/device/data/services/ble_scanner.dart';
import 'package:forma_training/features/device/domain/services/ota_ble_service.dart';

const _fakeBluetoothScript = r'''
(() => {
  const listeners = {};
  const device = {
    id: 'fake-device-id',
    name: 'Forma#TEST',
    addEventListener(type, fn) { (listeners[type] ||= []).push(fn); },
    removeEventListener() {},
    gatt: {
      connected: false,
      connect() { this.connected = true; return Promise.resolve(this); },
      disconnect() { this.connected = false; },
    },
  };
  const state = {
    device,
    mode: 'pick',
    lastOptions: null,
    fireDisconnect() {
      device.gatt.connected = false;
      (listeners['gattserverdisconnected'] || []).forEach((fn) => fn({ target: device }));
    },
  };
  window.__fakeBle = state;
  Object.defineProperty(navigator, 'bluetooth', {
    configurable: true,
    value: {
      getAvailability: () => Promise.resolve(true),
      requestDevice(options) {
        state.lastOptions = JSON.stringify(options);
        if (state.mode === 'cancel') {
          return Promise.reject(new DOMException(
            'User cancelled the requestDevice() chooser.', 'NotFoundError'));
        }
        return Promise.resolve(device);
      },
    },
  });
})();
''';

JSObject get _fake => globalContext.getProperty<JSObject>('__fakeBle'.toJS);

void _setMode(String mode) => _fake.setProperty('mode'.toJS, mode.toJS);

void _setDeviceName(String name) => _fake
    .getProperty<JSObject>('device'.toJS)
    .setProperty('name'.toJS, name.toJS);

void main() {
  setUpAll(() {
    FlutterBluePlus.setLogLevel(LogLevel.none);
    globalContext.callMethod<JSAny?>('eval'.toJS, _fakeBluetoothScript.toJS);
  });

  setUp(() {
    _setMode('pick');
    _setDeviceName('Forma#TEST');
  });

  test('dismissing the browser picker reports that no device was selected',
      () async {
    _setMode('cancel');

    await expectLater(
      BleScanner().scanForDevices(),
      emitsError(isA<DeviceFailure>().having(
        (f) => f.code,
        'code',
        WebBluetoothFailureCodes.deviceNotSelected,
      )),
    );
  });

  test('picking a device yields it and requests every service the app uses',
      () async {
    final results = await BleScanner().scanForDevices().toList();

    expect(results, hasLength(1));
    expect(results.single, hasLength(1));
    final BleDeviceModel device = results.single.single;
    expect(device.id, 'fake-device-id');
    expect(device.name, 'Forma#TEST');

    final options = _fake.getProperty<JSString>('lastOptions'.toJS).toDart;
    expect(options, contains(BleConstants.customServiceUuid));
    expect(options, contains(OtaBleService.otaServiceUuid));
    expect(options, contains('0000180f-0000-1000-8000-00805f9b34fb'));
    expect(options, contains('0000180a-0000-1000-8000-00805f9b34fb'));
    expect(options, isNot(contains('acceptAllDevices')));
  });

  test('a picked device that is not a Forma device is rejected', () async {
    _setDeviceName('SomeHeadphones');

    await expectLater(
      BleScanner().scanForDevices(),
      emitsError(isA<DeviceFailure>().having(
        (f) => f.code,
        'code',
        WebBluetoothFailureCodes.notFormaDevice,
      )),
    );
  });

  test('a device-side disconnect reaches the connection state stream',
      () async {
    await BleScanner().scanForDevices().toList();

    final manager = BleConnectionManager();
    await manager.connectToDevice('fake-device-id');
    expect(BluetoothDevice.fromId('fake-device-id').isConnected, isTrue);

    final states = <bool>[];
    final sub = manager
        .watchConnectionState('fake-device-id')
        .listen((device) => states.add(device.isConnected));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(states, contains(true));

    _fake.callMethod<JSAny?>('fireDisconnect'.toJS);
    await Future<void>.delayed(const Duration(milliseconds: 200));

    expect(states.last, isFalse);
    expect(BluetoothDevice.fromId('fake-device-id').isConnected, isFalse);

    await sub.cancel();
    manager.dispose();
  });
}
