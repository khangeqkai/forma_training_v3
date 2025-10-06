import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/home_widget_entity.dart';
import '../../domain/repositories/home_widget_repository.dart';
import '../../domain/services/home_widget_order_service.dart';
import '../providers/home_widget_providers.dart';

part 'home_widget_controller.freezed.dart';
part 'home_widget_controller.g.dart';

@freezed
class HomeWidgetState with _$HomeWidgetState {
  const factory HomeWidgetState({
    @Default([]) List<HomeWidgetEntity> widgets,
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    String? error,
  }) = _HomeWidgetState;
}

@riverpod
class HomeWidgetController extends _$HomeWidgetController {
  HomeWidgetRepository get _repository => ref.read(homeWidgetRepositoryProvider);
  HomeWidgetOrderService get _orderService => ref.read(homeWidgetOrderServiceProvider);

  @override
  HomeWidgetState build() {
    return const HomeWidgetState(isLoading: false);
  }

  /// Loads home widgets from repository
  Future<void> loadWidgets() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final widgets = await _repository.getHomeWidgets();
      state = state.copyWith(
        widgets: widgets,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        widgets: HomeWidgetEntity.defaultWidgets,
        isLoading: false,
        error: 'Failed to load home widgets: $e',
      );
    }
  }

  /// Reorders home widgets after drag and drop
  Future<bool> reorderWidgets(List<HomeWidgetEntity> widgets, int oldIndex, int newIndex) async {
    // Prevent reordering while already saving
    if (state.isSaving) {
      return false;
    }

    try {
      state = state.copyWith(isSaving: true, error: null);

      // Calculate new index for ReorderableList convention
      final adjustedNewIndex = newIndex > oldIndex ? newIndex - 1 : newIndex;

      // Reorder the widgets
      final reorderedWidgets = _orderService.reorderWidgets(
        widgets,
        oldIndex,
        adjustedNewIndex,
      );

      // Save to repository
      final success = await _repository.saveHomeWidgetOrder(reorderedWidgets);

      state = state.copyWith(isSaving: false);
      return success;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Error reordering home widgets: $e',
      );
      return false;
    }
  }

  /// Resets home widgets to default order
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
        error: 'Error resetting home widgets: $e',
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
