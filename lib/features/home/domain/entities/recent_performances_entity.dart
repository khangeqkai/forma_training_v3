import '../../../analytics/domain/entities/session_performance_entity.dart';

/// What recent sessions achieved, for the Home training cards. Sessions
/// whose data can't be read are counted so the cards can say so.
class RecentPerformancesEntity {
  const RecentPerformancesEntity({
    required this.performances,
    required this.unreadableCount,
  });

  final List<SessionPerformanceEntity> performances;
  final int unreadableCount;
}
