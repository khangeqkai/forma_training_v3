import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/ble_device_entity.dart';
import '../repositories/device_repository.dart';

class ConnectToDeviceUsecase {
  final DeviceRepository repository;

  ConnectToDeviceUsecase(this.repository);

  Future<Either<Failure, void>> call(String deviceId) async {
    final result = await repository.connectToDevice(deviceId);
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (success) {
        return Right(success);
      },
    );
  }

  Stream<BleDeviceEntity> watchConnectionState(String deviceId) {
    return repository.watchConnectionState(deviceId);
  }

  Future<Either<Failure, List<BleDeviceEntity>>> getConnectedDevices() async {
    final result = await repository.getConnectedDevices();
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (devices) {
        return Right(devices);
      },
    );
  }
}