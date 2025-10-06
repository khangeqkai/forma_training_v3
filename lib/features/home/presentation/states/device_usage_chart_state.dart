import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/device_usage_chart_data_entity.dart';

part 'device_usage_chart_state.freezed.dart';

@freezed
class DeviceUsageChartState with _$DeviceUsageChartState {
  const factory DeviceUsageChartState({
    @Default(false) bool isLoading,
    @Default(false) bool hasError,
    String? error,
    DeviceUsageChartDataEntity? chartData,
    @Default(DeviceUsageDateRange.thirtyDays) DeviceUsageDateRange selectedDateRange,
  }) = _DeviceUsageChartState;

  const DeviceUsageChartState._();
}
