import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/seven_day_effort_stats_entity.dart';
import '../../domain/usecases/get_seven_day_effort_data_usecase.dart';
import '../providers/seven_day_effort_providers.dart';

part 'seven_day_effort_controller.freezed.dart';
part 'seven_day_effort_controller.g.dart';

@freezed
class SevenDayEffortState with _$SevenDayEffortState {
  const factory SevenDayEffortState({
    SevenDayEffortStatsEntity? stats,
    DateTime? selectedDate,
    @Default(false) bool isLoading,
    String? errorMessage,
  }) = _SevenDayEffortState;

  const SevenDayEffortState._();

  bool get hasData => stats != null && stats!.hasAnyData;
  bool get hasError => errorMessage != null;
}

@riverpod
class SevenDayEffortController extends _$SevenDayEffortController {
  GetSevenDayEffortDataUseCase? _getSevenDayEffortDataUseCase;

  GetSevenDayEffortDataUseCase get _useCase {
    _getSevenDayEffortDataUseCase ??= ref.read(getSevenDayEffortDataUseCaseProvider);
    return _getSevenDayEffortDataUseCase!;
  }

  @override
  SevenDayEffortState build() {
    return const SevenDayEffortState();
  }

  /// Load 7-day effort data ending on a specific date
  Future<void> loadSevenDayEffort({DateTime? endDate}) async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser?.id == null) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'User not authenticated',
      );
      return;
    }

    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      selectedDate: endDate,
    );

    final result = await _useCase.call(
      userId: currentUser!.id!,
      endDate: endDate,
    );

    result.fold(
      (failure) {
        if (mounted) {
          state = state.copyWith(
            isLoading: false,
            errorMessage: failure.message,
          );
        }
      },
      (stats) {
        if (mounted) {
          state = state.copyWith(
            isLoading: false,
            stats: stats,
            errorMessage: null,
          );
        }
      },
    );
  }

  /// Load current 7-day effort data (ending today)
  Future<void> loadCurrentSevenDayEffort() async {
    return loadSevenDayEffort(endDate: DateTime.now());
  }

  /// Clear any error state
  void clearError() {
    if (state.hasError) {
      state = state.copyWith(errorMessage: null);
    }
  }

  /// Refresh the current data
  Future<void> refresh() async {
    return loadSevenDayEffort(endDate: state.selectedDate);
  }

  /// Check if the controller is properly mounted
  bool get mounted {
    try {
      // This will throw if the controller has been disposed
      state;
      return true;
    } catch (e) {
      return false;
    }
  }
}