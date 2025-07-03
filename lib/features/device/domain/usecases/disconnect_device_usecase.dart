import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../repositories/device_repository.dart';

class DisconnectDeviceUsecase {
  final DeviceRepository repository;

  DisconnectDeviceUsecase(this.repository);

  Future<Either<Failure, void>> call(String deviceId) async {
    LoggerService.logSystemAction(
      action: 'device_disconnection',
      feature: 'device',
      context: {'device_id': deviceId},
      result: 'initiated',
    );

    final result = await repository.disconnectDevice(deviceId);
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'device_disconnection',
          feature: 'device',
          errorMessage: 'Failed to disconnect device',
          error: failure,
          context: {
            'device_id': deviceId,
            'error_code': failure.code,
            'error_message': failure.message,
          },
        );
        return Left(failure);
      },
      (success) {
        LoggerService.logBusinessEvent(
          event: 'device_disconnected',
          feature: 'device',
          result: 'success',
          context: {'device_id': deviceId},
        );
        return Right(success);
      },
    );
  }
}