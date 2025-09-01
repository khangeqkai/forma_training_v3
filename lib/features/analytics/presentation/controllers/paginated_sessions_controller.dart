import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/domain/usecases/get_max_pull_sessions_usecase.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import 'session_filter_controller.dart';

part 'paginated_sessions_controller.freezed.dart';
part 'paginated_sessions_controller.g.dart';

@freezed
class PaginatedSessionsState with _$PaginatedSessionsState {
  const factory PaginatedSessionsState({
    @Default([]) List<MaxPullSessionEntity> sessions,
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingMore,
    @Default(false) bool hasMoreData,
    @Default(0) int currentPage,
    @Default(20) int pageSize,
    String? error,
  }) = _PaginatedSessionsState;
}

@riverpod
class PaginatedSessionsController extends _$PaginatedSessionsController {
  @override
  PaginatedSessionsState build() {
    return const PaginatedSessionsState();
  }

  Future<void> loadInitialSessions() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final useCase = ref.read(getMaxPullSessionsUsecaseProvider);
      final filter = ref.read(sessionFilterControllerProvider);
      
      final result = await useCase.call(
        filter.hasActiveFilters
            ? GetMaxPullSessionsParams.filtered(
                user.id,
                limit: state.pageSize,
                offset: 0,
                startDate: filter.startDate,
                endDate: filter.endDate,
                sessionRating: filter.sessionRating,
                deviceId: filter.deviceId,
              )
            : GetMaxPullSessionsParams.paginated(
                user.id,
                limit: state.pageSize,
                offset: 0,
              ),
      );
      
      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
          );
        },
        (sessions) {
          state = state.copyWith(
            sessions: sessions,
            isLoading: false,
            hasMoreData: sessions.length == state.pageSize,
            currentPage: 0,
            error: null,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred',
      );
    }
  }

  Future<void> loadMoreSessions() async {
    final user = ref.read(currentUserProvider);
    if (user == null || state.isLoadingMore || !state.hasMoreData) return;

    state = state.copyWith(isLoadingMore: true);
    
    try {
      final nextPage = state.currentPage + 1;
      final offset = nextPage * state.pageSize;
      
      final useCase = ref.read(getMaxPullSessionsUsecaseProvider);
      final filter = ref.read(sessionFilterControllerProvider);
      
      final result = await useCase.call(
        filter.hasActiveFilters
            ? GetMaxPullSessionsParams.filtered(
                user.id,
                limit: state.pageSize,
                offset: offset,
                startDate: filter.startDate,
                endDate: filter.endDate,
                sessionRating: filter.sessionRating,
                deviceId: filter.deviceId,
              )
            : GetMaxPullSessionsParams.paginated(
                user.id,
                limit: state.pageSize,
                offset: offset,
              ),
      );
      
      result.fold(
        (failure) {
          state = state.copyWith(
            isLoadingMore: false,
            error: failure.message,
          );
        },
        (newSessions) {
          final allSessions = [...state.sessions, ...newSessions];
          state = state.copyWith(
            sessions: allSessions,
            isLoadingMore: false,
            hasMoreData: newSessions.length == state.pageSize,
            currentPage: nextPage,
            error: null,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
        error: 'Failed to load more sessions',
      );
    }
  }


  void removeSession(String sessionId) {
    final updatedSessions = state.sessions.where((session) => session.id != sessionId).toList();
    state = state.copyWith(sessions: updatedSessions);
  }
}