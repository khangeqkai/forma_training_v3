import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/data/datasources/ble_testing_datasource.dart';
import 'package:forma_training/features/device/domain/entities/ble_testing_state.dart';
import 'package:forma_training/features/device/domain/services/training_ble_manager.dart';
import 'package:forma_training/features/device/presentation/providers/ble_testing_providers.dart';

/// A start command that never reaches the device must fail loudly: the
/// device would not stream, and the session would run with no data.
class _FakeDataSource extends BleTestingDataSource {
  _FakeDataSource(this.result);

  final BleOperationResult result;

  @override
  Future<BleOperationResult> writeCharacteristic(
          String uuid, String value) async =>
      result;
}

final _managerProvider = Provider((ref) => TrainingBleManager(ref));

TrainingBleManager _manager(BleOperationResult writeResult) {
  final container = ProviderContainer(overrides: [
    bleTestingDataSourceProvider
        .overrideWithValue(_FakeDataSource(writeResult)),
  ]);
  addTearDown(container.dispose);
  return container.read(_managerProvider);
}

void main() {
  test('start command throws when the write fails', () {
    final manager = _manager(const BleOperationResult.error(
        uuid: 'control', message: 'Device is not connected'));

    expect(manager.sendStartCommand(), throwsA(isA<Exception>()));
  });

  test('start command succeeds when the write succeeds', () {
    final manager = _manager(const BleOperationResult.success(uuid: 'control'));

    expect(manager.sendStartCommand(), completes);
  });

  test('stop command does not throw for a device that is gone', () {
    final manager = _manager(const BleOperationResult.error(
        uuid: 'control', message: 'Device is not connected'));

    expect(manager.sendStopCommand(), completes);
  });
}
