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

  Future<Either<Failure, void>> stopScan() async {
    final result = await repository.stopScan();
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (success) {
        return Right(success);
      },
    );
  }

  Future<Either<Failure, bool>> checkBluetoothEnabled() async {
    final result = await repository.isBluetoothEnabled();
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (isEnabled) {
        return Right(isEnabled);
      },
    );
  }

  Future<Either<Failure, bool>> enableBluetooth() async {
    final result = await repository.enableBluetooth();
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (isEnabled) {
        return Right(isEnabled);
      },
    );
  }

  Future<Either<Failure, bool>> checkLocationPermission() async {
    final result = await repository.hasLocationPermission();
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (hasPermission) {
        return Right(hasPermission);
      },
    );
  }

  Future<Either<Failure, bool>> requestLocationPermission() async {
    final result = await repository.requestLocationPermission();
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (isGranted) {
        return Right(isGranted);
      },
    );
  }

  Future<Either<Failure, bool>> checkBluetoothPermissions() async {
    final result = await repository.hasBluetoothPermissions();
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (hasPermissions) {
        return Right(hasPermissions);
      },
    );
  }

  Future<Either<Failure, bool>> requestBluetoothPermissions() async {
    final result = await repository.requestBluetoothPermissions();
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (isGranted) {
        return Right(isGranted);
      },
    );
  }
}