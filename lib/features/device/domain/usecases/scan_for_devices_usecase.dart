import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../entities/ble_device_entity.dart';
import '../repositories/device_repository.dart';

class ScanForDevicesUsecase {
  final DeviceRepository repository;

  ScanForDevicesUsecase(this.repository);

  Stream<List<BleDeviceEntity>> call({
    Duration? timeout,
    List<String>? serviceUuids,
  }) {
    LoggerService.logSystemAction(
      action: 'device_scan_started',
      feature: 'device',
      context: {
        'timeout_seconds': timeout?.inSeconds,
        'service_uuids': serviceUuids,
        'has_filter': serviceUuids != null && serviceUuids.isNotEmpty,
      },
      result: 'stream_started',
    );
    
    return repository.scanForDevices(
      timeout: timeout,
      serviceUuids: serviceUuids,
    );
  }

  Future<Either<Failure, void>> stopScan() async {
    LoggerService.logSystemAction(
      action: 'device_scan_stop',
      feature: 'device',
      result: 'initiated',
    );

    final result = await repository.stopScan();
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'device_scan_stop',
          feature: 'device',
          errorMessage: 'Failed to stop device scan',
          error: failure,
          context: {
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        return Left(failure);
      },
      (success) {
        LoggerService.logSystemAction(
          action: 'device_scan_stop',
          feature: 'device',
          result: 'success',
        );
        return Right(success);
      },
    );
  }

  Future<Either<Failure, bool>> checkBluetoothEnabled() async {
    LoggerService.logSystemAction(
      action: 'check_bluetooth_enabled',
      feature: 'device',
      result: 'initiated',
    );

    final result = await repository.isBluetoothEnabled();
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'check_bluetooth_enabled',
          feature: 'device',
          errorMessage: 'Failed to check Bluetooth status',
          error: failure,
          context: {
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        return Left(failure);
      },
      (isEnabled) {
        LoggerService.logSystemAction(
          action: 'check_bluetooth_enabled',
          feature: 'device',
          result: 'success',
          context: {'bluetooth_enabled': isEnabled},
        );
        return Right(isEnabled);
      },
    );
  }

  Future<Either<Failure, bool>> enableBluetooth() async {
    LoggerService.logSystemAction(
      action: 'enable_bluetooth',
      feature: 'device',
      result: 'initiated',
    );

    final result = await repository.enableBluetooth();
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'enable_bluetooth',
          feature: 'device',
          errorMessage: 'Failed to enable Bluetooth',
          error: failure,
          context: {
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        return Left(failure);
      },
      (isEnabled) {
        LoggerService.logBusinessEvent(
          event: 'bluetooth_enabled',
          feature: 'device',
          result: isEnabled ? 'success' : 'failed',
          context: {'bluetooth_enabled': isEnabled},
        );
        return Right(isEnabled);
      },
    );
  }

  Future<Either<Failure, bool>> checkLocationPermission() async {
    LoggerService.logSystemAction(
      action: 'check_location_permission',
      feature: 'device',
      result: 'initiated',
    );

    final result = await repository.hasLocationPermission();
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'check_location_permission',
          feature: 'device',
          errorMessage: 'Failed to check location permission',
          error: failure,
          context: {
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        return Left(failure);
      },
      (hasPermission) {
        LoggerService.logSystemAction(
          action: 'check_location_permission',
          feature: 'device',
          result: 'success',
          context: {'location_permission_granted': hasPermission},
        );
        return Right(hasPermission);
      },
    );
  }

  Future<Either<Failure, bool>> requestLocationPermission() async {
    LoggerService.logSystemAction(
      action: 'request_location_permission',
      feature: 'device',
      result: 'initiated',
    );

    final result = await repository.requestLocationPermission();
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'request_location_permission',
          feature: 'device',
          errorMessage: 'Failed to request location permission',
          error: failure,
          context: {
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        return Left(failure);
      },
      (isGranted) {
        LoggerService.logBusinessEvent(
          event: 'location_permission_requested',
          feature: 'device',
          result: isGranted ? 'granted' : 'denied',
          context: {'permission_granted': isGranted},
        );
        return Right(isGranted);
      },
    );
  }

  Future<Either<Failure, bool>> checkBluetoothPermissions() async {
    LoggerService.logSystemAction(
      action: 'check_bluetooth_permissions',
      feature: 'device',
      result: 'initiated',
    );

    final result = await repository.hasBluetoothPermissions();
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'check_bluetooth_permissions',
          feature: 'device',
          errorMessage: 'Failed to check Bluetooth permissions',
          error: failure,
          context: {
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        return Left(failure);
      },
      (hasPermissions) {
        LoggerService.logSystemAction(
          action: 'check_bluetooth_permissions',
          feature: 'device',
          result: 'success',
          context: {'bluetooth_permissions_granted': hasPermissions},
        );
        return Right(hasPermissions);
      },
    );
  }

  Future<Either<Failure, bool>> requestBluetoothPermissions() async {
    LoggerService.logSystemAction(
      action: 'request_bluetooth_permissions',
      feature: 'device',
      result: 'initiated',
    );

    final result = await repository.requestBluetoothPermissions();
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'request_bluetooth_permissions',
          feature: 'device',
          errorMessage: 'Failed to request Bluetooth permissions',
          error: failure,
          context: {
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        return Left(failure);
      },
      (isGranted) {
        LoggerService.logBusinessEvent(
          event: 'bluetooth_permissions_requested',
          feature: 'device',
          result: isGranted ? 'granted' : 'denied',
          context: {'permissions_granted': isGranted},
        );
        return Right(isGranted);
      },
    );
  }
}