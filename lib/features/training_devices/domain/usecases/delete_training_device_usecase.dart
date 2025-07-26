import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/training_device_repository.dart';

class DeleteTrainingDeviceUsecase {
  final TrainingDeviceRepository repository;

  DeleteTrainingDeviceUsecase(this.repository);

  Future<Either<Failure, void>> call(String deviceId) async {
    if (deviceId.trim().isEmpty) {
      return const Left(ValidationFailure(
        'Device ID is required',
        'invalid_device_id',
      ));
    }

    final result = await repository.deleteTrainingDevice(deviceId);

    return result.fold(
      (failure) => Left(failure),
      (_) => const Right(null),
    );
  }
}