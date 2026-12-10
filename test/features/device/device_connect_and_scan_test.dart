import 'dart:async';

// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/core/utils/either.dart';
import 'package:forma_training/features/device/core/ble_constants.dart';
import 'package:forma_training/features/device/domain/entities/ble_device_entity.dart';
import 'package:forma_training/features/device/domain/repositories/ble_testing_repository.dart';
import 'package:forma_training/features/device/domain/usecases/connect_to_device_usecase.dart';
import 'package:forma_training/features/device/domain/usecases/disconnect_device_usecase.dart';
import 'package:forma_training/features/device/domain/usecases/get_connection_status_usecase.dart';
import 'package:forma_training/features/device/domain/usecases/scan_for_devices_usecase.dart';
import 'package:forma_training/features/device/presentation/controllers/device_controller.dart';
import 'package:forma_training/features/device/presentation/controllers/managers/ble_device_scan_manager.dart';
import 'package:forma_training/features/device/presentation/providers/ble_testing_providers.dart';
import 'package:forma_training/features/device/presentation/providers/device_providers.dart';

const _device = BleDeviceEntity(
  id: 'forma',
  name: 'Forma#1',
  platformName: 'Forma#1',
  rssi: 0,
  isConnectable: true,
  isConnected: false,
);

class _FakeConnect implements ConnectToDeviceUsecase {
  int calls = 0;
  Completer<Either<Failure, void>>? pending;
  Either<Failure, void> Function()? immediate;

  @override
  Future<Either<Failure, void>> call(String deviceId) {
    calls++;
    if (pending != null) return pending!.future;
    return Future.value(immediate!());
  }

  @override
  Stream<BleDeviceEntity> watchConnectionState(String deviceId) =>
      const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeDisconnect implements DisconnectDeviceUsecase {
  int calls = 0;

  @override
  Future<Either<Failure, void>> call(String deviceId) async {
    calls++;
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeStatus implements GetConnectionStatusUsecase {
  @override
  Stream<BleDeviceEntity> call(String deviceId) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeScan implements ScanForDevicesUsecase {
  final controller = StreamController<List<BleDeviceEntity>>();

  /// When set, turning Bluetooth on waits for it (a user at a prompt).
  Completer<void>? bluetoothPrompt;

  @override
  Stream<List<BleDeviceEntity>> call(
          {Duration? timeout, List<String>? serviceUuids}) =>
      controller.stream;

  @override
  Future<Either<Failure, bool>> enableBluetooth() async {
    await bluetoothPrompt?.future;
    return const Right(true);
  }

  @override
  Future<Either<Failure, void>> stopScan() async => const Right(null);

  @override
  Future<Either<Failure, bool>> requestBluetoothPermissions() async =>
      const Right(true);

  @override
  Future<Either<Failure, bool>> requestLocationPermission() async =>
      const Right(true);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Every call fails: the post-connect battery read is not under test.
class _FailingTesting implements BleTestingRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<void>.error(StateError('no BLE in tests'));
}

const _timeout = DeviceFailure('timed out', 'connection_timeout');

ProviderContainer _container(_FakeConnect connect, _FakeDisconnect disconnect) {
  final container = ProviderContainer(overrides: [
    connectToDeviceUsecaseProvider.overrideWithValue(connect),
    disconnectDeviceUsecaseProvider.overrideWithValue(disconnect),
    getConnectionStatusUsecaseProvider.overrideWithValue(_FakeStatus()),
    bleTestingRepositoryProvider.overrideWithValue(_FailingTesting()),
  ]);
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('a connect that times out is retried up to the cap, then fails once',
      () {
    fakeAsync((async) {
      final connect = _FakeConnect()..immediate = () => const Left(_timeout);
      final container = _container(connect, _FakeDisconnect());
      final controller = container.read(deviceControllerProvider.notifier);

      controller.connectToDevice(_device);
      async.elapse(const Duration(minutes: 5));

      final state = container.read(deviceControllerProvider);
      expect(connect.calls, BleConstants.maxRetryAttempts);
      expect(state.connectionStep, BleConnectionStep.error);
      expect(state.isLoading, isFalse);
      expect(state.connectingDevice, isNull);
    });
  });

  test('a slow connect is not failed by a timer of the controller', () {
    fakeAsync((async) {
      final connect = _FakeConnect()..pending = Completer();
      final container = _container(connect, _FakeDisconnect());
      container
          .read(deviceControllerProvider.notifier)
          .connectToDevice(_device);

      async.elapse(BleConstants.connectionTimeout * 2);
      var state = container.read(deviceControllerProvider);
      expect(state.connectionStep, BleConnectionStep.connecting);
      expect(state.error, isNull);

      connect.pending!.complete(const Right(null));
      async.elapse(const Duration(seconds: 1));
      state = container.read(deviceControllerProvider);
      expect(state.connectionStep, BleConnectionStep.connected);
      expect(state.connectedDevices.map((d) => d.id), ['forma']);
    });
  });

  test('a connect that ends after the user disconnected drops the device', () {
    fakeAsync((async) {
      final connect = _FakeConnect()..pending = Completer();
      final disconnect = _FakeDisconnect();
      final container = _container(connect, disconnect);
      final controller = container.read(deviceControllerProvider.notifier);
      controller.connectToDevice(_device);
      async.flushMicrotasks();

      controller.disconnectDevice(_device);
      async.flushMicrotasks();
      final callsAfterUser = disconnect.calls;

      connect.pending!.complete(const Right(null));
      async.elapse(const Duration(seconds: 1));

      final state = container.read(deviceControllerProvider);
      expect(state.connectedDevices, isEmpty);
      expect(disconnect.calls, callsAfterUser + 1);
    });
  });

  test('the scan manager passes an empty list through', () async {
    final scan = _FakeScan();
    final container = ProviderContainer(overrides: [
      scanForDevicesUsecaseProvider.overrideWithValue(scan),
    ]);
    addTearDown(container.dispose);
    final manager =
        container.read(Provider((ref) => BleDeviceScanManager(ref)));
    final seen = <int>[];

    await manager.startScan(
      onDevicesFound: (devices) => seen.add(devices.length),
      onError: (_) {},
      onScanComplete: () {},
    );
    scan.controller.add([_device]);
    scan.controller.add(const []);
    await Future<void>.delayed(Duration.zero);

    expect(seen, [1, 0]);
    manager.dispose();
  });

  test('a user slow at the permission prompt does not time the scan out', () {
    fakeAsync((async) {
      final scan = _FakeScan()..bluetoothPrompt = Completer<void>();
      final container = ProviderContainer(overrides: [
        scanForDevicesUsecaseProvider.overrideWithValue(scan),
      ]);
      addTearDown(container.dispose);
      final controller = container.read(deviceControllerProvider.notifier);

      controller.startScan();
      // Well past the scan timeout, still waiting on the prompt
      async.elapse(BleConstants.scanTimeout * 6);
      var state = container.read(deviceControllerProvider);
      expect(state.scanState, isNot(BleScanState.error));
      expect(state.error, isNull);

      scan.bluetoothPrompt!.complete();
      async.flushMicrotasks();
      state = container.read(deviceControllerProvider);
      expect(state.scanState, BleScanState.scanning);
      expect(state.isScanning, isTrue);
    });
  });
}
