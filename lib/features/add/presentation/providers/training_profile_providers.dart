import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/training_profile_local_datasource.dart';
import '../../data/repositories/training_profile_repository_impl.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/repositories/training_profile_repository.dart';
import '../../domain/services/training_profile_order_service.dart';
import '../../../../core/providers/first_sync_provider.dart';

part 'training_profile_providers.g.dart';

/// Provider for TrainingProfileOrderService
@riverpod
TrainingProfileOrderService trainingProfileOrderService(Ref ref) {
  return const TrainingProfileOrderService();
}

/// Provider for TrainingProfileLocalDataSource
@riverpod
TrainingProfileLocalDataSource trainingProfileLocalDataSource(Ref ref) {
  // Note: Since TrainingProfileLocalDataSource uses static methods,
  // we don't actually need an instance, but we create one for consistency
  // and potential future refactoring to instance methods
  return TrainingProfileLocalDataSource();
}

/// Provider for TrainingProfileRepository
@riverpod
TrainingProfileRepository trainingProfileRepository(Ref ref) {
  return TrainingProfileRepositoryImpl(
    orderService: ref.watch(trainingProfileOrderServiceProvider),
  );
}

/// Async provider for loading training profiles
@riverpod
Future<List<TrainingProfileEntity>> trainingProfiles(Ref ref) async {
  // Loads again once the first sync has brought the data
  ref.watch(firstSyncProvider);
  final repository = ref.watch(trainingProfileRepositoryProvider);
  return repository.getTrainingProfiles();
}