import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';

part 'max_pull_chart_data_entity.freezed.dart';

@freezed
class MaxPullChartDataEntity with _$MaxPullChartDataEntity {
  const factory MaxPullChartDataEntity({
    required List<MaxPullChartPointEntity> dataPoints,
    required List<MaxPullDeviceGroupEntity> deviceGroups,
    required DateTime startDate,
    required DateTime endDate,
  }) = _MaxPullChartDataEntity;

  const MaxPullChartDataEntity._();
}

@freezed
class MaxPullChartPointEntity with _$MaxPullChartPointEntity {
  const factory MaxPullChartPointEntity({
    required DateTime date,
    required String deviceId,
    required String deviceName,
    required double maxPullLeft,
    required double maxPullRight,
    required Color deviceColor,

    /// Body weight saved with the day's strongest test (the test with the
    /// highest best-hand max); null when that test has none.
    double? bodyWeightKg,

    /// Notes written on the day's tests, oldest first.
    @Default([]) List<MaxPullNoteEntity> notes,
  }) = _MaxPullChartPointEntity;

  const MaxPullChartPointEntity._();

  /// Returns the higher value between left and right hands
  double get maxValue =>
      maxPullLeft > maxPullRight ? maxPullLeft : maxPullRight;
}

@freezed
class MaxPullDeviceGroupEntity with _$MaxPullDeviceGroupEntity {
  const factory MaxPullDeviceGroupEntity({
    required String deviceId,
    required String deviceName,
    required Color deviceColor,
    required List<MaxPullChartPointEntity> points,
  }) = _MaxPullDeviceGroupEntity;

  const MaxPullDeviceGroupEntity._();
}

/// A note written on a max pull test.
@freezed
class MaxPullNoteEntity with _$MaxPullNoteEntity {
  const factory MaxPullNoteEntity({
    required String sessionId,
    required DateTime takenAt,
    required String text,
  }) = _MaxPullNoteEntity;
}

/// How the Max Pull chart shows values.
enum MaxPullChartValueMode {
  /// kg or lbs, by the user's unit setting.
  weight,

  /// Share of the body weight saved with the test.
  percentBodyWeight,
}

enum MaxPullDateRange {
  last7Days('Last 7 days'),
  last30Days('Last 30 days'),
  last3Months('Last 3 months');

  final String label;
  const MaxPullDateRange(this.label);

  int get days {
    switch (this) {
      case MaxPullDateRange.last7Days:
        return 7;
      case MaxPullDateRange.last30Days:
        return 30;
      case MaxPullDateRange.last3Months:
        return 90;
    }
  }

  DateTime get startDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: days - 1));
  }

  DateTime get endDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59, 59);
  }
}
