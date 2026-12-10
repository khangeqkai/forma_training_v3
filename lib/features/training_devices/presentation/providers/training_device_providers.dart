import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/training_device_local_datasource.dart';
import '../../data/repositories/training_device_repository_impl.dart';
import '../../domain/repositories/training_device_repository.dart';
import '../../domain/usecases/create_training_device_usecase.dart';
import '../../domain/usecases/get_user_training_devices_usecase.dart';
import '../../domain/usecases/delete_training_device_usecase.dart';

part 'training_device_providers.g.dart';

@riverpod
TrainingDeviceLocalDataSource trainingDeviceLocalDataSource(
    Ref ref) {
  return TrainingDeviceLocalDataSourceImpl();
}

@riverpod
TrainingDeviceRepository trainingDeviceRepository(
    Ref ref) {
  return TrainingDeviceRepositoryImpl(
    localDataSource: ref.watch(trainingDeviceLocalDataSourceProvider),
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
DeleteTrainingDeviceUsecase deleteTrainingDeviceUsecase(
    Ref ref) {
  return DeleteTrainingDeviceUsecase(
    ref.watch(trainingDeviceRepositoryProvider),
  );
}