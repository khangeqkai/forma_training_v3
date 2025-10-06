import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/session_rating_chart_data_entity.dart';

part 'session_rating_chart_state.freezed.dart';

@freezed
class SessionRatingChartState with _$SessionRatingChartState {
  const factory SessionRatingChartState({
    @Default(false) bool isLoading,
    @Default(false) bool hasError,
    String? error,
    SessionRatingChartDataEntity? chartData,
    @Default(SessionRatingDateRange.thirtyDays) SessionRatingDateRange selectedDateRange,
  }) = _SessionRatingChartState;

  const SessionRatingChartState._();

  bool get hasData => chartData != null && chartData!.hasData;
}
