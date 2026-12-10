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

/// One page of the session list: [sessions] newest first, filtered.
class SessionsPage {
  const SessionsPage({
    required this.sessions,
    required this.unreadableCount,
    required this.rowCount,
  });

  final List<TrainingSessionAnalyticsEntity> sessions;
  final int unreadableCount;

  /// Rows the page read, readable or not: the offset of the next page.
  final int rowCount;
}

/// Which page of the session list to read. Dates are local wall-clock
/// times, like the stored completion times.
class SessionsPageQuery {
  const SessionsPageQuery({
    required this.limit,
    required this.offset,
    this.sessionRating,
    this.deviceId,
    this.start,
    this.endExclusive,
  });

  final int limit;
  final int offset;
  final String? sessionRating;
  final String? deviceId;
  final DateTime? start;
  final DateTime? endExclusive;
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
