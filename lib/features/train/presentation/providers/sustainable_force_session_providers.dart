import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/datasources/sustainable_force_session_local_datasource.dart';
import '../../data/datasources/sustainable_force_session_remote_datasource.dart';
import '../../data/repositories/sustainable_force_session_repository_impl.dart';
import '../../domain/repositories/sustainable_force_session_repository.dart';
import '../../domain/usecases/save_sustainable_force_session_usecase.dart';
import '../../domain/usecases/get_sustainable_force_sessions_usecase.dart';
import '../../domain/usecases/delete_sustainable_force_session_usecase.dart';

part 'sustainable_force_session_providers.g.dart';

// Data Sources
@Riverpod(keepAlive: true)
SustainableForceSessionLocalDataSource sustainableForceSessionLocalDataSource(
    SustainableForceSessionLocalDataSourceRef ref) {
  return SustainableForceSessionLocalDataSourceImpl();
}

@Riverpod(keepAlive: true)
SustainableForceSessionRemoteDataSource sustainableForceSessionRemoteDataSource(
    SustainableForceSessionRemoteDataSourceRef ref) {
  return SustainableForceSessionRemoteDataSourceImpl();
}

// Repository
@Riverpod(keepAlive: true)
SustainableForceSessionRepository sustainableForceSessionRepository(
    SustainableForceSessionRepositoryRef ref) {
  return SustainableForceSessionRepositoryImpl(
    localDataSource: ref.watch(sustainableForceSessionLocalDataSourceProvider),
    remoteDataSource: ref.watch(sustainableForceSessionRemoteDataSourceProvider),
  );
}

// Use Cases
@Riverpod(keepAlive: true)
SaveSustainableForceSessionUseCase saveSustainableForceSessionUseCase(
    SaveSustainableForceSessionUseCaseRef ref) {
  return SaveSustainableForceSessionUseCase(
    ref.watch(sustainableForceSessionRepositoryProvider),
  );
}

@Riverpod(keepAlive: true)
GetSustainableForceSessionsUseCase getSustainableForceSessionsUseCase(
    GetSustainableForceSessionsUseCaseRef ref) {
  return GetSustainableForceSessionsUseCase(
    ref.watch(sustainableForceSessionRepositoryProvider),
  );
}

@Riverpod(keepAlive: true)
DeleteSustainableForceSessionUseCase deleteSustainableForceSessionUseCase(
    DeleteSustainableForceSessionUseCaseRef ref) {
  return DeleteSustainableForceSessionUseCase(
    ref.watch(sustainableForceSessionRepositoryProvider),
  );
}