import 'package:flutter/foundation.dart';
import '../../core/ble_constants.dart';
import '../entities/training_session_entity.dart';
import 'training_data_processor.dart';

class TrainingDataHandler {
  final TrainingDataProcessor _dataProcessor = TrainingDataProcessor();
  final List<double> _dataBuffer = [];

  // Debug tracking
  int _processedDataCount = 0;
  DateTime? _lastSummaryLogTime;
  
  // Effort calculation tracking (0.1 seco  nd intervals)
  final List<double> _currentIntervalReadings = [];
  DateTime? _currentIntervalStart;
  double _leftEffortTotal = 0.0;
  double _rightEffortTotal = 0.0;
  
  // Summary tracking for 10-second intervals
  int _summaryDataCount = 0;
  int _summaryErrorCount = 0;
  int _summaryOutOfRangeCount = 0;
  int _summaryGestureCount = 0;
  double _summaryMinValue = double.infinity;
  double _summaryMaxValue = double.negativeInfinity;

  /// Process incoming training data and update session
  (TrainingSessionEntity?, int)? processTrainingData(
    List<int> data,
    TrainingSessionEntity? currentSession,
    bool isTrainingActive,
    int lastGestureState,
    HandSelection selectedHand,
  ) {

    _processedDataCount++;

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
      final hallSensorState = buttonState; // Use button state as hall sensor state
      
      // Extract new voltage data
      final leftVoltage = processedData['left_voltage'] as double;
      final rightVoltage = processedData['right_voltage'] as double;
      final hallTriggered = processedData['hall_triggered'] as bool;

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
        debugPrint('🎯 [DataHandler] Gesture edge detected! Current: $gestureState, Last: $lastGestureState');
      }

      // Add to buffer using data processor
      final updatedBuffer = _dataProcessor.updateDataBuffer(_dataBuffer, float,
          maxSize: BleConstants.maxTrainingDataPoints);
      _dataBuffer.clear();
      _dataBuffer.addAll(updatedBuffer);

      // Buffer changes tracked in summary

      // Update current session if active
      if (currentSession != null && isTrainingActive) {
        final updatedSession = _updateSession(
          currentSession, 
          float, 
          gestureState,
          gestureEdgeDetected, 
          hallSensorState, 
          selectedHand,
          leftVoltage,
          rightVoltage,
          hallTriggered,
        );
        return (updatedSession, hallSensorState);
      }

      return (null, hallSensorState);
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
    HandSelection selectedHand,
    double leftVoltage,
    double rightVoltage,
    bool hallTriggered,
  ) {
    final timestamp = DateTime.now();
    
    // Effort calculation logic - only count if selected hand is not none
    if (selectedHand != HandSelection.none) {
      _currentIntervalStart ??= timestamp;
      
      // Add current reading to the interval's accumulator
      _currentIntervalReadings.add(value);
      
      // Check if 0.1 second (100ms) has passed
      if (timestamp.difference(_currentIntervalStart!).inMilliseconds >= 100) {
        // Calculate average for this 0.1 second interval
        if (_currentIntervalReadings.isNotEmpty) {
          final intervalAverage = _currentIntervalReadings.reduce((a, b) => a + b) / _currentIntervalReadings.length;
          
          // Only add to effort if average > 5kg
          // Scale by 0.1 since we're measuring 0.1 second intervals instead of full seconds
          if (intervalAverage > 5.0) {
            final effortContribution = intervalAverage * 0.1; // 0.1 second worth of effort
            
            if (selectedHand == HandSelection.left) {
              _leftEffortTotal += effortContribution;
            } else if (selectedHand == HandSelection.right) {
              _rightEffortTotal += effortContribution;
            }
            
            debugPrint('🔥 [Effort] Added ${effortContribution.toStringAsFixed(2)}kg (${intervalAverage.toStringAsFixed(1)}kg*0.1s) to ${selectedHand.name} hand. Total: L=${_leftEffortTotal.toStringAsFixed(1)}, R=${_rightEffortTotal.toStringAsFixed(1)}');
          }
        }
        
        // Reset for next 0.1 second interval
        _currentIntervalReadings.clear();
        _currentIntervalStart = timestamp;
      }
    }
    
    final dataPoint = TrainingDataPointEntity(
      value: value,
      timestamp: timestamp,
      sequenceNumber: session.totalSamples + 1,
      gestureState: gestureState,
      leftVoltage: leftVoltage,
      rightVoltage: rightVoltage,
      hallTriggered: hallTriggered,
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
      leftEffortTotal: _leftEffortTotal,
      rightEffortTotal: _rightEffortTotal,
      currentLeftVoltage: leftVoltage,
      currentRightVoltage: rightVoltage,
      hallTriggered: hallTriggered,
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
        '🔧 [DataHandler] Clearing data buffer - Had ${_dataBuffer.length} points, Processed: $_processedDataCount total, Effort L=${_leftEffortTotal.toStringAsFixed(1)}, R=${_rightEffortTotal.toStringAsFixed(1)}');
    _dataBuffer.clear();
    _processedDataCount = 0;
    _lastSummaryLogTime = null;
    _summaryDataCount = 0;
    _summaryErrorCount = 0;
    _summaryOutOfRangeCount = 0;
    _summaryGestureCount = 0;
    _summaryMinValue = double.infinity;
    _summaryMaxValue = double.negativeInfinity;
    
    // Reset effort tracking
    _currentIntervalReadings.clear();
    _currentIntervalStart = null;
    _leftEffortTotal = 0.0;
    _rightEffortTotal = 0.0;
  }
}
