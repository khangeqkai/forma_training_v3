import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/enums/chart_time_interval.dart';

part 'chart_time_interval_controller.g.dart';

@riverpod
class ChartTimeIntervalController extends _$ChartTimeIntervalController {
  @override
  ChartTimeInterval build() => ChartTimeInterval.defaultInterval;

  /// Update the selected time interval
  void setTimeInterval(ChartTimeInterval interval) {
    state = interval;
  }
}