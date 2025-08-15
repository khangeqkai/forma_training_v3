import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../data/datasources/endurance_profile_local_datasource.dart';
import '../../data/datasources/endurance_profile_remote_datasource.dart';
import '../../data/repositories/endurance_profile_repository_impl.dart';
import '../../domain/repositories/endurance_profile_repository.dart';
import '../../domain/usecases/create_endurance_profile_usecase.dart';
import '../../domain/usecases/delete_endurance_profile_usecase.dart';
import '../../domain/usecases/get_endurance_profiles_usecase.dart';
import '../../domain/usecases/update_endurance_profile_usecase.dart';

part 'endurance_profile_providers.g.dart';

@riverpod
EnduranceProfileLocalDataSource enduranceProfileLocalDataSource(
    Ref ref) {
  return EnduranceProfileLocalDataSourceImpl();
}

@riverpod
EnduranceProfileRemoteDataSource enduranceProfileRemoteDataSource(
    Ref ref) {
  return EnduranceProfileRemoteDataSourceImpl(
    supabaseClient: ref.watch(supabaseClientProvider),
  );
}

@riverpod
EnduranceProfileRepository enduranceProfileRepository(
    Ref ref) {
  return EnduranceProfileRepositoryImpl(
    localDataSource: ref.watch(enduranceProfileLocalDataSourceProvider),
    remoteDataSource: ref.watch(enduranceProfileRemoteDataSourceProvider),
  );
}

@riverpod
CreateEnduranceProfileUsecase createEnduranceProfileUsecase(
    Ref ref) {
  return CreateEnduranceProfileUsecase(
    ref.watch(enduranceProfileRepositoryProvider),
  );
}

@riverpod
GetEnduranceProfilesUsecase getEnduranceProfilesUsecase(
    Ref ref) {
  return GetEnduranceProfilesUsecase(
    ref.watch(enduranceProfileRepositoryProvider),
  );
}

@riverpod
UpdateEnduranceProfileUsecase updateEnduranceProfileUsecase(
    Ref ref) {
  return UpdateEnduranceProfileUsecase(
    ref.watch(enduranceProfileRepositoryProvider),
  );
}

@riverpod
DeleteEnduranceProfileUsecase deleteEnduranceProfileUsecase(
    Ref ref) {
  return DeleteEnduranceProfileUsecase(
    ref.watch(enduranceProfileRepositoryProvider),
  );
}