import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../data/datasources/profile_local_datasource.dart';
import '../../data/datasources/profile_picture_storage_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/datasources/climbing_grade_datasource.dart';
import '../../data/repositories/climbing_grade_repository_impl.dart';
import '../../domain/repositories/climbing_grade_repository.dart';
import '../../domain/usecases/create_profile_usecase.dart';
import '../../domain/usecases/complete_onboarding_usecase.dart';
import '../../../climbing_metrics/presentation/providers/climbing_metrics_providers.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../domain/usecases/check_onboarding_complete_usecase.dart';
import '../../domain/usecases/upload_profile_picture_usecase.dart';
import '../../domain/usecases/delete_profile_picture_usecase.dart';
import '../../domain/usecases/get_climbing_grades_usecase.dart';
import '../controllers/profile_controller.dart';

part 'profile_providers.g.dart';

@riverpod
ProfileRemoteDataSource profileRemoteDataSource(Ref ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  return ProfileRemoteDataSourceImpl(supabaseClient);
}

@riverpod
ProfileLocalDataSource profileLocalDataSource(Ref ref) {
  return ProfileLocalDataSourceImpl();
}

@riverpod
ProfilePictureStorageDataSource profilePictureStorageDataSource(Ref ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  return ProfilePictureStorageDataSource(supabaseClient: supabaseClient);
}

@riverpod
ProfileRepository profileRepository(Ref ref) {
  final remoteDataSource = ref.watch(profileRemoteDataSourceProvider);
  final localDataSource = ref.watch(profileLocalDataSourceProvider);
  final storageDataSource = ref.watch(profilePictureStorageDataSourceProvider);
  return ProfileRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
    storageDataSource: storageDataSource,
  );
}

@riverpod
CreateProfileUsecase createProfileUsecase(Ref ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return CreateProfileUsecase(repository);
}

@riverpod
CompleteOnboardingUsecase completeOnboardingUsecase(Ref ref) {
  return CompleteOnboardingUsecase(
    profiles: ref.watch(profileRepositoryProvider),
    metrics: ref.watch(climbingMetricsRepositoryProvider),
  );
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
UploadProfilePictureUsecase uploadProfilePictureUsecase(Ref ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return UploadProfilePictureUsecase(repository);
}

@riverpod
DeleteProfilePictureUsecase deleteProfilePictureUsecase(Ref ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return DeleteProfilePictureUsecase(repository);
}

@riverpod
SettingsRepository settingsRepository(Ref ref) {
  return SettingsRepositoryImpl();
}

@riverpod
ClimbingGradeDataSource climbingGradeDataSource(Ref ref) {
  return ClimbingGradeDataSourceImpl();
}

@riverpod
ClimbingGradeRepository climbingGradeRepository(Ref ref) {
  final dataSource = ref.watch(climbingGradeDataSourceProvider);
  return ClimbingGradeRepositoryImpl(dataSource: dataSource);
}

@riverpod
GetClimbingGradesUseCase getClimbingGradesUseCase(Ref ref) {
  final repository = ref.watch(climbingGradeRepositoryProvider);
  return GetClimbingGradesUseCase(repository);
}

@riverpod
Future<void> autoLoadUserProfile(Ref ref) async {
  final currentUser = ref.watch(currentUserProvider);
  
  if (currentUser != null) {
    await ref.read(profileControllerProvider.notifier).getProfile(currentUser.id);
  }
}