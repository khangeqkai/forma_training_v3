import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../entities/training_session_analytics_entity.dart';

/// One row of the combined session list.
sealed class SessionListEntry {
  const SessionListEntry();
  DateTime get time;
}

class MaxPullEntry extends SessionListEntry {
  const MaxPullEntry(this.session);
  final MaxPullSessionEntity session;
  @override
  DateTime get time => session.createdAt;
}

class TrainingEntry extends SessionListEntry {
  const TrainingEntry(this.session);
  final TrainingSessionAnalyticsEntity session;
  @override
  DateTime get time => session.completedAt;
}

/// Both paged lists merged newest first, up to the point where both are
/// complete: below the last loaded row of a list that has more pages, a
/// row of that list not loaded yet could belong, so nothing older is shown
/// until it is loaded.
class MergedSessionList {
  const MergedSessionList({
    required this.entries,
    required this.loadMoreMaxPulls,
    required this.loadMoreTrainings,
  });

  final List<SessionListEntry> entries;

  /// The lists whose next page is needed to show more.
  final bool loadMoreMaxPulls;
  final bool loadMoreTrainings;

  bool get hasMore => loadMoreMaxPulls || loadMoreTrainings;

  factory MergedSessionList.of({
    required List<MaxPullSessionEntity> maxPulls,
    required bool moreMaxPulls,
    required List<TrainingSessionAnalyticsEntity> trainings,
    required bool moreTrainings,
  }) {
    final maxPullEnd =
        moreMaxPulls && maxPulls.isNotEmpty ? maxPulls.last.createdAt : null;
    final trainingEnd = moreTrainings && trainings.isNotEmpty
        ? trainings.last.completedAt
        : null;
    // The later of the two ends: rows older than it may still be missing
    final DateTime? cutoff = switch ((maxPullEnd, trainingEnd)) {
      (null, null) => null,
      (final a?, null) => a,
      (null, final b?) => b,
      (final a?, final b?) => a.isAfter(b) ? a : b,
    };
    final all = <SessionListEntry>[
      for (final s in maxPulls) MaxPullEntry(s),
      for (final s in trainings) TrainingEntry(s),
    ]..sort((a, b) => b.time.compareTo(a.time));
    return MergedSessionList(
      entries: cutoff == null
          ? all
          : [for (final e in all) if (!e.time.isBefore(cutoff)) e],
      loadMoreMaxPulls: maxPullEnd != null && !maxPullEnd.isBefore(cutoff!),
      loadMoreTrainings:
          trainingEnd != null && !trainingEnd.isBefore(cutoff!),
    );
  }
}
