import '../../../analytics/domain/entities/session_performance_entity.dart';

enum EffortSignalKind {
  /// Rated easy every time and on target: the load could go up.
  readyForMore,

  /// Rated hard every time and falling short: the load could come down.
  backOff,
}

/// A run of sessions on one workout where how it felt and how it went point
/// the same way.
class EffortSignalEntity {
  const EffortSignalEntity({
    required this.kind,
    required this.profileId,
    required this.profileName,
    required this.runs,
  });

  final EffortSignalKind kind;
  final String profileId;
  final String profileName;

  /// The runs behind the signal, newest first.
  final List<SessionPerformanceEntity> runs;
}
