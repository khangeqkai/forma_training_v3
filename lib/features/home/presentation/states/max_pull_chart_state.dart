import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';

part 'max_pull_chart_state.freezed.dart';

@freezed
class MaxPullChartState with _$MaxPullChartState {
  const factory MaxPullChartState({
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingDevices,
    MaxPullChartDataEntity? chartData,
    @Default([]) List<TrainingDeviceEntity> availableDevices,
    String? selectedDeviceId, // Single device selection
    @Default(MaxPullDateRange.last7Days) MaxPullDateRange selectedDateRange,
    @Default(MaxPullChartValueMode.weight) MaxPullChartValueMode valueMode,
    String? error,
  }) = _MaxPullChartState;

  const MaxPullChartState._();

  bool get hasData => chartData != null && chartData!.dataPoints.isNotEmpty;
  bool get hasError => error != null;
  bool get hasDeviceSelected => selectedDeviceId != null;
}
