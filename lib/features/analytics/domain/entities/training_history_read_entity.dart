import 'training_breakdown_analytics_entity.dart';
import 'training_session_analytics_entity.dart';

/// Sessions read from history. A row that can't be read is counted, so
/// views can say so, instead of failing every other session with it.
class SessionsRead {
  const SessionsRead({required this.sessions, required this.unreadableCount});

  /// Readable sessions, newest first.
  final List<TrainingSessionAnalyticsEntity> sessions;
  final int unreadableCount;
}

/// Recorded reps read from history. Sessions with a rep that can't be read
/// are named in [unreadableSessionIds]; their other reps are left out.
class BreakdownsRead {
  const BreakdownsRead({
    required this.reps,
    required this.unreadableSessionIds,
  });

  final List<TrainingBreakdownAnalyticsEntity> reps;
  final Set<String> unreadableSessionIds;
}
