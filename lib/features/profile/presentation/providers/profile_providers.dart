import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/create_profile_usecase.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../domain/usecases/check_onboarding_complete_usecase.dart';

part 'profile_providers.g.dart';

@riverpod
SupabaseClient supabaseClient(SupabaseClientRef ref) {
  return Supabase.instance.client;
}

@riverpod
ProfileRemoteDataSource profileRemoteDataSource(ProfileRemoteDataSourceRef ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  return ProfileRemoteDataSourceImpl(supabaseClient);
}

@riverpod
ProfileRepository profileRepository(ProfileRepositoryRef ref) {
  final remoteDataSource = ref.watch(profileRemoteDataSourceProvider);
  return ProfileRepositoryImpl(remoteDataSource);
}

@riverpod
CreateProfileUsecase createProfileUsecase(CreateProfileUsecaseRef ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return CreateProfileUsecase(repository);
}

@riverpod
GetProfileUsecase getProfileUsecase(GetProfileUsecaseRef ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return GetProfileUsecase(repository);
}

@riverpod
UpdateProfileUsecase updateProfileUsecase(UpdateProfileUsecaseRef ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return UpdateProfileUsecase(repository);
}

@riverpod
CheckOnboardingCompleteUsecase checkOnboardingCompleteUsecase(CheckOnboardingCompleteUsecaseRef ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return CheckOnboardingCompleteUsecase(repository);
}