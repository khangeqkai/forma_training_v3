import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/domain/entities/ble_device_entity.dart';
import 'package:forma_training/features/device/domain/entities/device_connection_state.dart';
import 'package:forma_training/features/device/presentation/controllers/device_controller.dart';
import 'package:forma_training/features/device/presentation/controllers/training_link_controller.dart';

/// A device that drops mid-session is reconnected once by itself; if that
/// fails, or it drops again before sending data, the user is asked.
const _device = BleDeviceEntity(
  id: 'forma',
  name: 'Forma',
  platformName: 'Forma',
  rssi: 0,
  isConnectable: true,
  isConnected: true,
);

class _FakeDeviceController extends DeviceController {
  bool connectSucceeds = true;
  bool connectThrows = false;
  bool disconnectSucceeds = true;
  int connectCalls = 0;

  @override
  DeviceConnectionState build() =>
      const DeviceConnectionState(connectedDevices: [_device]);

  void drop() => state = state.copyWith(
      connectedDevices: [], connectionStep: BleConnectionStep.disconnected);

  /// Like the real controller, says it is disconnecting while the device is
  /// still listed, then drops it (or, failing, is connected again).
  @override
  Future<String?> disconnectDevice(BleDeviceEntity device) async {
    state = state.copyWith(connectionStep: BleConnectionStep.disconnecting);
    await Future<void>.delayed(Duration.zero);
    if (disconnectSucceeds) {
      drop();
      return null;
    }
    state = state.copyWith(connectionStep: BleConnectionStep.connected);
    return 'disconnect failed';
  }

  @override
  Future<void> connectToDevice(BleDeviceEntity device) async {
    connectCalls++;
    if (connectThrows) throw Exception('connect blew up');
    if (connectSucceeds) {
      state = state.copyWith(connectedDevices: [device]);
    }
  }
}

late _FakeDeviceController _devices;

ProviderContainer _container() {
  _devices = _FakeDeviceController();
  final container = ProviderContainer(overrides: [
    deviceControllerProvider.overrideWith(() => _devices),
  ]);
  addTearDown(container.dispose);
  container.listen(trainingLinkControllerProvider, (_, __) {});
  container.read(deviceControllerProvider);
  return container;
}

Future<void> _settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

TrainingLinkStatus _status(ProviderContainer c) =>
    c.read(trainingLinkControllerProvider).status;

void main() {
  test('a dropped device is reconnected by itself', () async {
    final c = _container();
    c.read(trainingLinkControllerProvider.notifier).watch('forma');

    _devices.drop();
    expect(_status(c), TrainingLinkStatus.reconnecting);

    await _settle();
    expect(_devices.connectCalls, 1);
    expect(_status(c), TrainingLinkStatus.live);
  });

  test('a failed automatic reconnect asks the user, who can reconnect',
      () async {
    final c = _container();
    final link = c.read(trainingLinkControllerProvider.notifier)
      ..watch('forma');
    _devices.connectSucceeds = false;

    _devices.drop();
    await _settle();
    expect(_status(c), TrainingLinkStatus.lost);

    _devices.connectSucceeds = true;
    await link.reconnect();
    expect(_status(c), TrainingLinkStatus.live);
  });

  test('a device that drops again before sending data is not looped', () async {
    final c = _container();
    final link = c.read(trainingLinkControllerProvider.notifier)
      ..watch('forma');

    _devices.drop();
    await _settle();
    expect(_status(c), TrainingLinkStatus.live);

    _devices.drop();
    await _settle();
    expect(_status(c), TrainingLinkStatus.lost);
    expect(_devices.connectCalls, 1);

    // Once readings flowed again, the next drop reconnects by itself
    await link.reconnect();
    link.dataArrived();
    _devices.drop();
    await _settle();
    expect(_status(c), TrainingLinkStatus.live);
    expect(_devices.connectCalls, 3);
  });

  test('a reconnect that throws ends as lost, not stuck reconnecting',
      () async {
    final c = _container();
    c.read(trainingLinkControllerProvider.notifier).watch('forma');
    _devices.connectThrows = true;

    _devices.drop();
    await _settle();
    expect(_status(c), TrainingLinkStatus.lost);
  });

  test('a dead stream that never registered as a drop asks the user', () {
    final c = _container();
    final link = c.read(trainingLinkControllerProvider.notifier)
      ..watch('forma');

    link.noData();
    link.streamLost();
    expect(_status(c), TrainingLinkStatus.lost);
  });

  test('reconnecting a silent device that is still listed drops it first',
      () async {
    final c = _container();
    final link = c.read(trainingLinkControllerProvider.notifier)
      ..watch('forma');
    // Pages pause on the drop and resume on the return: both must be seen
    final listed = <bool>[];
    c.listen<DeviceConnectionState>(deviceControllerProvider,
        (_, next) => listed.add(next.connectedDevices.isNotEmpty));

    link.streamLost();
    await link.reconnect();
    // Still listed while disconnecting, then gone, then back
    expect(listed, [true, false, true]);
    expect(_status(c), TrainingLinkStatus.live);
  });

  test('a manual reconnect stays reconnecting until the device is back',
      () async {
    final c = _container();
    final link = c.read(trainingLinkControllerProvider.notifier)
      ..watch('forma');
    final statuses = <TrainingLinkStatus>[];
    c.listen<TrainingLinkState>(
        trainingLinkControllerProvider, (_, next) => statuses.add(next.status));

    link.streamLost();
    await link.reconnect();
    await _settle();
    // The device still listed while it disconnects is not "back"
    expect(statuses, [
      TrainingLinkStatus.lost,
      TrainingLinkStatus.reconnecting,
      TrainingLinkStatus.live,
    ]);
    expect(_devices.connectCalls, 1);
  });

  test('a silent device that will not disconnect ends as lost', () async {
    final c = _container();
    final link = c.read(trainingLinkControllerProvider.notifier)
      ..watch('forma');
    _devices.disconnectSucceeds = false;

    link.streamLost();
    await link.reconnect();
    expect(_devices.connectCalls, 0);
    expect(_status(c), TrainingLinkStatus.lost);
  });

  test('a dead stream already being reconnected is left alone', () async {
    final c = _container();
    final link = c.read(trainingLinkControllerProvider.notifier)
      ..watch('forma');
    _devices.connectSucceeds = false;

    _devices.drop();
    expect(_status(c), TrainingLinkStatus.reconnecting);
    link.streamLost();
    expect(_status(c), TrainingLinkStatus.reconnecting);
    await _settle();
  });

  test('missing readings show as no data until they are back', () {
    final c = _container();
    final link = c.read(trainingLinkControllerProvider.notifier)
      ..watch('forma');

    link.noData();
    expect(_status(c), TrainingLinkStatus.noData);
    expect(c.read(trainingLinkControllerProvider).hasProblem, isTrue);

    link.dataArrived();
    expect(_status(c), TrainingLinkStatus.live);
  });

  test('after the session ends a drop is left alone', () async {
    final c = _container();
    c.read(trainingLinkControllerProvider.notifier)
      ..watch('forma')
      ..release();

    _devices.drop();
    await _settle();
    expect(_status(c), TrainingLinkStatus.idle);
    expect(_devices.connectCalls, 0);
  });

  test('a reconnect scheduled before the session ended does not connect',
      () async {
    final c = _container();
    final link = c.read(trainingLinkControllerProvider.notifier)
      ..watch('forma');

    _devices.drop();
    link.release(); // Before the scheduled reconnect runs
    await _settle();
    expect(_devices.connectCalls, 0);
    expect(_status(c), TrainingLinkStatus.idle);
  });

  test('the screen hint of an ended session is not shown in the next', () {
    final c = _container();
    final link = c.read(trainingLinkControllerProvider.notifier)
      ..watch('forma')
      ..reportScreenKeptOn(false)
      ..release();

    link.watch('forma');
    expect(c.read(trainingLinkControllerProvider).screenMayLock, isFalse);
  });

  test('the screen hint shows until dismissed, then not again', () {
    final c = _container();
    final link = c.read(trainingLinkControllerProvider.notifier);

    link.reportScreenKeptOn(false);
    expect(c.read(trainingLinkControllerProvider).screenMayLock, isTrue);

    link.dismissScreenHint();
    link.reportScreenKeptOn(false);
    expect(c.read(trainingLinkControllerProvider).screenMayLock, isFalse);
  });
}
