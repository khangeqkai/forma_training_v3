import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/ble_device_entity.dart';
import '../repositories/device_repository.dart';

class GetConnectionStatusUsecase {
  final DeviceRepository repository;

  GetConnectionStatusUsecase(this.repository);

  Stream<BleDeviceEntity> call(String deviceId) {
    return repository.watchConnectionState(deviceId);
  }

  Future<Either<Failure, List<BleDeviceEntity>>> getConnectedDevices() {
    return repository.getConnectedDevices();
  }

  Future<Either<Failure, bool>> isBluetoothEnabled() {
    return repository.isBluetoothEnabled();
  }
}