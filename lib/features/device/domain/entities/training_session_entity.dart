import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:math' as math;
import '../../core/ble_constants.dart';

part 'training_session_entity.freezed.dart';

@freezed
class TrainingSessionEntity with _$TrainingSessionEntity {
  const factory TrainingSessionEntity({
    required String sessionId,
    required String deviceId,
    required DateTime startTime,
    DateTime? endTime,
    @Default(TrainingSessionStatus.idle) TrainingSessionStatus status,
    @Default([]) List<TrainingDataPointEntity> dataPoints,
    @Default(0) double currentValue,
    @Default(0) double minValue,
    @Default(0) double maxValue,
    @Default(0) double averageValue,
    @Default(0) int totalSamples,
    String? errorMessage,
  }) = _TrainingSessionEntity;
}

@freezed
class TrainingDataPointEntity with _$TrainingDataPointEntity {
  const factory TrainingDataPointEntity({
    required double value,
    required DateTime timestamp,
    required int sequenceNumber,
  }) = _TrainingDataPointEntity;
}

@freezed
class TrainingModeState with _$TrainingModeState {
  const factory TrainingModeState({
    @Default(false) bool isTrainingActive,
    @Default(false) bool isConnected,
    @Default(false) bool isStarting,
    @Default(false) bool isStopping,
    @Default(false) bool hasCharacteristics,
    TrainingSessionEntity? currentSession,
    @Default([]) List<double> recentDataBuffer,
    String? errorMessage,
    DateTime? lastDataReceived,
  }) = _TrainingModeState;
}

enum TrainingSessionStatus {
  idle,
  starting,
  active,
  stopping,
  completed,
  error,
}

/// Extension methods for TrainingSessionEntity business logic
extension TrainingSessionEntityX on TrainingSessionEntity {
  /// Calculate session duration
  Duration get duration {
    final endTime = this.endTime ?? DateTime.now();
    return endTime.difference(startTime);
  }

  /// Check if session is currently active
  bool get isActive {
    return status == TrainingSessionStatus.active;
  }

  /// Calculate data rate (samples per second)
  double get dataRate {
    if (totalSamples == 0 || duration.inSeconds == 0) return 0.0;
    return totalSamples / duration.inSeconds;
  }

  /// Check if session has valid data
  bool get hasData {
    return dataPoints.isNotEmpty;
  }

  /// Get the last data point
  TrainingDataPointEntity? get lastDataPoint {
    return dataPoints.isNotEmpty ? dataPoints.last : null;
  }

  /// Calculate session statistics
  TrainingSessionStats get statistics {
    if (dataPoints.isEmpty) {
      return const TrainingSessionStats(
        min: 0.0,
        max: 0.0,
        average: 0.0,
        standardDeviation: 0.0,
        sampleCount: 0,
        dataRate: 0.0,
      );
    }

    final values = dataPoints.map((point) => point.value).toList();
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
    final sum = values.reduce((a, b) => a + b);
    final average = sum / values.length;

    // Calculate standard deviation
    final variance = values
        .map((value) => (value - average) * (value - average))
        .reduce((a, b) => a + b) / values.length;
    final standardDeviation = math.sqrt(variance);

    return TrainingSessionStats(
      min: min,
      max: max,
      average: average,
      standardDeviation: standardDeviation,
      sampleCount: values.length,
      dataRate: dataRate,
    );
  }

  /// Validate if data point is within expected range
  bool isValidDataPoint(double value) {
    return value >= BleConstants.trainingDataMinValue &&
           value <= BleConstants.trainingDataMaxValue;
  }
}

@freezed
class TrainingSessionStats with _$TrainingSessionStats {
  const factory TrainingSessionStats({
    required double min,
    required double max,
    required double average,
    required double standardDeviation,
    required int sampleCount,
    required double dataRate,
  }) = _TrainingSessionStats;
}