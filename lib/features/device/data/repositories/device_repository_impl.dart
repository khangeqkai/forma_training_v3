import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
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
    LoggerService.info('DeviceRepository: Starting device scan');
    
    return remoteDataSource.scanForDevices(
      timeout: timeout,
      serviceUuids: serviceUuids,
    ).map((models) => models.map((model) => model.toEntity()).toList());
  }

  @override
  Future<Either<Failure, void>> connectToDevice(String deviceId) async {
    LoggerService.info('DeviceRepository: Attempting to connect to device $deviceId');
    
    try {
      await remoteDataSource.connectToDevice(deviceId);
      LoggerService.info('DeviceRepository: Successfully connected to device $deviceId');
      return const Right(null);
    } catch (e) {
      if (e is Failure) {
        LoggerService.error('DeviceRepository: Failed to connect to device $deviceId - ${e.message}');
        return Left(e);
      }
      
      LoggerService.error('DeviceRepository: Failed to connect to device $deviceId - $e');
      return Left(DeviceFailure('Failed to connect to device: ${e.toString()}', 'connection_error'));
    }
  }

  @override
  Future<Either<Failure, void>> disconnectDevice(String deviceId) async {
    LoggerService.info('DeviceRepository: Attempting to disconnect device $deviceId');
    
    try {
      await remoteDataSource.disconnectDevice(deviceId);
      LoggerService.info('DeviceRepository: Successfully disconnected device $deviceId');
      return const Right(null);
    } catch (e) {
      if (e is Failure) {
        LoggerService.error('DeviceRepository: Failed to disconnect device $deviceId - ${e.message}');
        return Left(e);
      }
      
      LoggerService.error('DeviceRepository: Failed to disconnect device $deviceId - $e');
      return Left(DeviceFailure('Failed to disconnect device: ${e.toString()}', 'disconnection_error'));
    }
  }

  @override
  Stream<BleDeviceEntity> watchConnectionState(String deviceId) {
    LoggerService.info('DeviceRepository: Watching connection state for device $deviceId');
    
    return remoteDataSource.watchConnectionState(deviceId)
        .map((model) {
          LoggerService.info('DeviceRepository: Received connection state update for $deviceId - isConnected: ${model.isConnected}');
          return model.toEntity();
        });
  }

  @override
  Future<Either<Failure, bool>> isBluetoothEnabled() async {
    LoggerService.info('DeviceRepository: Checking if Bluetooth is enabled');
    
    try {
      final isEnabled = await remoteDataSource.isBluetoothEnabled();
      LoggerService.info('DeviceRepository: Bluetooth enabled: $isEnabled');
      return Right(isEnabled);
    } catch (e) {
      LoggerService.error('DeviceRepository: Error checking Bluetooth state - $e');
      return Left(DeviceFailure('Failed to check Bluetooth state: ${e.toString()}', 'bluetooth_check_error'));
    }
  }

  @override
  Future<Either<Failure, bool>> enableBluetooth() async {
    LoggerService.info('DeviceRepository: Attempting to enable Bluetooth');
    
    try {
      final enabled = await remoteDataSource.enableBluetooth();
      LoggerService.info('DeviceRepository: Bluetooth enable result: $enabled');
      return Right(enabled);
    } catch (e) {
      LoggerService.error('DeviceRepository: Error enabling Bluetooth - $e');
      return Left(DeviceFailure('Failed to enable Bluetooth: ${e.toString()}', 'bluetooth_enable_error'));
    }
  }

  @override
  Future<Either<Failure, bool>> hasLocationPermission() async {
    LoggerService.info('DeviceRepository: Checking location permission');
    
    try {
      final hasPermission = await remoteDataSource.hasLocationPermission();
      LoggerService.info('DeviceRepository: Has location permission: $hasPermission');
      return Right(hasPermission);
    } catch (e) {
      LoggerService.error('DeviceRepository: Error checking location permission - $e');
      return Left(DeviceFailure('Failed to check location permission: ${e.toString()}', 'permission_check_error'));
    }
  }

  @override
  Future<Either<Failure, bool>> requestLocationPermission() async {
    LoggerService.info('DeviceRepository: Requesting location permission');
    
    try {
      final granted = await remoteDataSource.requestLocationPermission();
      LoggerService.info('DeviceRepository: Location permission granted: $granted');
      return Right(granted);
    } catch (e) {
      LoggerService.error('DeviceRepository: Error requesting location permission - $e');
      return Left(DeviceFailure('Failed to request location permission: ${e.toString()}', 'permission_request_error'));
    }
  }

  @override
  Future<Either<Failure, bool>> hasBluetoothPermissions() async {
    LoggerService.info('DeviceRepository: Checking Bluetooth permissions');
    
    try {
      final hasPermissions = await remoteDataSource.hasBluetoothPermissions();
      LoggerService.info('DeviceRepository: Has Bluetooth permissions: $hasPermissions');
      return Right(hasPermissions);
    } catch (e) {
      LoggerService.error('DeviceRepository: Error checking Bluetooth permissions - $e');
      return Left(DeviceFailure('Failed to check Bluetooth permissions: ${e.toString()}', 'permission_check_error'));
    }
  }

  @override
  Future<Either<Failure, bool>> requestBluetoothPermissions() async {
    LoggerService.info('DeviceRepository: Requesting Bluetooth permissions');
    
    try {
      final granted = await remoteDataSource.requestBluetoothPermissions();
      LoggerService.info('DeviceRepository: Bluetooth permissions granted: $granted');
      return Right(granted);
    } catch (e) {
      LoggerService.error('DeviceRepository: Error requesting Bluetooth permissions - $e');
      return Left(DeviceFailure('Failed to request Bluetooth permissions: ${e.toString()}', 'permission_request_error'));
    }
  }

  @override
  Future<Either<Failure, List<BleDeviceEntity>>> getConnectedDevices() async {
    LoggerService.info('DeviceRepository: Getting connected devices');
    
    try {
      final models = await remoteDataSource.getConnectedDevices();
      final entities = models.map((model) => model.toEntity()).toList();
      LoggerService.info('DeviceRepository: Found ${entities.length} connected devices');
      return Right(entities);
    } catch (e) {
      LoggerService.error('DeviceRepository: Error getting connected devices - $e');
      return Left(DeviceFailure('Failed to get connected devices: ${e.toString()}', 'get_connected_error'));
    }
  }

  @override
  Future<Either<Failure, void>> stopScan() async {
    LoggerService.info('DeviceRepository: Stopping device scan');
    
    try {
      await remoteDataSource.stopScan();
      LoggerService.info('DeviceRepository: Scan stopped successfully');
      return const Right(null);
    } catch (e) {
      LoggerService.error('DeviceRepository: Error stopping scan - $e');
      return Left(DeviceFailure('Failed to stop scan: ${e.toString()}', 'stop_scan_error'));
    }
  }
}