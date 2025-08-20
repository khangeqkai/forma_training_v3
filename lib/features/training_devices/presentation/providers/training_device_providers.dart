import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../data/datasources/training_device_local_datasource.dart';
import '../../data/datasources/training_device_remote_datasource.dart';
import '../../data/repositories/training_device_repository_impl.dart';
import '../../domain/repositories/training_device_repository.dart';
import '../../domain/usecases/create_training_device_usecase.dart';
import '../../domain/usecases/get_user_training_devices_usecase.dart';
import '../../domain/usecases/update_training_device_usecase.dart';
import '../../domain/usecases/delete_training_device_usecase.dart';
import '../../../train/presentation/providers/endurance_profile_providers.dart';

part 'training_device_providers.g.dart';

@riverpod
TrainingDeviceLocalDataSource trainingDeviceLocalDataSource(
    Ref ref) {
  return TrainingDeviceLocalDataSourceImpl();
}

@riverpod
TrainingDeviceRemoteDataSource trainingDeviceRemoteDataSource(
    Ref ref) {
  return TrainingDeviceRemoteDataSourceImpl(
    supabaseClient: ref.watch(supabaseClientProvider),
  );
}

@riverpod
TrainingDeviceRepository trainingDeviceRepository(
    Ref ref) {
  return TrainingDeviceRepositoryImpl(
    localDataSource: ref.watch(trainingDeviceLocalDataSourceProvider),
    remoteDataSource: ref.watch(trainingDeviceRemoteDataSourceProvider),
    enduranceProfileRepository: ref.watch(enduranceProfileRepositoryProvider),
  );
}

@riverpod
CreateTrainingDeviceUsecase createTrainingDeviceUsecase(
    Ref ref) {
  return CreateTrainingDeviceUsecase(
    ref.watch(trainingDeviceRepositoryProvider),
  );
}

@riverpod
GetUserTrainingDevicesUsecase getUserTrainingDevicesUsecase(
    Ref ref) {
  return GetUserTrainingDevicesUsecase(
    ref.watch(trainingDeviceRepositoryProvider),
  );
}

@riverpod
UpdateTrainingDeviceUsecase updateTrainingDeviceUsecase(
    Ref ref) {
  return UpdateTrainingDeviceUsecase(
    ref.watch(trainingDeviceRepositoryProvider),
  );
}

@riverpod
DeleteTrainingDeviceUsecase deleteTrainingDeviceUsecase(
    Ref ref) {
  return DeleteTrainingDeviceUsecase(
    ref.watch(trainingDeviceRepositoryProvider),
  );
}