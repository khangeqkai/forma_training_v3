import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/training_device_entity.dart';

abstract class TrainingDeviceRepository {
  Future<Either<Failure, TrainingDeviceEntity>> createTrainingDevice(
      TrainingDeviceEntity device);
  
  Future<Either<Failure, List<TrainingDeviceEntity>>> getUserTrainingDevices(
      String userId);
  
  Future<Either<Failure, TrainingDeviceEntity>> updateTrainingDevice(
      TrainingDeviceEntity device);
  
  Future<Either<Failure, void>> deleteTrainingDevice(String deviceId);
  
  Future<Either<Failure, TrainingDeviceEntity?>> getTrainingDevice(
      String deviceId);
}