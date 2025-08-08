import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../domain/repositories/max_pull_session_repository.dart';
import '../../domain/usecases/save_max_pull_session_usecase.dart';
import '../../domain/usecases/get_max_pull_sessions_usecase.dart';
import '../../data/repositories/max_pull_session_repository_impl.dart';
import '../../data/datasources/max_pull_session_local_datasource.dart';
import '../../data/datasources/max_pull_session_remote_datasource.dart';

part 'max_pull_session_providers.g.dart';

// Data sources
@riverpod
MaxPullSessionLocalDataSource maxPullSessionLocalDataSource(Ref ref) {
  return MaxPullSessionLocalDataSourceImpl();
}

@riverpod
MaxPullSessionRemoteDataSource maxPullSessionRemoteDataSource(Ref ref) {
  return MaxPullSessionRemoteDataSourceImpl(ref.read(supabaseClientProvider));
}

// Repository
@riverpod
MaxPullSessionRepository maxPullSessionRepository(Ref ref) {
  return MaxPullSessionRepositoryImpl(
    localDataSource: ref.read(maxPullSessionLocalDataSourceProvider),
    remoteDataSource: ref.read(maxPullSessionRemoteDataSourceProvider),
  );
}

// Use cases
@riverpod
SaveMaxPullSessionUseCase saveMaxPullSessionUsecase(Ref ref) {
  return SaveMaxPullSessionUseCase(ref.read(maxPullSessionRepositoryProvider));
}

@riverpod
GetMaxPullSessionsUseCase getMaxPullSessionsUsecase(Ref ref) {
  return GetMaxPullSessionsUseCase(ref.read(maxPullSessionRepositoryProvider));
}

@riverpod
GetSingleMaxPullSessionUseCase getSingleMaxPullSessionUsecase(Ref ref) {
  return GetSingleMaxPullSessionUseCase(ref.read(maxPullSessionRepositoryProvider));
}