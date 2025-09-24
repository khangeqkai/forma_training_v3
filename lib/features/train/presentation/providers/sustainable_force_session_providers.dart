import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    Ref ref) {
  return SustainableForceSessionLocalDataSourceImpl();
}

@Riverpod(keepAlive: true)
SustainableForceSessionRemoteDataSource sustainableForceSessionRemoteDataSource(
    Ref ref) {
  return SustainableForceSessionRemoteDataSourceImpl();
}

// Repository
@Riverpod(keepAlive: true)
SustainableForceSessionRepository sustainableForceSessionRepository(
    Ref ref) {
  return SustainableForceSessionRepositoryImpl(
    localDataSource: ref.watch(sustainableForceSessionLocalDataSourceProvider),
    remoteDataSource: ref.watch(sustainableForceSessionRemoteDataSourceProvider),
  );
}

// Use Cases
@Riverpod(keepAlive: true)
SaveSustainableForceSessionUseCase saveSustainableForceSessionUseCase(
    Ref ref) {
  return SaveSustainableForceSessionUseCase(
    ref.watch(sustainableForceSessionRepositoryProvider),
  );
}

@Riverpod(keepAlive: true)
GetSustainableForceSessionsUseCase getSustainableForceSessionsUseCase(
    Ref ref) {
  return GetSustainableForceSessionsUseCase(
    ref.watch(sustainableForceSessionRepositoryProvider),
  );
}

@Riverpod(keepAlive: true)
DeleteSustainableForceSessionUseCase deleteSustainableForceSessionUseCase(
    Ref ref) {
  return DeleteSustainableForceSessionUseCase(
    ref.watch(sustainableForceSessionRepositoryProvider),
  );
}