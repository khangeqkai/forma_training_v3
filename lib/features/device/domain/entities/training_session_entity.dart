import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:math' as math;
import 'dart:typed_data';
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
    @Default(0) double leftMaxValue,
    @Default(0) double rightMaxValue,
    @Default(0) double leftEffortTotal,
    @Default(0) double rightEffortTotal,
    @Default(0) double averageValue,
    @Default(0) int totalSamples,
    @Default(0) int currentGestureState,
    @Default(0) int totalGestureEvents,
    @Default([]) List<DateTime> gestureEventTimes,
    DateTime? lastGestureTime,
    @Default(1.5) double currentLeftVoltage,
    @Default(1.5) double currentRightVoltage,
    @Default(false) bool hallTriggered,
    String? errorMessage,
    // Tare functionality tracking
    @Default(false) bool isTareInProgress,
    @Default(0.0) double tareOffset,
    // Endurance session progress tracking - separate for each hand
    @Default(1) int leftCurrentSet,
    @Default(1) int leftCurrentRep,
    @Default(0) int leftTotalSets,
    @Default(0) int leftTotalRepsInCurrentSet,
    @Default(1) int rightCurrentSet,
    @Default(1) int rightCurrentRep,
    @Default(0) int rightTotalSets,
    @Default(0) int rightTotalRepsInCurrentSet,
    // Failed rep tracking
    @Default(0) int leftFailedReps,
    @Default(0) int rightFailedReps,
    @Default(false) bool isCurrentRepFailed,
    // Timing tracking for current rep
    DateTime? currentRepStartTime,
    @Default(0) int totalWorkTimeSeconds,
    // Per-rep data collection
    @Default({}) Map<String, dynamic> perRepData,
    // Temporal data blob for high-frequency data
    Uint8List? temporalDataBlob,
  }) = _TrainingSessionEntity;
}

@freezed
class TrainingDataPointEntity with _$TrainingDataPointEntity {
  const factory TrainingDataPointEntity({
    required double value,
    required DateTime timestamp,
    required int sequenceNumber,
    @Default(0) int gestureState,
    @Default(1.5) double leftVoltage,
    @Default(1.5) double rightVoltage,
    @Default(false) bool hallTriggered,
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
    TrainingSessionEntity? unsavedSession, // Completed session awaiting save/discard decision
    @Default([]) List<double> recentDataBuffer,
    @Default(0) int lastGestureState,
    @Default(0) int currentGestureState,
    @Default([]) List<DateTime> recentGestureEvents,
    @Default(0x00) int currentHallSensorState,
    @Default(HandSelection.none) HandSelection selectedHand,
    @Default('') String trainingType,
    @Default(false) bool isAutoSwitchingEnabled,
    @Default(1.5) double currentLeftVoltage,
    @Default(1.5) double currentRightVoltage,
    @Default(false) bool hallTriggered,
    @Default(false) bool enduranceTrainingCompleted,
    @Default(false) bool isSkipInProgress,
    @Default(false) bool skipRepTriggered,
    String? errorMessage,
    DateTime? lastDataReceived,
    // Background pause/resume state for max pull training
    @Default(false) bool isBackgroundPaused,
    int? pausedDataIndex,
    DateTime? backgroundTime,
    // Enhanced endurance pause state fields
    String? pausedEndurancePhase,           // 'pull', 'down', 'rest'
    int? pausedRemainingHoldTime,           // Hold timer remaining seconds
    int? pausedRemainingRestTime,           // Rest timer remaining seconds
    @Default(false) bool? pausedIsInHoldPhase,              // Hold phase active flag
    @Default(false) bool? pausedIsInRestPhase,              // Rest phase active flag
    String? pausedRestType,                 // 'betweenReps', 'betweenSets', 'none'
    @Default(false) bool? pausedIsShowingDown,              // DOWN state flag
    @Default(false) bool? pausedIsPostRestDown,             // Post-rest DOWN flag
    @Default(false) bool? pausedIsFailedDown,               // Failed DOWN flag
    @Default(false) bool? pausedShouldShowInitialPull,      // Initial PULL flag
    @Default(false) bool? pausedRepStartTriggered,          // Rep start trigger flag
    Map<String, dynamic>? pausedAnimationState,            // Animation service state
    // Lazy session creation fields (for max_pull and playground)
    String? lazySessionDeviceId,                           // Device ID for lazy session creation
    String? lazySessionCorrelationId,                      // Correlation ID for lazy session creation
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

enum HandSelection {
  none,
  left,
  right,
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
        gestureEventCount: 0,
        gestureRate: 0.0,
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
            .reduce((a, b) => a + b) /
        values.length;
    final standardDeviation = math.sqrt(variance);

    // Calculate gesture statistics
    final gestureRate = totalGestureEvents > 0 && duration.inSeconds > 0
        ? totalGestureEvents / duration.inSeconds * 60 // gestures per minute
        : 0.0;

    return TrainingSessionStats(
      min: min,
      max: max,
      average: average,
      standardDeviation: standardDeviation,
      sampleCount: values.length,
      dataRate: dataRate,
      gestureEventCount: totalGestureEvents,
      gestureRate: gestureRate,
      lastGestureTime: lastGestureTime,
    );
  }

  /// Validate if data point is within expected range
  bool isValidDataPoint(double value) {
    return value >= BleConstants.trainingDataMinValue &&
        value <= BleConstants.trainingDataMaxValue;
  }

  /// Check if gesture is currently active
  bool get isGestureActive {
    return currentGestureState == BleConstants.gestureFlipDetected;
  }

  /// Get gesture events from the last N seconds
  List<DateTime> getRecentGestureEvents(int seconds) {
    final cutoff = DateTime.now().subtract(Duration(seconds: seconds));
    return gestureEventTimes.where((time) => time.isAfter(cutoff)).toList();
  }

  /// Calculate current gesture rate (gestures per minute)
  double get currentGestureRate {
    final recentEvents = getRecentGestureEvents(60); // Last minute
    return recentEvents.length.toDouble();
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
    @Default(0) int gestureEventCount,
    @Default(0.0) double gestureRate,
    DateTime? lastGestureTime,
  }) = _TrainingSessionStats;
}
