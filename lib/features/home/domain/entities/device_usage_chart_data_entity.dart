import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';

part 'device_usage_chart_data_entity.freezed.dart';

enum DeviceUsageDateRange {
  sevenDays,
  thirtyDays,
  ninetyDays;

  String get label {
    switch (this) {
      case DeviceUsageDateRange.sevenDays:
        return 'Last 7 days';
      case DeviceUsageDateRange.thirtyDays:
        return 'Last 30 days';
      case DeviceUsageDateRange.ninetyDays:
        return 'Last 3 months';
    }
  }

  int get days {
    switch (this) {
      case DeviceUsageDateRange.sevenDays:
        return 7;
      case DeviceUsageDateRange.thirtyDays:
        return 30;
      case DeviceUsageDateRange.ninetyDays:
        return 90;
    }
  }
}

@freezed
class DeviceUsageDistribution with _$DeviceUsageDistribution {
  const factory DeviceUsageDistribution({
    required String deviceId,
    required String deviceName,
    required Color deviceColor,
    required int sessionCount,
  }) = _DeviceUsageDistribution;

  const DeviceUsageDistribution._();
}

@freezed
class DeviceUsageChartDataEntity with _$DeviceUsageChartDataEntity {
  const factory DeviceUsageChartDataEntity({
    required List<DeviceUsageDistribution> distribution,
    required int totalSessions,
    required DateTime startDate,
    required DateTime endDate,
    required DeviceUsageDateRange dateRange,
  }) = _DeviceUsageChartDataEntity;

  const DeviceUsageChartDataEntity._();

  int getCountForDevice(String deviceId) {
    final device = distribution.firstWhere(
      (d) => d.deviceId == deviceId,
      orElse: () => const DeviceUsageDistribution(
        deviceId: '',
        deviceName: '',
        deviceColor: Colors.transparent,
        sessionCount: 0,
      ),
    );
    return device.sessionCount;
  }

  int get maxCount {
    if (distribution.isEmpty) return 0;
    return distribution
        .map((d) => d.sessionCount)
        .reduce((a, b) => a > b ? a : b);
  }
}
