import 'package:flutter/foundation.dart';
import '../../core/ble_constants.dart';
import '../entities/training_session_entity.dart';
import 'training_data_processor.dart';
import 'rolling_average_service.dart';

class TrainingDataHandler {
  final TrainingDataProcessor _dataProcessor = TrainingDataProcessor();
  final RollingAverageService _rollingAverageService = RollingAverageService();
  final List<double> _dataBuffer = [];

  // Debug tracking
  DateTime? _lastSummaryLogTime;
  
  // Effort calculation tracking (0.1 seco  nd intervals)
  final List<double> _currentIntervalReadings = [];
  DateTime? _currentIntervalStart;
  double _leftEffortTotal = 0.0;
  double _rightEffortTotal = 0.0;
  
  // Summary tracking for 10-second intervals
  double _summaryMinValue = double.infinity;
  double _summaryMaxValue = double.negativeInfinity;

  /// Extract force value from raw BLE data for threshold checks
  double? extractForceValue(List<int> data) {
    try {
      final processedData = _dataProcessor.processTrainingData(Uint8List.fromList(data));
      if (processedData.containsKey('error')) {
        return null;
      }
      return processedData['hall_sensor'] as double;
    } catch (e) {
      return null;
    }
  }

  /// Process incoming training data and update session
  (TrainingSessionEntity?, int)? processTrainingData(
    List<int> data,
    TrainingSessionEntity? currentSession,
    bool isTrainingActive,
    int lastGestureState,
    HandSelection selectedHand, {
    bool ignoreForceData = false,
    String trainingType = '',
  }) {


    final processedData =
        _dataProcessor.processTrainingData(Uint8List.fromList(data));

    if (processedData.containsKey('error')) {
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
      _summaryMinValue = float < _summaryMinValue ? float : _summaryMinValue;
      _summaryMaxValue = float > _summaryMaxValue ? float : _summaryMaxValue;
      
      // Log summary every 10 seconds
      final now = DateTime.now();
      _lastSummaryLogTime ??= now;
      
      if (now.difference(_lastSummaryLogTime!).inSeconds >= 10) {
        
        // Reset summary counters
        _summaryMinValue = double.infinity;
        _summaryMaxValue = double.negativeInfinity;
        _lastSummaryLogTime = now;
      }

      // Validate data range (before tare adjustment to avoid rejecting valid raw data)
      if (float < BleConstants.trainingDataMinValue ||
          float > BleConstants.trainingDataMaxValue) {
        return null;
      }

      // Detect gesture edge (0→1 transition)
      final gestureEdgeDetected =
          _dataProcessor.isGestureChanged(gestureState, lastGestureState) &&
              gestureState == BleConstants.gestureFlipDetected;

      if (gestureEdgeDetected) {
        debugPrint('🎯 [DataHandler] Gesture edge detected! Current: $gestureState, Last: $lastGestureState');
      }

      // Apply tare offset before adding to buffer and processing
      final tareOffset = currentSession?.tareOffset ?? 0.0;
      final tareAdjustedFloat = float - tareOffset;
      
      // Apply rolling average for max_pull training (112ms window)
      final averagedValue = _rollingAverageService.addDataPoint(
        tareAdjustedFloat, 
        trainingType: trainingType,
      );
      
      // Use averaged value for max_pull, raw value for others
      final valueToUse = trainingType == 'max_pull' ? averagedValue : tareAdjustedFloat;
      
      // Add to buffer using data processor (use averaged value for display)
      final updatedBuffer = _dataProcessor.updateDataBuffer(_dataBuffer, valueToUse,
          maxSize: BleConstants.maxTrainingDataPoints);
      _dataBuffer.clear();
      _dataBuffer.addAll(updatedBuffer);

      // Buffer changes tracked in summary

      // Update current session if active
      if (currentSession != null && isTrainingActive) {
        final updatedSession = _updateSession(
          currentSession, 
          valueToUse,  // Use averaged value for max_pull, raw for others
          gestureState,
          gestureEdgeDetected, 
          hallSensorState, 
          selectedHand,
          leftVoltage,
          rightVoltage,
          hallTriggered,
          trainingType: trainingType,
          ignoreForceData: ignoreForceData,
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
    bool hallTriggered, {
    String trainingType = '',
    bool ignoreForceData = false,
  }) {
    final timestamp = DateTime.now();
    
    // Value is already tare-adjusted and averaged (for max_pull) when passed from processTrainingData
    final processedValue = value;
    
    // Effort calculation logic - only count if selected hand is not none AND not ignoring force data
    if (selectedHand != HandSelection.none && !ignoreForceData) {
      _currentIntervalStart ??= timestamp;
      
      // Add current reading to the interval's accumulator (use processed value which is already averaged for max_pull)
      _currentIntervalReadings.add(processedValue);
      
      // Check if 0.05 second (50ms) has passed
      if (timestamp.difference(_currentIntervalStart!).inMilliseconds >= 50) {
        // Calculate average for this 0.05 second interval
        if (_currentIntervalReadings.isNotEmpty) {
          final intervalAverage = _currentIntervalReadings.reduce((a, b) => a + b) / _currentIntervalReadings.length;
          
          // Only add to effort if average > 5kg (and positive after tare adjustment)
          // Scale by 0.05 since we're measuring 0.05 second intervals instead of full seconds
          if (intervalAverage > 5.0) {
            final effortContribution = intervalAverage * 0.05; // 0.05 second worth of effort
            
            if (selectedHand == HandSelection.left) {
              _leftEffortTotal += effortContribution;
            } else if (selectedHand == HandSelection.right) {
              _rightEffortTotal += effortContribution;
            }
          }
        }
        
        // Reset for next 0.05 second interval
        _currentIntervalReadings.clear();
        _currentIntervalStart = timestamp;
      }
    }
    
    final dataPoint = TrainingDataPointEntity(
      value: processedValue,  // Use processed value (averaged for max_pull)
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
      currentValue: processedValue,  // Use processed value (averaged for max_pull)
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
    _dataBuffer.clear();
    _lastSummaryLogTime = null;
    _summaryMinValue = double.infinity;
    _summaryMaxValue = double.negativeInfinity;
    
    // Reset effort tracking
    _currentIntervalReadings.clear();
    _currentIntervalStart = null;
    _leftEffortTotal = 0.0;
    _rightEffortTotal = 0.0;
    
    // Reset rolling average service
    _rollingAverageService.clear();
  }
}
