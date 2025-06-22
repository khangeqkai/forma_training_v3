import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/ble_device_entity.dart';
import '../repositories/device_repository.dart';

class ConnectToDeviceUsecase {
  final DeviceRepository repository;

  ConnectToDeviceUsecase(this.repository);

  Future<Either<Failure, void>> call(String deviceId) {
    return repository.connectToDevice(deviceId);
  }

  Stream<BleDeviceEntity> watchConnectionState(String deviceId) {
    return repository.watchConnectionState(deviceId);
  }

  Future<Either<Failure, List<BleDeviceEntity>>> getConnectedDevices() {
    return repository.getConnectedDevices();
  }
}