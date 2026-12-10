import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/domain/usecases/get_max_pull_sessions_usecase.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import 'session_filter_controller.dart';
import '../../../../core/providers/first_sync_provider.dart';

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
    reloadAfterFirstSync(ref, () {
      if (_loaded) loadInitialSessions();
    });
    return const PaginatedSessionsState();
  }

  bool _loaded = false;

  /// Bumped by every initial load, so a page read for an older filter is
  /// dropped instead of landing in the new list.
  int _generation = 0;

  Future<void> loadInitialSessions() async {
    _loaded = true;
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final generation = ++_generation;
    state = state.copyWith(isLoading: true, isLoadingMore: false, error: null);
    
    try {
      final useCase = ref.read(getMaxPullSessionsUsecaseProvider);
      final filter = ref.read(sessionFilterControllerProvider);
      
      final result = await useCase.call(
        filter.hasActiveFilters
            ? GetMaxPullSessionsParams.filtered(
                user.id,
                limit: state.pageSize,
                offset: 0,
                startDate: filter.rangeStart,
                endDate: filter.rangeEndExclusive,
                sessionRating: filter.sessionRating,
                deviceId: filter.deviceId,
              )
            : GetMaxPullSessionsParams.paginated(
                user.id,
                limit: state.pageSize,
                offset: 0,
              ),
      );
      
      if (generation != _generation) return;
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
      if (generation != _generation) return;
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred',
      );
    }
  }

  Future<void> loadMoreSessions() async {
    final user = ref.read(currentUserProvider);
    if (user == null || state.isLoadingMore || !state.hasMoreData) return;

    final generation = _generation;
    state = state.copyWith(isLoadingMore: true);
    
    try {
      final nextPage = state.currentPage + 1;
      // Rows already shown, not page × size: a deleted session would
      // otherwise shift the next page past one that was never shown.
      final offset = state.sessions.length;
      
      final useCase = ref.read(getMaxPullSessionsUsecaseProvider);
      final filter = ref.read(sessionFilterControllerProvider);
      
      final result = await useCase.call(
        filter.hasActiveFilters
            ? GetMaxPullSessionsParams.filtered(
                user.id,
                limit: state.pageSize,
                offset: offset,
                startDate: filter.rangeStart,
                endDate: filter.rangeEndExclusive,
                sessionRating: filter.sessionRating,
                deviceId: filter.deviceId,
              )
            : GetMaxPullSessionsParams.paginated(
                user.id,
                limit: state.pageSize,
                offset: offset,
              ),
      );
      
      // A reload (filters) replaced the list meanwhile
      if (generation != _generation) return;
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
      if (generation != _generation) return;
      state = state.copyWith(
        isLoadingMore: false,
        error: 'Failed to load more sessions',
      );
    }
  }


  /// Puts an edited session (e.g. new notes) into the list in place.
  void updateSession(MaxPullSessionEntity updated) {
    state = state.copyWith(
      sessions: [
        for (final session in state.sessions)
          session.id == updated.id ? updated : session,
      ],
    );
  }

  void removeSession(String sessionId) {
    final updatedSessions = state.sessions.where((session) => session.id != sessionId).toList();
    state = state.copyWith(sessions: updatedSessions);
  }
}