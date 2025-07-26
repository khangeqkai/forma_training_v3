import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/training_device_entity.dart';
import '../repositories/training_device_repository.dart';

class GetUserTrainingDevicesUsecase {
  final TrainingDeviceRepository repository;

  GetUserTrainingDevicesUsecase(this.repository);

  Future<Either<Failure, List<TrainingDeviceEntity>>> call(String userId) async {
    if (userId.trim().isEmpty) {
      return const Left(ValidationFailure(
        'User ID is required',
        'invalid_user_id',
      ));
    }

    final result = await repository.getUserTrainingDevices(userId);

    return result.fold(
      (failure) => Left(failure),
      (devices) => Right(devices),
    );
  }
}