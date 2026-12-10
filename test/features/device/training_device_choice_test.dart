import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/domain/entities/ble_device_entity.dart';
import 'package:forma_training/features/device/domain/entities/device_connection_state.dart';
import 'package:forma_training/features/device/domain/entities/training_device_choice.dart';

BleDeviceEntity _device(String id) => BleDeviceEntity(
      id: id,
      name: id,
      platformName: id,
      rssi: -50,
      isConnectable: true,
      isConnected: true,
    );

DeviceConnectionState _with(List<String> ids) =>
    DeviceConnectionState(connectedDevices: [for (final id in ids) _device(id)]);

void main() {
  group('TrainingDeviceChoice', () {
    test('no device connected: none to train on', () {
      expect(_with([]).trainingDevice, isNull);
    });

    test('one device connected: that device', () {
      expect(_with(['a']).trainingDevice?.id, 'a');
    });

    test('several connected: the user must choose, nothing is guessed', () {
      expect(
        () => _with(['a', 'b']).trainingDevice,
        throwsA(isA<SeveralDevicesConnected>()
            .having((e) => e.count, 'count', 2)),
      );
    });

    test('a session follows its own device, whatever else is listed', () {
      final state = _with(['other', 'session']);
      expect(state.isConnected('session'), isTrue);
      expect(_with(['other']).isConnected('session'), isFalse);
    });
  });
}
