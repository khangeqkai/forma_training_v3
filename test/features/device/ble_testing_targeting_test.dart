import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/features/device/domain/entities/ble_testing_state.dart';
import 'package:forma_training/features/device/domain/repositories/ble_testing_repository.dart';
import 'package:forma_training/features/device/presentation/providers/ble_testing_providers.dart';

/// Records which device the shared connection was pointed at, and what
/// device it pointed at when a write arrived.
class _RecordingRepository implements BleTestingRepository {
  String? pointedAt;
  final writtenTo = <String?>[];

  @override
  Future<void> initializeWithDevice(String deviceId) async =>
      pointedAt = deviceId;

  @override
  Future<void> ensureDevice(String deviceId) async => pointedAt = deviceId;

  @override
  Future<List<Never>> discoverCharacteristics(String deviceId) async => [];

  @override
  Future<BleOperationResult> writeCharacteristicBytes(
      String uuid, Uint8List bytes) async {
    writtenTo.add(pointedAt);
    return BleOperationResult.success(uuid: uuid, value: 'ok');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('a write goes to the device it names even if the connection moved',
      () async {
    final repo = _RecordingRepository();
    final container = ProviderContainer(overrides: [
      bleTestingRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);
    container.listen(bleTestingControllerProvider, (_, __) {});
    final controller = container.read(bleTestingControllerProvider.notifier);

    await controller.initializeWithDevice('A');
    repo.pointedAt = 'B'; // another device's set-up moved the shared service

    await controller.writeCharacteristicBytes(
        'uuid', 'Sleep', Uint8List.fromList([5]),
        deviceId: 'A');

    expect(repo.writtenTo, ['A']);
  });

  test('a write for a device that cannot be targeted fails', () async {
    final repo = _RecordingRepository();
    final container = ProviderContainer(overrides: [
      bleTestingRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);
    container.listen(bleTestingControllerProvider, (_, __) {});
    final controller = container.read(bleTestingControllerProvider.notifier);
    await controller.initializeWithDevice('A');

    final failing = _FailingInit();
    final failContainer = ProviderContainer(overrides: [
      bleTestingRepositoryProvider.overrideWithValue(failing),
    ]);
    addTearDown(failContainer.dispose);
    failContainer.listen(bleTestingControllerProvider, (_, __) {});

    await expectLater(
      failContainer
          .read(bleTestingControllerProvider.notifier)
          .writeCharacteristicBytes('uuid', 'Sleep', Uint8List(1),
              deviceId: 'B'),
      throwsA(isA<DeviceFailure>()),
    );
  });
}

class _FailingInit extends _RecordingRepository {
  @override
  Future<void> initializeWithDevice(String deviceId) async =>
      throw StateError('session on another device');
}
