import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/max_pull_session_entity.dart';
import '../../domain/repositories/max_pull_session_repository.dart';
import '../../domain/services/max_pull_data_validation_service.dart';
import '../../domain/usecases/save_max_pull_session_usecase.dart';
import '../../domain/usecases/get_max_pull_sessions_usecase.dart';
import '../../domain/usecases/delete_max_pull_session_usecase.dart';
import '../../domain/usecases/validate_device_hand_data_usecase.dart';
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

@riverpod
ValidateDeviceHandDataUseCase validateDeviceHandDataUsecase(Ref ref) {
  return ValidateDeviceHandDataUseCase(ref.read(maxPullSessionRepositoryProvider));
}

@riverpod
DeleteMaxPullSessionUseCase deleteMaxPullSessionUsecase(Ref ref) {
  return DeleteMaxPullSessionUseCase(ref.read(maxPullSessionRepositoryProvider));
}

// Services
@riverpod
MaxPullDataValidationService maxPullDataValidationService(Ref ref) {
  return MaxPullDataValidationService(ref.read(maxPullSessionRepositoryProvider));
}

// Data providers
@riverpod
Future<List<MaxPullSessionEntity>> maxPullSessions(Ref ref) async {
  final user = ref.watch(currentUserProvider);
  
  if (user == null) {
    return []; // Return empty list if no user is logged in
  }
  
  
  final useCase = ref.read(getMaxPullSessionsUsecaseProvider);
  final result = await useCase.call(GetMaxPullSessionsParams.recent(
    user.id,
    limit: 50,
  ));
  
  return result.fold(
    (failure) {
      throw Exception(failure.message);
    },
    (sessions) {
      return sessions;
    },
  );
}