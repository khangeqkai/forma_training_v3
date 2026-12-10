import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/training_device_entity.dart';
import '../../domain/repositories/training_device_repository.dart';
import '../../../../core/services/local_sync_status.dart';
import '../datasources/training_device_local_datasource.dart';
import '../models/training_device_model.dart';

/// Custom training devices, read from and written to the local database
/// only. PowerSync syncs them with the server; see [LocalSyncStatus].
class TrainingDeviceRepositoryImpl implements TrainingDeviceRepository {
  final TrainingDeviceLocalDataSource localDataSource;
  final LocalSyncStatus syncStatus;

  TrainingDeviceRepositoryImpl({
    required this.localDataSource,
    this.syncStatus = const LocalSyncStatus(),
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
      final localResult = await localDataSource.getUserTrainingDevices(userId);
      // Before the first sync, empty means "not downloaded yet", not "none".
      if (localResult.isEmpty && !syncStatus.hasSynced) {
        return const Left(LocalSyncStatus.notSyncedYet);
      }
      return Right(localResult.map((model) => model.toEntity()).toList());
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
  Future<Either<Failure, void>> deleteTrainingDevice(String deviceId) async {
    try {
      // First, get the device to find the userId for profile updates
      final deviceResult = await getTrainingDevice(deviceId);
      
      return await deviceResult.fold(
        (failure) async => Left(failure),
        (device) async {
          if (device == null) {
            return const Left(DatabaseFailure(
              'Training device not found',
              'training_device_not_found',
            ));
          }

          // Delete the device locally
          // PowerSync will handle syncing to remote automatically
          await localDataSource.deleteTrainingDevice(deviceId);
          
          return const Right(null);
        },
      );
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
      final localResult = await localDataSource.getTrainingDevice(deviceId);
      if (localResult != null) return Right(localResult.toEntity());
      if (!syncStatus.hasSynced) return const Left(LocalSyncStatus.notSyncedYet);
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