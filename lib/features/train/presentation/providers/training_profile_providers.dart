import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/datasources/training_profile_local_datasource.dart';
import '../../data/datasources/training_profile_remote_datasource.dart';
import '../../data/repositories/training_profile_repository_impl.dart';
import '../../domain/repositories/training_profile_repository.dart';

part 'training_profile_providers.g.dart';

/// Provides the Supabase client instance
@riverpod
SupabaseClient supabaseClient(SupabaseClientRef ref) {
  return Supabase.instance.client;
}

/// Provides the local data source for training profiles
@riverpod
TrainingProfileLocalDataSource trainingProfileLocalDataSource(
    TrainingProfileLocalDataSourceRef ref) {
  return TrainingProfileLocalDataSourceImpl();
}

/// Provides the remote data source for training profiles
@riverpod
TrainingProfileRemoteDataSource trainingProfileRemoteDataSource(
    TrainingProfileRemoteDataSourceRef ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  return TrainingProfileRemoteDataSourceImpl(supabaseClient: supabaseClient);
}

/// Provides the training profile repository
@riverpod
TrainingProfileRepository trainingProfileRepository(
    TrainingProfileRepositoryRef ref) {
  final localDataSource = ref.watch(trainingProfileLocalDataSourceProvider);
  final remoteDataSource = ref.watch(trainingProfileRemoteDataSourceProvider);

  return TrainingProfileRepositoryImpl(
    localDataSource: localDataSource,
    remoteDataSource: remoteDataSource,
  );
}
