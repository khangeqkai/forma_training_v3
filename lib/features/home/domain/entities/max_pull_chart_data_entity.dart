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
  }) = _MaxPullChartPointEntity;

  const MaxPullChartPointEntity._();

  /// Returns the higher value between left and right hands
  double get maxValue => maxPullLeft > maxPullRight ? maxPullLeft : maxPullRight;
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
    return DateTime(now.year, now.month, now.day).subtract(Duration(days: days - 1));
  }

  DateTime get endDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59, 59);
  }
}