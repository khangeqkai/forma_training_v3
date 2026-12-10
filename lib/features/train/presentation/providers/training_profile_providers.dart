import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/datasources/training_profile_local_datasource.dart';
import '../../data/repositories/training_profile_repository_impl.dart';
import '../../domain/repositories/training_profile_repository.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../../../core/providers/first_sync_provider.dart';

part 'training_profile_providers.g.dart';

/// Provides the local data source for training profiles
@riverpod
TrainingProfileLocalDataSource trainingProfileLocalDataSource(Ref ref) {
  return TrainingProfileLocalDataSourceImpl();
}

/// Provides the training profile repository
@riverpod
TrainingProfileRepository trainingProfileRepository(Ref ref) {
  return TrainingProfileRepositoryImpl(
    localDataSource: ref.watch(trainingProfileLocalDataSourceProvider),
  );
}

/// Fetch training profile by ID
@riverpod
Future<TrainingProfileEntity?> trainingProfileById(Ref ref, {required String profileId}) async {
  // Loads again once the first sync has brought the data
  ref.watch(firstSyncProvider);
  final repository = ref.watch(trainingProfileRepositoryProvider);
  final result = await repository.getTrainingProfile(profileId);

  return result.fold(
    (failure) => null,
    (profile) => profile,
  );
}
