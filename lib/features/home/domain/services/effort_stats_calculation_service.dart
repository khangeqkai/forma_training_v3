import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/domain/entities/endurance_session_entity.dart';
import '../entities/seven_day_effort_stats_entity.dart';

class EffortStatsCalculationService {
  /// Calculate 7-day effort statistics from max pull and endurance sessions
  SevenDayEffortStatsEntity calculateSevenDayEffort(
    List<MaxPullSessionEntity> maxPullSessions,
    List<EnduranceSessionEntity> enduranceSessions,
    DateTime endDate,
  ) {
    // Calculate the 7-day window (ending on endDate)
    final startDate = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
    ).subtract(const Duration(days: 6)); // 7 days total including endDate

    // Create daily effort data points for each day in the 7-day window
    final dailyEfforts = <DailyEffortDataPoint>[];
    
    for (int i = 0; i < 7; i++) {
      final currentDay = startDate.add(Duration(days: i));
      final dayStart = DateTime(currentDay.year, currentDay.month, currentDay.day);
      final dayEnd = DateTime(currentDay.year, currentDay.month, currentDay.day, 23, 59, 59, 999);
      
      // Filter max pull sessions for this specific day
      final dailyMaxPullSessions = maxPullSessions.where((session) {
        return session.createdAt.isAfter(dayStart.subtract(const Duration(milliseconds: 1))) &&
               session.createdAt.isBefore(dayEnd.add(const Duration(milliseconds: 1)));
      }).toList();
      
      // Filter endurance sessions for this specific day
      final dailyEnduranceSessions = enduranceSessions.where((session) {
        return session.createdAt.isAfter(dayStart.subtract(const Duration(milliseconds: 1))) &&
               session.createdAt.isBefore(dayEnd.add(const Duration(milliseconds: 1)));
      }).toList();
      
      // Calculate total effort for this day from both session types
      final maxPullLeftEffort = dailyMaxPullSessions.fold(0.0, (sum, session) => sum + session.workloadLeft);
      final maxPullRightEffort = dailyMaxPullSessions.fold(0.0, (sum, session) => sum + session.workloadRight);
      final enduranceLeftEffort = dailyEnduranceSessions.fold(0.0, (sum, session) => sum + session.leftEffortTotal);
      final enduranceRightEffort = dailyEnduranceSessions.fold(0.0, (sum, session) => sum + session.rightEffortTotal);
      
      final totalLeftEffort = maxPullLeftEffort + enduranceLeftEffort;
      final totalRightEffort = maxPullRightEffort + enduranceRightEffort;
      final totalEffort = totalLeftEffort + totalRightEffort;
      
      dailyEfforts.add(DailyEffortDataPoint(
        date: currentDay,
        totalEffort: totalEffort,
        sessionCount: dailyMaxPullSessions.length + dailyEnduranceSessions.length,
        leftEffort: totalLeftEffort,
        rightEffort: totalRightEffort,
      ));
    }

    return SevenDayEffortStatsEntity(
      dailyEfforts: dailyEfforts,
      startDate: startDate,
      endDate: endDate,
      lastUpdated: DateTime.now(),
    );
  }

  /// Calculate 7-day effort statistics ending today
  SevenDayEffortStatsEntity calculateCurrentSevenDayEffort(
    List<MaxPullSessionEntity> maxPullSessions,
    List<EnduranceSessionEntity> enduranceSessions,
  ) {
    return calculateSevenDayEffort(maxPullSessions, enduranceSessions, DateTime.now());
  }


  /// Calculate effort statistics for a specific day
  DailyEffortDataPoint calculateDayEffort(
    List<MaxPullSessionEntity> maxPullSessions,
    List<EnduranceSessionEntity> enduranceSessions,
    DateTime date,
  ) {
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
    
    // Filter max pull sessions for this specific day
    final dailyMaxPullSessions = maxPullSessions.where((session) {
      return session.createdAt.isAfter(dayStart.subtract(const Duration(milliseconds: 1))) &&
             session.createdAt.isBefore(dayEnd.add(const Duration(milliseconds: 1)));
    }).toList();
    
    // Filter endurance sessions for this specific day
    final dailyEnduranceSessions = enduranceSessions.where((session) {
      return session.createdAt.isAfter(dayStart.subtract(const Duration(milliseconds: 1))) &&
             session.createdAt.isBefore(dayEnd.add(const Duration(milliseconds: 1)));
    }).toList();
    
    // Calculate total effort for this day from both session types
    final maxPullLeftEffort = dailyMaxPullSessions.fold(0.0, (sum, session) => sum + session.workloadLeft);
    final maxPullRightEffort = dailyMaxPullSessions.fold(0.0, (sum, session) => sum + session.workloadRight);
    final enduranceLeftEffort = dailyEnduranceSessions.fold(0.0, (sum, session) => sum + session.leftEffortTotal);
    final enduranceRightEffort = dailyEnduranceSessions.fold(0.0, (sum, session) => sum + session.rightEffortTotal);
    
    final totalLeftEffort = maxPullLeftEffort + enduranceLeftEffort;
    final totalRightEffort = maxPullRightEffort + enduranceRightEffort;
    final totalEffort = totalLeftEffort + totalRightEffort;
    
    return DailyEffortDataPoint(
      date: date,
      totalEffort: totalEffort,
      sessionCount: dailyMaxPullSessions.length + dailyEnduranceSessions.length,
      leftEffort: totalLeftEffort,
      rightEffort: totalRightEffort,
    );
  }
}