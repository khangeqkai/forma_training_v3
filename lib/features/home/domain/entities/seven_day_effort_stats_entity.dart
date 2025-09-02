import 'package:freezed_annotation/freezed_annotation.dart';

part 'seven_day_effort_stats_entity.freezed.dart';

@freezed
class SevenDayEffortStatsEntity with _$SevenDayEffortStatsEntity {
  const factory SevenDayEffortStatsEntity({
    required List<DailyEffortDataPoint> dailyEfforts,
    required DateTime startDate,
    required DateTime endDate,
    required DateTime lastUpdated,
  }) = _SevenDayEffortStatsEntity;

  const SevenDayEffortStatsEntity._();

  /// Get the maximum effort value across all days
  double get maxEffort {
    if (dailyEfforts.isEmpty) return 0.0;
    return dailyEfforts.map((d) => d.totalEffort).reduce((a, b) => a > b ? a : b);
  }

  /// Get the minimum effort value across all days (excluding zero values)
  double get minEffort {
    final nonZeroEfforts = dailyEfforts.where((d) => d.totalEffort > 0).toList();
    if (nonZeroEfforts.isEmpty) return 0.0;
    return nonZeroEfforts.map((d) => d.totalEffort).reduce((a, b) => a < b ? a : b);
  }

  /// Get the average daily effort (excluding days with no sessions)
  double get averageEffort {
    final nonZeroEfforts = dailyEfforts.where((d) => d.totalEffort > 0).toList();
    if (nonZeroEfforts.isEmpty) return 0.0;
    final sum = nonZeroEfforts.fold(0.0, (sum, d) => sum + d.totalEffort);
    return sum / nonZeroEfforts.length;
  }

  /// Check if any data exists across the 7 days
  bool get hasAnyData {
    return dailyEfforts.any((d) => d.totalEffort > 0);
  }

  /// Get the number of active training days
  int get activeDaysCount {
    return dailyEfforts.where((d) => d.totalEffort > 0).length;
  }

  /// Get the total effort across all 7 days
  double get totalWeekEffort {
    return dailyEfforts.fold(0.0, (sum, d) => sum + d.totalEffort);
  }
}

@freezed
class DailyEffortDataPoint with _$DailyEffortDataPoint {
  const factory DailyEffortDataPoint({
    required DateTime date,
    required double totalEffort, // Combined left + right workload in kg
    required int sessionCount,   // Number of training sessions on this day
    double? leftEffort,          // Optional left-hand effort breakdown
    double? rightEffort,         // Optional right-hand effort breakdown
  }) = _DailyEffortDataPoint;

  const DailyEffortDataPoint._();

  /// Check if this day had any training activity
  bool get hasActivity {
    return totalEffort > 0 && sessionCount > 0;
  }

  /// Get the date formatted as a day abbreviation (Mon, Tue, etc.)
  String get dayAbbreviation {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return dayNames[date.weekday - 1];
  }

  /// Get the date formatted as day number (1, 2, etc.)
  String get dayNumber {
    return date.day.toString();
  }
}