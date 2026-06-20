import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/training_session_save_repository.dart';
import '../../domain/usecases/save_training_session_usecase.dart';
import '../../data/repositories/training_session_save_repository_impl.dart';
import '../../data/datasources/training_session_save_local_datasource.dart';

part 'training_session_save_providers.g.dart';

// Data source
@riverpod
TrainingSessionSaveLocalDataSource trainingSessionSaveLocalDataSource(Ref ref) {
  return TrainingSessionSaveLocalDataSourceImpl();
}

// Repository
@riverpod
TrainingSessionSaveRepository trainingSessionSaveRepository(Ref ref) {
  return TrainingSessionSaveRepositoryImpl(
    localDataSource: ref.watch(trainingSessionSaveLocalDataSourceProvider),
  );
}

// Use case
@riverpod
SaveTrainingSessionUseCase saveTrainingSessionUsecase(Ref ref) {
  return SaveTrainingSessionUseCase(
    ref.watch(trainingSessionSaveRepositoryProvider),
  );
}
