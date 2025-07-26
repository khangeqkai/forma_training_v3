import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/training_device_entity.dart';
import '../../domain/repositories/training_device_repository.dart';
import '../datasources/training_device_remote_datasource.dart';
import '../datasources/training_device_local_datasource.dart';
import '../models/training_device_model.dart';

class TrainingDeviceRepositoryImpl implements TrainingDeviceRepository {
  final TrainingDeviceRemoteDataSource remoteDataSource;
  final TrainingDeviceLocalDataSource localDataSource;

  TrainingDeviceRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, TrainingDeviceEntity>> createTrainingDevice(
      TrainingDeviceEntity device) async {
    try {
      final model = TrainingDeviceModelX.fromEntity(device);
      
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.createTrainingDevice(model);
      
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to create training device. Please try again.',
        'create_training_device_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<TrainingDeviceEntity>>> getUserTrainingDevices(
      String userId) async {
    try {
      // Try local data source first for offline-first approach
      final localResult = await localDataSource.getUserTrainingDevices(userId);
      if (localResult.isNotEmpty) {
        return Right(localResult.map((model) => model.toEntity()).toList());
      }

      // If not found locally, try remote data source
      try {
        final remoteResult = await remoteDataSource.getUserTrainingDevices(userId);
        
        // Store in local database for future use
        for (final device in remoteResult) {
          try {
            await localDataSource.createTrainingDevice(device);
          } catch (e) {
            // Continue if individual device fails to save locally
          }
        }
        
        return Right(remoteResult.map((model) => model.toEntity()).toList());
      } catch (e) {
        // If remote also fails, return empty list (user might not have devices)
        return const Right([]);
      }
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get training devices. Please try again.',
        'get_user_training_devices_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, TrainingDeviceEntity>> updateTrainingDevice(
      TrainingDeviceEntity device) async {
    try {
      final model = TrainingDeviceModelX.fromEntity(device);
      
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      final result = await localDataSource.updateTrainingDevice(model);
      
      return Right(result.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to update training device. Please try again.',
        'update_training_device_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTrainingDevice(String deviceId) async {
    try {
      // Use local data source for offline-first approach
      // PowerSync will handle syncing to remote automatically
      await localDataSource.deleteTrainingDevice(deviceId);
      
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to delete training device. Please try again.',
        'delete_training_device_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, TrainingDeviceEntity?>> getTrainingDevice(
      String deviceId) async {
    try {
      // Try local data source first
      final localResult = await localDataSource.getTrainingDevice(deviceId);
      if (localResult != null) {
        return Right(localResult.toEntity());
      }

      // If not found locally, try remote data source
      try {
        final remoteResult = await remoteDataSource.getTrainingDevice(deviceId);
        if (remoteResult != null) {
          // Store in local database for future use
          try {
            await localDataSource.createTrainingDevice(remoteResult);
          } catch (e) {
            // Continue if save to local fails
          }
          return Right(remoteResult.toEntity());
        }
      } catch (e) {
        // Continue if remote fails
      }

      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to get training device. Please try again.',
        'get_training_device_failed',
      ));
    }
  }
}