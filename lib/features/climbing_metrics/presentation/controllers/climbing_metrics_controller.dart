import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../domain/entities/climbing_metrics_entity.dart';
import '../../../profile/domain/entities/user_profile_entity.dart';
import '../providers/climbing_metrics_providers.dart';

part 'climbing_metrics_controller.g.dart';
part 'climbing_metrics_controller.freezed.dart';

@freezed
class ClimbingMetricsState with _$ClimbingMetricsState {
  const factory ClimbingMetricsState({
    @Default(false) bool isLoading,
    ClimbingMetricsEntity? metrics,
    String? error,
  }) = _ClimbingMetricsState;
}

@Riverpod(keepAlive: true)
class ClimbingMetricsController extends _$ClimbingMetricsController {
  @override
  ClimbingMetricsState build() {
    return const ClimbingMetricsState();
  }

  Future<void> getClimbingMetrics(String userId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(getClimbingMetricsUsecaseProvider);
      final result = await usecase(userId);

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
          );
        },
        (metrics) {
          state = state.copyWith(
            isLoading: false,
            metrics: metrics,
            error: null,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to get climbing metrics. Please try again.',
      );
    }
  }

  Future<void> updateClimbingMetrics({
    required ClimbingMetricsEntity currentMetrics,
    Gender? gender,
    double? weight,
    double? height,
    bool? isWeightMetric,
    bool? isHeightMetric,
    String? boulderingScale,
    String? boulderingGrade,
    String? sportClimbingScale,
    String? sportClimbingGrade,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Convert to metric if needed
      double finalWeight = currentMetrics.weightKg;
      double finalHeight = currentMetrics.heightCm;

      if (weight != null) {
        finalWeight = (isWeightMetric ?? true)
            ? weight
            : UnitConversionService.lbsToKg(weight);
      }

      if (height != null) {
        finalHeight = (isHeightMetric ?? true)
            ? height
            : UnitConversionService.inchesToCm(height);
      }

      final updatedMetrics = currentMetrics.copyWith(
        gender: gender ?? currentMetrics.gender,
        weightKg: finalWeight,
        heightCm: finalHeight,
        boulderingScale: boulderingScale ?? currentMetrics.boulderingScale,
        boulderingGrade: boulderingGrade ?? currentMetrics.boulderingGrade,
        sportClimbingScale:
            sportClimbingScale ?? currentMetrics.sportClimbingScale,
        sportClimbingGrade:
            sportClimbingGrade ?? currentMetrics.sportClimbingGrade,
        updatedAt: DateTime.now(),
      );

      final repository = ref.read(climbingMetricsRepositoryProvider);
      final result = await repository.updateClimbingMetrics(updatedMetrics);

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
          );
        },
        (updated) {
          state = state.copyWith(
            isLoading: false,
            metrics: updated,
            error: null,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update climbing metrics. Please try again.',
      );
    }
  }

  void clearError() {
    if (state.error != null) {
      state = state.copyWith(error: null);
    }
  }

  void reset() {
    state = const ClimbingMetricsState();
  }
}
