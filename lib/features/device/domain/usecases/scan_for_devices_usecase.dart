import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/ble_device_entity.dart';
import '../repositories/device_repository.dart';

class ScanForDevicesUsecase {
  final DeviceRepository repository;

  ScanForDevicesUsecase(this.repository);

  Stream<List<BleDeviceEntity>> call({
    Duration? timeout,
    List<String>? serviceUuids,
  }) {
    return repository.scanForDevices(
      timeout: timeout,
      serviceUuids: serviceUuids,
    );
  }

  Future<Either<Failure, void>> stopScan() {
    return repository.stopScan();
  }

  Future<Either<Failure, bool>> checkBluetoothEnabled() {
    return repository.isBluetoothEnabled();
  }

  Future<Either<Failure, bool>> enableBluetooth() {
    return repository.enableBluetooth();
  }

  Future<Either<Failure, bool>> checkLocationPermission() {
    return repository.hasLocationPermission();
  }

  Future<Either<Failure, bool>> requestLocationPermission() {
    return repository.requestLocationPermission();
  }

  Future<Either<Failure, bool>> checkBluetoothPermissions() {
    return repository.hasBluetoothPermissions();
  }

  Future<Either<Failure, bool>> requestBluetoothPermissions() {
    return repository.requestBluetoothPermissions();
  }
}