import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/training_profile_entity.dart';
import '../../domain/repositories/training_profile_repository.dart';
import '../../domain/services/training_profile_order_service.dart';
import '../providers/training_profile_providers.dart';
import '../../../../core/providers/first_sync_provider.dart';

part 'training_profile_controller.freezed.dart';
part 'training_profile_controller.g.dart';

@freezed
class TrainingProfileState with _$TrainingProfileState {
  const factory TrainingProfileState({
    @Default([]) List<TrainingProfileEntity> profiles,
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    String? error,
  }) = _TrainingProfileState;
}

@riverpod
class TrainingProfileController extends _$TrainingProfileController {
  TrainingProfileRepository get _repository => ref.read(trainingProfileRepositoryProvider);
  TrainingProfileOrderService get _orderService => ref.read(trainingProfileOrderServiceProvider);

  @override
  TrainingProfileState build() {
    reloadAfterFirstSync(ref, () {
      if (_loaded) loadProfiles();
    });
    return const TrainingProfileState(isLoading: false);
  }

  bool _loaded = false;

  /// Loads training profiles from repository
  Future<void> loadProfiles() async {
    _loaded = true;
    state = state.copyWith(isLoading: true, error: null);

    try {
      final profiles = await _repository.getTrainingProfiles();
      state = state.copyWith(
        profiles: profiles,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        profiles: TrainingProfileEntity.defaultProfiles,
        isLoading: false,
        error: 'Failed to load training profiles: $e',
      );
    }
  }

  /// Reorders training profiles after drag and drop
  Future<bool> reorderProfiles(List<TrainingProfileEntity> profiles, int oldIndex, int newIndex) async {
    // Prevent reordering while already saving
    if (state.isSaving) {
      return false;
    }

    try {
      state = state.copyWith(isSaving: true, error: null);

      // Calculate new index for ReorderableList convention
      final adjustedNewIndex = newIndex > oldIndex ? newIndex - 1 : newIndex;

      // Reorder the profiles
      final reorderedProfiles = _orderService.reorderProfiles(
        profiles,
        oldIndex,
        adjustedNewIndex,
      );

      // Save to repository
      final success = await _repository.saveTrainingProfileOrder(reorderedProfiles);

      state = state.copyWith(isSaving: false);
      return success;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Error reordering training profiles: $e',
      );
      return false;
    }
  }

  /// Resets training profiles to default order
  Future<bool> resetToDefaultOrder() async {
    if (state.isSaving) {
      return false;
    }

    try {
      state = state.copyWith(isSaving: true, error: null);

      final success = await _repository.resetToDefaultOrder();

      state = state.copyWith(isSaving: false);
      return success;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Error resetting training profiles: $e',
      );
      return false;
    }
  }

  /// Checks if user has customized the order
  Future<bool> hasCustomOrder() async {
    try {
      return await _repository.hasCustomOrder();
    } catch (e) {
      return false;
    }
  }

  /// Clears any error state
  void clearError() {
    state = state.copyWith(error: null);
  }
}