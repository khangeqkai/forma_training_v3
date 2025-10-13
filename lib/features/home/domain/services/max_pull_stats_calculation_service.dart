import '../entities/best_max_pull_stats_entity.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';

/// Service for calculating best max pull statistics from session data
class MaxPullStatsCalculationService {
  /// Calculate best max pull stats from a list of sessions
  /// Note: Sessions should already be filtered by the repository/use case layer
  BestMaxPullStatsEntity calculateBestStats(
    List<MaxPullSessionEntity> sessions, {
    DateTime? upToDate,
    String? deviceId,
    String? deviceName,
  }) {
    // Filter sessions by device if specified
    final filteredSessions = deviceId != null
        ? sessions.where((session) => session.deviceId == deviceId).toList()
        : sessions;

    if (filteredSessions.isEmpty) {
      return BestMaxPullStatsEntity(
        bestLeftHand: 0.0,
        bestRightHand: 0.0,
        lastUpdated: DateTime.now(),
        dateFilter: upToDate,
        bestLeftHandDate: null,
        bestRightHandDate: null,
        bestLeftHandDeviceName: null,
        bestRightHandDeviceName: null,
        selectedDeviceId: deviceId,
        selectedDeviceName: deviceName,
      );
    }

    // Find best left and right hand values from the provided sessions
    // The sessions should already be filtered by date at the repository level
    double bestLeft = 0.0;
    double bestRight = 0.0;
    DateTime? bestLeftDate;
    DateTime? bestRightDate;
    String? bestLeftDeviceName;
    String? bestRightDeviceName;

    for (final session in filteredSessions) {
      if (session.maxPullLeft > bestLeft) {
        bestLeft = session.maxPullLeft;
        bestLeftDate = session.createdAt;
        bestLeftDeviceName = session.deviceName;
      }
      if (session.maxPullRight > bestRight) {
        bestRight = session.maxPullRight;
        bestRightDate = session.createdAt;
        bestRightDeviceName = session.deviceName;
      }
    }

    return BestMaxPullStatsEntity(
      bestLeftHand: bestLeft,
      bestRightHand: bestRight,
      lastUpdated: DateTime.now(),
      dateFilter: upToDate,
      bestLeftHandDate: bestLeftDate,
      bestRightHandDate: bestRightDate,
      bestLeftHandDeviceName: bestLeftDeviceName,
      bestRightHandDeviceName: bestRightDeviceName,
      selectedDeviceId: deviceId,
      selectedDeviceName: deviceName,
    );
  }

  /// Calculate best stats for a specific date range
  BestMaxPullStatsEntity calculateBestStatsInRange(
    List<MaxPullSessionEntity> sessions,
    DateTime startDate,
    DateTime endDate,
  ) {
    final filteredSessions = sessions.where((session) =>
        session.createdAt.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
        session.createdAt.isBefore(endDate.add(const Duration(days: 1)))).toList();

    return calculateBestStats(filteredSessions, upToDate: endDate);
  }
}