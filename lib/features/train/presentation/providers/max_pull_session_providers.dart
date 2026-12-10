import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/max_pull_session_entity.dart';
import '../../domain/repositories/max_pull_session_repository.dart';
import '../../domain/usecases/save_max_pull_session_usecase.dart';
import '../../domain/usecases/get_max_pull_sessions_usecase.dart';
import '../../domain/usecases/delete_max_pull_session_usecase.dart';
import '../../domain/usecases/validate_device_hand_data_usecase.dart';
import '../../data/repositories/max_pull_session_repository_impl.dart';
import '../../data/datasources/max_pull_session_local_datasource.dart';
import '../../../../core/providers/first_sync_provider.dart';

part 'max_pull_session_providers.g.dart';

// Data sources
@riverpod
MaxPullSessionLocalDataSource maxPullSessionLocalDataSource(Ref ref) {
  return MaxPullSessionLocalDataSourceImpl();
}

// Repository
@riverpod
MaxPullSessionRepository maxPullSessionRepository(Ref ref) {
  return MaxPullSessionRepositoryImpl(
    localDataSource: ref.read(maxPullSessionLocalDataSourceProvider),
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

// Data providers
@riverpod
Future<List<MaxPullSessionEntity>> maxPullSessions(Ref ref) async {
  // Loads again once the first sync has brought the data
  ref.watch(firstSyncProvider);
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

/// One max pull session by id, at any age (the list above holds only the
/// most recent). Throws the repository's failure, e.g. not found.
@riverpod
Future<MaxPullSessionEntity> maxPullSessionById(
    Ref ref, String sessionId) async {
  // Loads again once the first sync has brought the data
  ref.watch(firstSyncProvider);
  final result =
      await ref.read(getSingleMaxPullSessionUsecaseProvider)(sessionId);
  return result.fold((failure) => throw failure, (session) => session);
}
