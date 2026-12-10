import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/session_filter_entity.dart';
import '../../domain/services/session_list_merge.dart';
import 'paginated_sessions_controller.dart';
import 'paginated_training_sessions_controller.dart';
import 'session_filter_controller.dart';

/// Loads the next page of whichever list the session list is short of:
/// max pulls, training sessions, or (for all sessions) the one whose
/// missing rows hold the combined list back ([MergedSessionList]).
void loadMoreSessions(WidgetRef ref) {
  final type = ref.read(sessionFilterControllerProvider).sessionType;
  final maxPulls = ref.read(paginatedSessionsControllerProvider.notifier);
  final training =
      ref.read(paginatedTrainingSessionsControllerProvider.notifier);
  switch (type) {
    case SessionType.maxPull:
      maxPulls.loadMoreSessions();
    case SessionType.training:
      training.loadMore();
    case SessionType.all:
      final trainingState =
          ref.read(paginatedTrainingSessionsControllerProvider).valueOrNull;
      if (trainingState == null) return;
      final maxPullState = ref.read(paginatedSessionsControllerProvider);
      final merged = MergedSessionList.of(
        maxPulls: maxPullState.sessions,
        moreMaxPulls: maxPullState.hasMoreData,
        trainings: trainingState.sessions,
        moreTrainings: trainingState.hasMore,
      );
      if (merged.loadMoreMaxPulls) maxPulls.loadMoreSessions();
      if (merged.loadMoreTrainings) training.loadMore();
  }
}
