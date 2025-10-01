import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/repositories/training_profile_repository.dart';
import '../providers/training_profile_providers.dart';

part 'training_profile_controller.freezed.dart';
part 'training_profile_controller.g.dart';

@freezed
class TrainingProfileState with _$TrainingProfileState {
  const factory TrainingProfileState({
    @Default([]) List<TrainingProfileEntity> profiles,
    @Default(false) bool isLoading,
    String? errorMessage,
  }) = _TrainingProfileState;
}

@riverpod
class TrainingProfileController extends _$TrainingProfileController {
  @override
  TrainingProfileState build() {
    return const TrainingProfileState();
  }

  TrainingProfileRepository get _repository =>
      ref.read(trainingProfileRepositoryProvider);

  /// Create a new training profile
  Future<void> createProfile(TrainingProfileEntity profile) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _repository.createTrainingProfile(profile);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (createdProfile) {
        // Add the new profile to the list
        final updatedProfiles = [...state.profiles, createdProfile];
        state = state.copyWith(
          profiles: updatedProfiles,
          isLoading: false,
          errorMessage: null,
        );
      },
    );
  }

  /// Load all profiles for a user
  Future<void> loadUserProfiles(String userId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _repository.getUserTrainingProfiles(userId);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (profiles) {
        state = state.copyWith(
          profiles: profiles,
          isLoading: false,
          errorMessage: null,
        );
      },
    );
  }

  /// Alias for loadUserProfiles
  Future<void> loadProfiles(String userId) => loadUserProfiles(userId);

  /// Delete a training profile
  Future<void> deleteProfile(String profileId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _repository.deleteTrainingProfile(profileId);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (_) {
        // Remove the deleted profile from the list
        final updatedProfiles = state.profiles
            .where((profile) => profile.id != profileId)
            .toList();
        state = state.copyWith(
          profiles: updatedProfiles,
          isLoading: false,
          errorMessage: null,
        );
      },
    );
  }

  /// Get a specific training profile
  Future<TrainingProfileEntity?> getProfile(String profileId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _repository.getTrainingProfile(profileId);

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return null;
      },
      (profile) {
        state = state.copyWith(isLoading: false, errorMessage: null);
        return profile;
      },
    );
  }

  /// Update an existing training profile
  Future<void> updateProfile(TrainingProfileEntity profile) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _repository.updateTrainingProfile(profile);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (updatedProfile) {
        // Update the profile in the list
        final updatedProfiles = state.profiles.map((p) {
          return p.id == updatedProfile.id ? updatedProfile : p;
        }).toList();
        state = state.copyWith(
          profiles: updatedProfiles,
          isLoading: false,
          errorMessage: null,
        );
      },
    );
  }
}
