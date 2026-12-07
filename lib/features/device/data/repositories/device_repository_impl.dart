import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/ble_device_entity.dart';
import '../../domain/repositories/device_repository.dart';
import '../datasources/ble_remote_datasource.dart';
import '../models/ble_device_model.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  final BleRemoteDataSource remoteDataSource;

  DeviceRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Stream<List<BleDeviceEntity>> scanForDevices({
    Duration? timeout,
    List<String>? serviceUuids,
  }) {
    return remoteDataSource
        .scanForDevices(
          timeout: timeout,
          serviceUuids: serviceUuids,
        )
        .map((models) => models.map((model) => model.toEntity()).toList());
  }

  @override
  Future<Either<Failure, void>> connectToDevice(String deviceId) async {
    try {
      await remoteDataSource.connectToDevice(deviceId);
      return const Right(null);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }

      return Left(DeviceFailure(
          'Failed to connect to device: ${e.toString()}', 'connection_error'));
    }
  }

  @override
  Future<Either<Failure, void>> disconnectDevice(String deviceId) async {
    try {
      await remoteDataSource.disconnectDevice(deviceId);
      return const Right(null);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }

      return Left(DeviceFailure('Failed to disconnect device: ${e.toString()}',
          'disconnection_error'));
    }
  }

  @override
  Stream<BleDeviceEntity> watchConnectionState(String deviceId) {
    return remoteDataSource
        .watchConnectionState(deviceId)
        .map((model) => model.toEntity());
  }

  @override
  Future<Either<Failure, bool>> isBluetoothEnabled() async {
    try {
      final isEnabled = await remoteDataSource.isBluetoothEnabled();
      return Right(isEnabled);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }

      return Left(DeviceFailure(
          'Failed to check Bluetooth state: ${e.toString()}',
          'bluetooth_check_error'));
    }
  }

  @override
  Future<Either<Failure, bool>> enableBluetooth() async {
    try {
      final enabled = await remoteDataSource.enableBluetooth();
      return Right(enabled);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }

      return Left(DeviceFailure('Failed to enable Bluetooth: ${e.toString()}',
          'bluetooth_enable_error'));
    }
  }

  @override
  Future<Either<Failure, bool>> hasLocationPermission() async {
    try {
      final hasPermission = await remoteDataSource.hasLocationPermission();
      return Right(hasPermission);
    } catch (e) {
      return Left(DeviceFailure(
          'Failed to check location permission: ${e.toString()}',
          'permission_check_error'));
    }
  }

  @override
  Future<Either<Failure, bool>> requestLocationPermission() async {
    try {
      final granted = await remoteDataSource.requestLocationPermission();
      return Right(granted);
    } catch (e) {
      return Left(DeviceFailure(
          'Failed to request location permission: ${e.toString()}',
          'permission_request_error'));
    }
  }

  @override
  Future<Either<Failure, bool>> hasBluetoothPermissions() async {
    try {
      final hasPermissions = await remoteDataSource.hasBluetoothPermissions();
      return Right(hasPermissions);
    } catch (e) {
      return Left(DeviceFailure(
          'Failed to check Bluetooth permissions: ${e.toString()}',
          'permission_check_error'));
    }
  }

  @override
  Future<Either<Failure, bool>> requestBluetoothPermissions() async {
    try {
      final granted = await remoteDataSource.requestBluetoothPermissions();
      return Right(granted);
    } catch (e) {
      return Left(DeviceFailure(
          'Failed to request Bluetooth permissions: ${e.toString()}',
          'permission_request_error'));
    }
  }

  @override
  Future<Either<Failure, List<BleDeviceEntity>>> getConnectedDevices() async {
    try {
      final models = await remoteDataSource.getConnectedDevices();
      final entities = models.map((model) => model.toEntity()).toList();
      return Right(entities);
    } catch (e) {
      return Left(DeviceFailure(
          'Failed to get connected devices: ${e.toString()}',
          'get_connected_error'));
    }
  }

  @override
  Future<Either<Failure, void>> stopScan() async {
    try {
      await remoteDataSource.stopScan();
      return const Right(null);
    } catch (e) {
      return Left(DeviceFailure(
          'Failed to stop scan: ${e.toString()}', 'stop_scan_error'));
    }
  }
}
