import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../providers/endurance_profile_providers.dart';

part 'endurance_profile_controller.g.dart';
part 'endurance_profile_controller.freezed.dart';

@freezed
class EnduranceProfileState with _$EnduranceProfileState {
  const factory EnduranceProfileState({
    @Default(false) bool isLoading,
    @Default([]) List<EnduranceProfileEntity> profiles,
    EnduranceProfileEntity? selectedProfile,
    String? error,
  }) = _EnduranceProfileState;
}

@Riverpod(keepAlive: true)
class EnduranceProfileController extends _$EnduranceProfileController {
  @override
  EnduranceProfileState build() {
    return const EnduranceProfileState();
  }

  Future<void> loadProfiles(String userId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(getEnduranceProfilesUsecaseProvider);
      final result = await usecase(userId);

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
          );
        },
        (profiles) {
          print('DEBUG: loadProfiles - loaded ${profiles.length} profiles from database');
          for (final profile in profiles) {
            print('DEBUG: - Profile: id=${profile.id}, name=${profile.name}, isDefault=${profile.isDefault}, repsPerSet=${profile.repsPerSet}');
          }
          
          // Always ensure default profile is included in the list
          final allProfiles = <EnduranceProfileEntity>[];
          
          // Add default profile first
          allProfiles.add(EnduranceProfileEntity.defaultProfile);
          
          // Add user-created profiles (filter out any that might have 'default' id to avoid duplicates)
          allProfiles.addAll(profiles.where((p) => p.id != 'default'));
          
          EnduranceProfileEntity? selected = state.selectedProfile;
          
          // If no profile is selected, prefer custom profile over default
          if (selected == null) {
            final customProfiles = profiles.where((p) => !p.isDefault);
            selected = customProfiles.isNotEmpty 
                ? customProfiles.first 
                : EnduranceProfileEntity.defaultProfile;
            print('DEBUG: No profile selected, chose: id=${selected.id}, name=${selected.name}, repsPerSet=${selected.repsPerSet}');
          }
          // If selected profile is not in the list anymore, select default
          else if (!allProfiles.any((p) => p.id == selected!.id)) {
            selected = EnduranceProfileEntity.defaultProfile;
          }
          
          state = state.copyWith(
            isLoading: false,
            profiles: allProfiles,
            selectedProfile: selected,
            error: null,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load profiles. Please try again.',
      );
    }
  }

  Future<bool> createProfile({
    required String userId,
    required EnduranceProfileEntity profile,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(createEnduranceProfileUsecaseProvider);
      final result = await usecase(profile, userId);

      return result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
          );
          return false;
        },
        (createdProfile) {
          // Add to current list (maintain default profile at beginning) and select it
          final updatedProfiles = <EnduranceProfileEntity>[];
          updatedProfiles.add(EnduranceProfileEntity.defaultProfile);
          updatedProfiles.add(createdProfile);
          updatedProfiles.addAll(state.profiles.where((p) => p.id != 'default'));
          
          state = state.copyWith(
            isLoading: false,
            profiles: updatedProfiles,
            selectedProfile: createdProfile,
            error: null,
          );
          return true;
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to create profile. Please try again.',
      );
      return false;
    }
  }

  Future<bool> updateProfile({
    required String userId,
    required EnduranceProfileEntity profile,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(updateEnduranceProfileUsecaseProvider);
      final result = await usecase(profile, userId);

      return result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
          );
          return false;
        },
        (updatedProfile) {
          // Update in current list
          final updatedList = state.profiles
              .map((p) => p.id == updatedProfile.id ? updatedProfile : p)
              .toList();
          
          state = state.copyWith(
            isLoading: false,
            profiles: updatedList,
            selectedProfile: state.selectedProfile?.id == updatedProfile.id 
                ? updatedProfile 
                : state.selectedProfile,
            error: null,
          );
          return true;
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update profile. Please try again.',
      );
      return false;
    }
  }

  void selectProfile(EnduranceProfileEntity profile) {
    state = state.copyWith(selectedProfile: profile);
  }

  void clearError() {
    if (state.error != null) {
      state = state.copyWith(error: null);
    }
  }

  Future<bool> deleteProfile(String profileId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(deleteEnduranceProfileUsecaseProvider);
      final result = await usecase(profileId);

      return result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
          );
          return false;
        },
        (_) {
          // Remove from current list
          final updatedList = state.profiles
              .where((p) => p.id != profileId)
              .toList();
          
          // If deleted profile was selected, select default
          EnduranceProfileEntity? newSelected = state.selectedProfile;
          if (state.selectedProfile?.id == profileId) {
            newSelected = updatedList.isNotEmpty 
                ? updatedList.first 
                : EnduranceProfileEntity.defaultProfile;
          }
          
          state = state.copyWith(
            isLoading: false,
            profiles: updatedList,
            selectedProfile: newSelected,
            error: null,
          );
          return true;
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to delete profile. Please try again.',
      );
      return false;
    }
  }

  void reset() {
    state = const EnduranceProfileState();
  }
}