import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../entities/ble_device_entity.dart';
import '../repositories/device_repository.dart';

class ConnectToDeviceUsecase {
  final DeviceRepository repository;

  ConnectToDeviceUsecase(this.repository);

  Future<Either<Failure, void>> call(String deviceId) async {
    final stopwatch = LoggerService.startPerformanceTracking('device_connection', feature: 'device');
    
    LoggerService.logSystemAction(
      action: 'device_connection',
      feature: 'device',
      context: {'device_id': deviceId},
      result: 'initiated',
    );

    final result = await repository.connectToDevice(deviceId);
    
    return result.fold(
      (failure) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'device_connection',
          feature: 'device',
          result: 'failed',
          context: {
            'device_id': deviceId,
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        
        LoggerService.logError(
          action: 'device_connection',
          feature: 'device',
          errorMessage: 'Failed to connect to device',
          error: failure,
          context: {
            'device_id': deviceId,
            'failure_code': failure.code,
            'failure_message': failure.message,
          },
        );
        
        return Left(failure);
      },
      (success) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'device_connection',
          feature: 'device',
          result: 'success',
          context: {'device_id': deviceId},
        );
        
        LoggerService.logBusinessEvent(
          event: 'device_connected',
          feature: 'device',
          result: 'success',
          context: {'device_id': deviceId},
        );
        
        return Right(success);
      },
    );
  }

  Stream<BleDeviceEntity> watchConnectionState(String deviceId) {
    LoggerService.logSystemAction(
      action: 'watch_connection_state',
      feature: 'device',
      context: {'device_id': deviceId},
      result: 'stream_started',
    );
    
    return repository.watchConnectionState(deviceId);
  }

  Future<Either<Failure, List<BleDeviceEntity>>> getConnectedDevices() async {
    LoggerService.logSystemAction(
      action: 'get_connected_devices',
      feature: 'device',
      result: 'initiated',
    );

    final result = await repository.getConnectedDevices();
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'get_connected_devices',
          feature: 'device',
          errorMessage: 'Failed to get connected devices',
          error: failure,
          context: {
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        return Left(failure);
      },
      (devices) {
        LoggerService.logSystemAction(
          action: 'get_connected_devices',
          feature: 'device',
          result: 'success',
          context: {
            'device_count': devices.length,
            'device_ids': devices.map((d) => d.id).toList(),
          },
        );
        return Right(devices);
      },
    );
  }
}