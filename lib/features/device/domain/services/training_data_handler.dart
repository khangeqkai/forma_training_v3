import 'package:flutter/foundation.dart';
import '../../core/ble_constants.dart';
import '../entities/training_session_entity.dart';
import 'training_data_processor.dart';

class TrainingDataHandler {
  final TrainingDataProcessor _dataProcessor = TrainingDataProcessor();
  final List<double> _dataBuffer = [];

  // Debug tracking
  int _processedDataCount = 0;
  DateTime? _lastDataTime;
  DateTime? _lastSummaryLogTime;
  
  // Summary tracking for 10-second intervals
  int _summaryDataCount = 0;
  int _summaryErrorCount = 0;
  int _summaryOutOfRangeCount = 0;
  int _summaryGestureCount = 0;
  double _summaryMinValue = double.infinity;
  double _summaryMaxValue = double.negativeInfinity;

  /// Process incoming training data and update session
  TrainingSessionEntity? processTrainingData(
    List<int> data,
    TrainingSessionEntity? currentSession,
    bool isTrainingActive,
    int lastGestureState,
  ) {
    final now = DateTime.now();
    final timeSinceLastData = _lastDataTime != null
        ? now.difference(_lastDataTime!).inMilliseconds
        : 0;

    _processedDataCount++;
    _lastDataTime = now;

    final processedData =
        _dataProcessor.processTrainingData(Uint8List.fromList(data));

    if (processedData.containsKey('error')) {
      _summaryErrorCount++;
      return null;
    }

    try {
      final float = processedData['hall_sensor'] as double;
      final gestureState = processedData['gesture_state'] as int;
      final buttonState = processedData['button_state'] as int;
      final hallSensorState =
          buttonState; // Use button state as hall sensor state

      // Track summary data
      _summaryDataCount++;
      _summaryMinValue = float < _summaryMinValue ? float : _summaryMinValue;
      _summaryMaxValue = float > _summaryMaxValue ? float : _summaryMaxValue;
      
      // Log summary every 10 seconds
      final now = DateTime.now();
      _lastSummaryLogTime ??= now;
      
      if (now.difference(_lastSummaryLogTime!).inSeconds >= 10) {
        final avgInterval = _summaryDataCount > 0 ? 10000 / _summaryDataCount : 0.0;
        debugPrint(
            '🔧 [DataHandler] 10s Summary - '
            'Processed: $_summaryDataCount, '
            'Errors: $_summaryErrorCount, '
            'Out of range: $_summaryOutOfRangeCount, '
            'Gestures: $_summaryGestureCount, '
            'Value range: ${_summaryMinValue.toStringAsFixed(2)}-${_summaryMaxValue.toStringAsFixed(2)}kg, '
            'Avg interval: ${avgInterval.toStringAsFixed(1)}ms, '
            'Buffer: ${_dataBuffer.length}, '
            'Active: $isTrainingActive');
        
        // Reset summary counters
        _summaryDataCount = 0;
        _summaryErrorCount = 0;
        _summaryOutOfRangeCount = 0;
        _summaryGestureCount = 0;
        _summaryMinValue = double.infinity;
        _summaryMaxValue = double.negativeInfinity;
        _lastSummaryLogTime = now;
      }

      // Validate data range
      if (float < BleConstants.trainingDataMinValue ||
          float > BleConstants.trainingDataMaxValue) {
        _summaryOutOfRangeCount++;
        return null;
      }

      // Detect gesture edge (0→1 transition)
      final gestureEdgeDetected =
          _dataProcessor.isGestureChanged(gestureState, lastGestureState) &&
              gestureState == BleConstants.gestureFlipDetected;

      if (gestureEdgeDetected) {
        _summaryGestureCount++;
      }

      // Add to buffer using data processor
      final prevBufferSize = _dataBuffer.length;
      final updatedBuffer = _dataProcessor.updateDataBuffer(_dataBuffer, float,
          maxSize: BleConstants.maxTrainingDataPoints);
      _dataBuffer.clear();
      _dataBuffer.addAll(updatedBuffer);

      // Buffer changes tracked in summary

      // Update current session if active
      if (currentSession != null && isTrainingActive) {
        return _updateSession(currentSession, float, gestureState,
            gestureEdgeDetected, hallSensorState);
      }

      return null;
    } catch (e) {
      debugPrint('🔧 [DataHandler] Exception processing data: $e');
      return null;
    }
  }

  /// Update training session with new data point
  TrainingSessionEntity _updateSession(
    TrainingSessionEntity session,
    double value,
    int gestureState,
    bool gestureEdgeDetected,
    int hallSensorState,
  ) {
    final timestamp = DateTime.now();
    final dataPoint = TrainingDataPointEntity(
      value: value,
      timestamp: timestamp,
      sequenceNumber: session.totalSamples + 1,
      gestureState: gestureState,
    );

    final updatedDataPoints =
        List<TrainingDataPointEntity>.from(session.dataPoints)..add(dataPoint);

    // Limit session data points to prevent memory issues
    if (updatedDataPoints.length > BleConstants.maxTrainingDataPoints) {
      updatedDataPoints.removeAt(0);
    }

    // Handle gesture event detection
    List<DateTime> updatedGestureEventTimes =
        List.from(session.gestureEventTimes);
    int totalGestureEvents = session.totalGestureEvents;
    DateTime? lastGestureTime = session.lastGestureTime;

    if (gestureEdgeDetected) {
      // New gesture detected
      updatedGestureEventTimes.add(timestamp);
      totalGestureEvents++;
      lastGestureTime = timestamp;

      // Keep only recent events (last 10 minutes)
      final cutoff = timestamp.subtract(const Duration(minutes: 10));
      updatedGestureEventTimes = updatedGestureEventTimes
          .where((time) => time.isAfter(cutoff))
          .toList();
    }

    return session.copyWith(
      dataPoints: updatedDataPoints,
      currentValue: value,
      currentGestureState: gestureState,
      totalGestureEvents: totalGestureEvents,
      gestureEventTimes: updatedGestureEventTimes,
      lastGestureTime: lastGestureTime,
      totalSamples: session.totalSamples + 1,
      status: TrainingSessionStatus.active,
    );
  }

  /// Get recent data buffer for UI display
  List<double> getRecentDataBuffer() {
    if (_dataBuffer.isEmpty) return [];

    // Take last 10 seconds of data for UI display
    const uiBufferSize =
        BleConstants.trainingDataFrequency * 10; // 10 seconds at 67Hz
    final result = _dataBuffer.length > uiBufferSize
        ? _dataBuffer.sublist(_dataBuffer.length - uiBufferSize)
        : List<double>.from(_dataBuffer);

    // Buffer requests tracked in summary

    return result;
  }

  /// Clear data buffer
  void clearDataBuffer() {
    debugPrint(
        '🔧 [DataHandler] Clearing data buffer - Had ${_dataBuffer.length} points, Processed: $_processedDataCount total');
    _dataBuffer.clear();
    _processedDataCount = 0;
    _lastDataTime = null;
    _lastSummaryLogTime = null;
    _summaryDataCount = 0;
    _summaryErrorCount = 0;
    _summaryOutOfRangeCount = 0;
    _summaryGestureCount = 0;
    _summaryMinValue = double.infinity;
    _summaryMaxValue = double.negativeInfinity;
  }
}
