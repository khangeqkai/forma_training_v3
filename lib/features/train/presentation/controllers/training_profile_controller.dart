import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/repositories/training_profile_repository.dart';
import '../../domain/services/training_profile_order_service.dart';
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

  final _orderService = TrainingProfileOrderService();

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
      (profiles) async {
        // Set profiles first (unsorted)
        state = state.copyWith(
          profiles: profiles,
          isLoading: false,
          errorMessage: null,
        );

        // Then apply sorting based on saved order
        final sortedProfiles = await getSortedProfiles(userId);
        state = state.copyWith(profiles: sortedProfiles);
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

  /// Reorder profiles and save the new order locally
  /// This is a local UI preference and NOT synced to the database
  Future<bool> reorderProfiles(List<TrainingProfileEntity> profiles, int oldIndex, int newIndex, String userId) async {
    try {
      // Create a copy of the profiles list
      final reorderedProfiles = List<TrainingProfileEntity>.from(profiles);

      // Adjust newIndex if necessary (when moving down, the index changes)
      final adjustedNewIndex = newIndex > oldIndex ? newIndex - 1 : newIndex;

      // Remove the item from oldIndex and insert at newIndex
      final item = reorderedProfiles.removeAt(oldIndex);
      reorderedProfiles.insert(adjustedNewIndex, item);

      // Extract the new order as a list of IDs
      final newOrder = reorderedProfiles.map((p) => p.id).toList();

      // Save the new order to local storage
      final success = await _orderService.saveProfileOrder(userId, newOrder);

      if (success) {
        // Update state with reordered profiles
        state = state.copyWith(profiles: reorderedProfiles);
      }

      return success;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to save profile order');
      return false;
    }
  }

  /// Get profiles sorted by the user's custom order (if set)
  /// Falls back to created_at sorting if no custom order exists
  Future<List<TrainingProfileEntity>> getSortedProfiles(String userId) async {
    final savedOrder = await _orderService.getProfileOrder(userId);

    if (savedOrder == null || savedOrder.isEmpty) {
      // No custom order - return profiles sorted by created date (newest first)
      final sorted = List<TrainingProfileEntity>.from(state.profiles)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return sorted;
    }

    // Sort profiles according to saved order
    final sorted = List<TrainingProfileEntity>.from(state.profiles);
    sorted.sort((a, b) {
      final aIndex = savedOrder.indexOf(a.id);
      final bIndex = savedOrder.indexOf(b.id);

      // If profile not in saved order, put it at the end
      if (aIndex == -1 && bIndex == -1) return 0;
      if (aIndex == -1) return 1;
      if (bIndex == -1) return -1;

      return aIndex.compareTo(bIndex);
    });

    return sorted;
  }
}
