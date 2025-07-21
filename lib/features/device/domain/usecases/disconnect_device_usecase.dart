import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/device_repository.dart';

class DisconnectDeviceUsecase {
  final DeviceRepository repository;

  DisconnectDeviceUsecase(this.repository);

  Future<Either<Failure, void>> call(String deviceId) async {
    final result = await repository.disconnectDevice(deviceId);
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (success) {
        return Right(success);
      },
    );
  }
}