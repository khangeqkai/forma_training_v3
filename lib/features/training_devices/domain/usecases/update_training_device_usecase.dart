import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/training_device_entity.dart';
import '../repositories/training_device_repository.dart';

class UpdateTrainingDeviceUsecase {
  final TrainingDeviceRepository repository;

  UpdateTrainingDeviceUsecase(this.repository);

  Future<Either<Failure, TrainingDeviceEntity>> call(
      TrainingDeviceEntity device) async {
    // Validate device before updating
    if (!device.isSizeValid) {
      final range = device.sizeRange;
      return Left(ValidationFailure(
        'Size must be between ${range['min']!.toInt()}mm and ${range['max']!.toInt()}mm',
        'invalid_device_size',
      ));
    }

    if (!device.isNicknameValid) {
      return const Left(ValidationFailure(
        'Nickname must be 1-16 characters long',
        'invalid_device_nickname',
      ));
    }

    final result = await repository.updateTrainingDevice(device);

    return result.fold(
      (failure) => Left(failure),
      (updatedDevice) => Right(updatedDevice),
    );
  }
}