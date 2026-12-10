import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/core/services/local_sync_status.dart';
import 'package:forma_training/features/training_devices/data/datasources/training_device_local_datasource.dart';
import 'package:forma_training/features/training_devices/data/models/training_device_model.dart';
import 'package:forma_training/features/training_devices/data/repositories/training_device_repository_impl.dart';

/// Devices come only from the local database. Before the first sync an empty
/// table is "not downloaded yet"; after it, empty means none. Nothing is ever
/// copied in from the server (that made duplicates with new ids).
class _FakeSyncStatus extends LocalSyncStatus {
  _FakeSyncStatus(this.synced);
  bool synced;

  @override
  bool get hasSynced => synced;
}

class _FakeLocal implements TrainingDeviceLocalDataSource {
  final List<TrainingDeviceModel> rows = [];
  int creates = 0;

  @override
  Future<TrainingDeviceModel> createTrainingDevice(
      TrainingDeviceModel device) async {
    creates++;
    rows.add(device);
    return device;
  }

  @override
  Future<List<TrainingDeviceModel>> getUserTrainingDevices(
          String userId) async =>
      rows.where((d) => d.userId == userId).toList();

  @override
  Future<void> deleteTrainingDevice(String deviceId) async =>
      rows.removeWhere((d) => d.id == deviceId);

  @override
  Future<TrainingDeviceModel?> getTrainingDevice(String deviceId) async =>
      rows.where((d) => d.id == deviceId).firstOrNull;
}

TrainingDeviceModel _device(String id) => TrainingDeviceModel(
      id: id,
      userId: 'user',
      sizeMm: 20,
      nickname: 'Edge $id',
      colorHex: '#FFFFFF',
      createdAt: DateTime.utc(2026, 12, 1),
      updatedAt: DateTime.utc(2026, 12, 1),
    );

void main() {
  late _FakeLocal local;
  late _FakeSyncStatus sync;
  late TrainingDeviceRepositoryImpl repository;

  setUp(() {
    local = _FakeLocal();
    sync = _FakeSyncStatus(false);
    repository =
        TrainingDeviceRepositoryImpl(localDataSource: local, syncStatus: sync);
  });

  test('before the first sync an empty list is reported as not downloaded',
      () async {
    final result = await repository.getUserTrainingDevices('user');
    expect(result.isLeft, isTrue);
    result.fold(
      (failure) => expect(failure, LocalSyncStatus.notSyncedYet),
      (_) => fail('expected a failure'),
    );
  });

  test('after the first sync an empty list means no devices', () async {
    sync.synced = true;
    final result = await repository.getUserTrainingDevices('user');
    result.fold((f) => fail('unexpected $f'), (devices) => expect(devices, isEmpty));
  });

  test('stored devices are returned without writing anything', () async {
    local.rows.add(_device('a'));
    final result = await repository.getUserTrainingDevices('user');
    result.fold((f) => fail('unexpected $f'),
        (devices) => expect(devices.map((d) => d.id), ['a']));

    final missing = await repository.getTrainingDevice('b');
    missing.fold((f) => expect(f, isA<DatabaseFailure>()), (_) => fail('expected not synced'));
    expect(local.creates, 0);
  });
}
