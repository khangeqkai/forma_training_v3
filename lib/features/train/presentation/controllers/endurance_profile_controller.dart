import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../domain/services/endurance_profile_order_service.dart';
import '../../domain/usecases/copy_endurance_profile_usecase.dart';
import '../providers/endurance_profile_providers.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';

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
        (profiles) async {
          
          // Always ensure default profiles are included in the list
          final allProfiles = <EnduranceProfileEntity>[];
          
          // Get default device ID if available
          final deviceState = ref.read(trainingDeviceControllerProvider);
          final defaultDevice = deviceState.devices.where((d) => d.id == '00000000-0000-0000-0000-000000000001').firstOrNull;
          
          // Calculate targets for all three profiles based on climbing grades
          // NO FALLBACKS - if calculation fails, show error to user
          late final EnduranceProfileEntity defaultProfile;
          late final EnduranceProfileEntity maxStrengthProfile;
          late final EnduranceProfileEntity powerEnduranceProfile;
          
          try {
            final calculateEnduranceTargetUsecase = ref.read(calculateEnduranceTargetUsecaseProvider);
            final calculateMaxStrengthTargetUsecase = ref.read(calculateMaxStrengthTargetUsecaseProvider);
            final calculatePowerEnduranceTargetUsecase = ref.read(calculatePowerEnduranceTargetUsecaseProvider);
            
            final enduranceTargetResult = await calculateEnduranceTargetUsecase(userId);
            final maxStrengthTargetResult = await calculateMaxStrengthTargetUsecase(userId);
            final powerEnduranceTargetResult = await calculatePowerEnduranceTargetUsecase(userId);
            
            await enduranceTargetResult.fold(
              (failure) async {
                // NO FALLBACK - throw error to force user to complete profile
                throw Exception('Cannot create endurance profile: ${failure.message}');
              },
              (enduranceTarget) async {
                if (enduranceTarget == null) {
                  // User has no climbing metrics at all - force them to complete profile
                  throw Exception('Complete your climbing profile to use endurance training');
                }
                
                // Use calculated target with manual mode - power values are direct kg amounts
                defaultProfile = EnduranceProfileEntity.defaultProfile.copyWith(
                  preferredDeviceId: defaultDevice?.id,
                  powerMode: PowerMode.manual,
                  setsConfig: [
                    SetConfig(reps: 12, power: enduranceTarget.targetWeightKg.round()), // Direct kg value for set 1
                    SetConfig(reps: 12, power: enduranceTarget.targetWeightKg.round()), // Direct kg value for set 2
                  ],
                );
              },
            );

            await maxStrengthTargetResult.fold(
              (failure) async {
                // NO FALLBACK - throw error to force user to complete profile
                throw Exception('Cannot create max strength profile: ${failure.message}');
              },
              (maxStrengthTarget) async {
                if (maxStrengthTarget == null) {
                  // User has no climbing metrics at all - force them to complete profile
                  throw Exception('Complete your climbing profile to use max strength training');
                }
                
                // Use calculated target with manual mode - power values are direct kg amounts
                maxStrengthProfile = EnduranceProfileEntity.maxStrengthProfile.copyWith(
                  preferredDeviceId: defaultDevice?.id,
                  powerMode: PowerMode.manual,
                  setsConfig: [
                    SetConfig(reps: 1, power: maxStrengthTarget.targetWeightKg.round()), // Direct kg value for set 1
                    SetConfig(reps: 1, power: maxStrengthTarget.targetWeightKg.round()), // Direct kg value for set 2
                    SetConfig(reps: 1, power: maxStrengthTarget.targetWeightKg.round()), // Direct kg value for set 3
                    SetConfig(reps: 1, power: maxStrengthTarget.targetWeightKg.round()), // Direct kg value for set 4
                    SetConfig(reps: 1, power: maxStrengthTarget.targetWeightKg.round()), // Direct kg value for set 5
                  ],
                );
              },
            );

            await powerEnduranceTargetResult.fold(
              (failure) async {
                // NO FALLBACK - throw error to force user to complete profile
                throw Exception('Cannot create power endurance profile: ${failure.message}');
              },
              (powerEnduranceTarget) async {
                if (powerEnduranceTarget == null) {
                  // User has no climbing metrics at all - force them to complete profile
                  throw Exception('Complete your climbing profile to use power endurance training');
                }
                
                // Use calculated target with manual mode - power values are direct kg amounts
                powerEnduranceProfile = EnduranceProfileEntity.powerEnduranceProfile.copyWith(
                  preferredDeviceId: defaultDevice?.id,
                  powerMode: PowerMode.manual,
                  setsConfig: [
                    SetConfig(reps: 6, power: powerEnduranceTarget.targetWeightKg.round()), // Direct kg value for set 1
                    SetConfig(reps: 6, power: powerEnduranceTarget.targetWeightKg.round()), // Direct kg value for set 2
                    SetConfig(reps: 6, power: powerEnduranceTarget.targetWeightKg.round()), // Direct kg value for set 3
                    SetConfig(reps: 6, power: powerEnduranceTarget.targetWeightKg.round()), // Direct kg value for set 4
                  ],
                );
              },
            );
          } catch (e) {
            // NO FALLBACK - propagate error to user
            state = state.copyWith(
              isLoading: false,
              error: e.toString().replaceAll('Exception: ', ''),
            );
            return;
          }
          
          allProfiles.add(defaultProfile);
          allProfiles.add(maxStrengthProfile);
          allProfiles.add(powerEnduranceProfile);
          
          // Add user-created profiles (filter out any that might have 'default' id to avoid duplicates)
          allProfiles.addAll(profiles.where((p) => p.id != 'default'));
          
          // Apply saved order if it exists
          const orderService = EnduranceProfileOrderService();
          final repository = ref.read(enduranceProfileRepositoryProvider);
          final orderResult = await repository.getProfileOrder(userId);
          
          List<EnduranceProfileEntity> orderedProfiles = allProfiles;
          orderResult.fold(
            (failure) {
              // If we can't get order, just use default order
            },
            (savedOrder) {
              if (savedOrder != null && savedOrder.isNotEmpty) {
                final validOrder = orderService.validateAndSanitizeOrder(savedOrder, allProfiles);
                orderedProfiles = orderService.applyOrderToProfiles(allProfiles, validOrder);
              }
            },
          );
          
          EnduranceProfileEntity? selected = state.selectedProfile;
          
          // If no profile is selected, prefer custom profile over default
          if (selected == null) {
            final customProfiles = profiles.where((p) => !p.isDefault);
            selected = customProfiles.isNotEmpty 
                ? customProfiles.first 
                : defaultProfile;
          }
          // If selected profile is not in the list anymore, select default
          else if (!orderedProfiles.any((p) => p.id == selected!.id)) {
            selected = defaultProfile;
          }
          
          state = state.copyWith(
            isLoading: false,
            profiles: orderedProfiles,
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
          
          // Get default device ID if available
          final deviceState = ref.read(trainingDeviceControllerProvider);
          final defaultDevice = deviceState.devices.where((d) => d.id == '00000000-0000-0000-0000-000000000001').firstOrNull;
          
          // Add default profile first, with default device if available
          final defaultProfile = defaultDevice != null 
              ? EnduranceProfileEntity.defaultProfile.copyWith(preferredDeviceId: defaultDevice.id)
              : EnduranceProfileEntity.defaultProfile;
          updatedProfiles.add(defaultProfile);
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

  Future<bool> copyProfile({
    required String profileId,
    required String newName,
    required String userId,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Create usecase directly until build_runner generates the provider
      final repository = ref.read(enduranceProfileRepositoryProvider);
      final usecase = CopyEnduranceProfileUsecase(repository);
      final result = await usecase(profileId, newName, userId);

      return result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
          );
          return false;
        },
        (copiedProfile) {
          // Add to current list and select it
          final updatedProfiles = List<EnduranceProfileEntity>.from(state.profiles);
          updatedProfiles.add(copiedProfile);

          state = state.copyWith(
            isLoading: false,
            profiles: updatedProfiles,
            selectedProfile: copiedProfile,
            error: null,
          );
          return true;
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to copy profile. Please try again.',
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

  /// Reorders endurance profiles after drag and drop
  Future<void> reorderProfiles(int oldIndex, int newIndex, String userId) async {
    if (state.profiles.isEmpty) return;

    try {
      // Use order service for reordering logic
      const orderService = EnduranceProfileOrderService();
      final reorderedProfiles = orderService.reorderProfiles(
        state.profiles,
        oldIndex,
        newIndex,
      );

      // Update state immediately for UI responsiveness
      state = state.copyWith(profiles: reorderedProfiles);
      
      // Save order to local persistence
      final orderedIds = orderService.profilesToOrderedIds(reorderedProfiles);
      final repository = ref.read(enduranceProfileRepositoryProvider);
      final saveResult = await repository.saveProfileOrder(userId, orderedIds);
      
      saveResult.fold(
        (failure) {
          // If persistence fails, show error but keep UI change
          state = state.copyWith(
            error: 'Profile order changed but could not be saved: ${failure.message}',
          );
        },
        (_) {
          // Success - order saved
        },
      );
      
    } catch (e) {
      // Revert on error by reloading profiles
      state = state.copyWith(
        error: 'Failed to reorder profiles: $e',
      );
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
            // Find the default profile in the updated list (it should be first)
            final defaultInList = updatedList.where((p) => p.id == 'default').firstOrNull;
            newSelected = updatedList.isNotEmpty 
                ? (defaultInList ?? updatedList.first)
                : null;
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