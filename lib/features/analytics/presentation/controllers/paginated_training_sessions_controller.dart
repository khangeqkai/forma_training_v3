import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/providers/first_sync_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/training_history_read_entity.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../providers/training_history_providers.dart';
import 'session_filter_controller.dart';

part 'paginated_training_sessions_controller.g.dart';

/// The structured training sessions loaded so far, newest first.
class TrainingSessionsListState {
  const TrainingSessionsListState({
    required this.sessions,
    required this.unreadableCount,
    required this.rowsRead,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<TrainingSessionAnalyticsEntity> sessions;

  /// Rows that could not be read; the list says how many.
  final int unreadableCount;

  /// Rows read so far, readable or not: where the next page starts.
  final int rowsRead;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;

  TrainingSessionsListState addPage(SessionsPage page, int pageSize) =>
      TrainingSessionsListState(
        sessions: [...sessions, ...page.sessions],
        unreadableCount: unreadableCount + page.unreadableCount,
        rowsRead: rowsRead + page.rowCount,
        hasMore: page.rowCount == pageSize,
      );

  TrainingSessionsListState copyWith({
    List<TrainingSessionAnalyticsEntity>? sessions,
    int? rowsRead,
    bool? isLoadingMore,
    String? loadMoreError,
  }) =>
      TrainingSessionsListState(
        sessions: sessions ?? this.sessions,
        unreadableCount: unreadableCount,
        rowsRead: rowsRead ?? this.rowsRead,
        hasMore: hasMore,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreError: loadMoreError,
      );
}

/// Pages through the user's training sessions with the active filters
/// applied in the query. Reloads when the user, the filters or the first
/// sync change.
@riverpod
class PaginatedTrainingSessionsController
    extends _$PaginatedTrainingSessionsController {
  static const pageSize = 20;

  /// Bumped by every rebuild, so a page read for an older list is dropped.
  int _generation = 0;

  @override
  Future<TrainingSessionsListState> build() async {
    _generation++;
    ref.watch(firstSyncProvider);
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) {
      throw StateError('Sign in to see your training sessions.');
    }
    ref.watch(sessionFilterControllerProvider.select((f) => (
          f.sessionRating,
          f.deviceId,
          f.rangeStart,
          f.rangeEndExclusive,
        )));
    const empty = TrainingSessionsListState(
      sessions: [],
      unreadableCount: 0,
      rowsRead: 0,
      hasMore: true,
    );
    return empty.addPage(await _readPage(userId, 0), pageSize);
  }

  Future<SessionsPage> _readPage(String userId, int offset) {
    final filter = ref.read(sessionFilterControllerProvider);
    return ref.read(trainingHistoryRepositoryProvider).getSessionsPage(
          userId,
          SessionsPageQuery(
            limit: pageSize,
            offset: offset,
            sessionRating: filter.sessionRating,
            deviceId: filter.deviceId,
            start: filter.rangeStart,
            endExclusive: filter.rangeEndExclusive,
          ),
        );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    final userId = ref.read(currentUserIdProvider);
    if (current == null ||
        userId == null ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }
    final generation = _generation;
    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final page = await _readPage(userId, current.rowsRead);
      // A reload (filters, user) replaced the list meanwhile
      final latest = state.valueOrNull;
      if (generation != _generation || latest == null) return;
      state = AsyncData(latest.addPage(page, pageSize));
    } catch (error) {
      final latest = state.valueOrNull;
      if (generation != _generation || latest == null) return;
      state = AsyncData(
          latest.copyWith(isLoadingMore: false, loadMoreError: '$error'));
    }
  }

}
