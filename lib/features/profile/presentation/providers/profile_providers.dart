import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/usecases/create_profile_usecase.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../domain/usecases/check_onboarding_complete_usecase.dart';

part 'profile_providers.g.dart';

@riverpod
ProfileRemoteDataSource profileRemoteDataSource(Ref ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  return ProfileRemoteDataSourceImpl(supabaseClient);
}

@riverpod
ProfileRepository profileRepository(Ref ref) {
  final remoteDataSource = ref.watch(profileRemoteDataSourceProvider);
  return ProfileRepositoryImpl(remoteDataSource);
}

@riverpod
CreateProfileUsecase createProfileUsecase(Ref ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return CreateProfileUsecase(repository);
}

@riverpod
GetProfileUsecase getProfileUsecase(Ref ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return GetProfileUsecase(repository);
}

@riverpod
UpdateProfileUsecase updateProfileUsecase(Ref ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return UpdateProfileUsecase(repository);
}

@riverpod
CheckOnboardingCompleteUsecase checkOnboardingCompleteUsecase(Ref ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return CheckOnboardingCompleteUsecase(repository);
}

@riverpod
SettingsRepository settingsRepository(Ref ref) {
  return SettingsRepositoryImpl();
}