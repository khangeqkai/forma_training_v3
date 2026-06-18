import 'package:freezed_annotation/freezed_annotation.dart';
import 'pull_entity.dart';

part 'session_overview_entity.freezed.dart';

/// Best metric achieved with reference to which pull achieved it
@freezed
class BestMetric with _$BestMetric {
  const factory BestMetric({
    required double value,
    required int pullIndex,
    required PullEntity pull,
  }) = _BestMetric;
}

/// Aggregated metrics for one hand
@freezed
class HandMetrics with _$HandMetrics {
  const factory HandMetrics({
    required int totalPulls,
    required BestMetric? peakForce,
    required BestMetric? rfd,
    required BestMetric? sustainableForce,
    required BestMetric? contactStrength100ms,
    required BestMetric? contactStrength200ms,
    required double averageForce,
    required double averageDuration,
  }) = _HandMetrics;
}

/// Session overview comparing left and right hands
@freezed
class SessionOverviewEntity with _$SessionOverviewEntity {
  const factory SessionOverviewEntity({
    required HandMetrics leftHand,
    required HandMetrics rightHand,
    required int totalPulls,
  }) = _SessionOverviewEntity;
}
