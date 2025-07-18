import 'dart:typed_data';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';
import '../entities/training_session_entity.dart';
import 'training_data_processor.dart';

class TrainingDataHandler {
  final TrainingDataProcessor _dataProcessor = TrainingDataProcessor();
  final List<double> _dataBuffer = [];

  /// Process incoming training data and update session
  TrainingSessionEntity? processTrainingData(
    List<int> data,
    TrainingSessionEntity? currentSession,
    bool isTrainingActive,
    int lastGestureState,
  ) {
    final processedData = _dataProcessor.processTrainingData(Uint8List.fromList(data));
    
    if (processedData.containsKey('error')) {
      LoggerService.logError(
        action: 'training_data_processing',
        feature: 'training',
        errorMessage: processedData['error'],
        context: {'data_length': data.length},
      );
      return null;
    }

    try {
      final float = processedData['hall_sensor'] as double;
      final gestureState = processedData['gesture_state'] as int;
      final buttonState = processedData['button_state'] as int;
      final hallSensorState = buttonState; // Use button state as hall sensor state

      // Validate data range
      if (float < BleConstants.trainingDataMinValue || 
          float > BleConstants.trainingDataMaxValue) {
        LoggerService.logSystemAction(
          action: 'training_data_validation',
          feature: 'training',
          result: 'out_of_range',
          context: {
            'value': float,
            'min_value': BleConstants.trainingDataMinValue,
            'max_value': BleConstants.trainingDataMaxValue,
          },
        );
        return null;
      }

      // Detect gesture edge (0→1 transition)
      final gestureEdgeDetected = _dataProcessor.isGestureChanged(gestureState, lastGestureState) && 
                                 gestureState == BleConstants.gestureFlipDetected;

      // Add to buffer using data processor
      final updatedBuffer = _dataProcessor.updateDataBuffer(_dataBuffer, float, maxSize: BleConstants.maxTrainingDataPoints);
      _dataBuffer.clear();
      _dataBuffer.addAll(updatedBuffer);

      // Update current session if active
      if (currentSession != null && isTrainingActive) {
        return _updateSession(currentSession, float, gestureState, gestureEdgeDetected, hallSensorState);
      }

      LoggerService.debug('Training data received: weight=$float, gesture=$gestureState, hall=$hallSensorState (0x${hallSensorState.toRadixString(16).toUpperCase()})');
      return null;
      
    } catch (e) {
      LoggerService.logError(
        action: 'training_data_processing',
        feature: 'training',
        errorMessage: 'Error processing training data',
        error: e,
        context: {
          'data_length': data.length,
          'expected_length': BleConstants.trainingDataLength,
        },
      );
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

    final updatedDataPoints = List<TrainingDataPointEntity>.from(session.dataPoints)
      ..add(dataPoint);

    // Limit session data points to prevent memory issues
    if (updatedDataPoints.length > BleConstants.maxTrainingDataPoints) {
      updatedDataPoints.removeAt(0);
    }

    // Handle gesture event detection
    List<DateTime> updatedGestureEventTimes = List.from(session.gestureEventTimes);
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

      // Log gesture event
      LoggerService.logBusinessEvent(
        event: 'gesture_detected',
        feature: 'training',
        result: 'success',
        context: {
          'session_id': session.sessionId,
          'gesture_type': 'flip',
          'gesture_count': totalGestureEvents,
          'weight_at_detection': value,
          'sequence_number': session.totalSamples + 1,
        },
      );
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
    const uiBufferSize = BleConstants.trainingDataFrequency * 10; // 10 seconds at 60Hz
    return _dataBuffer.length > uiBufferSize
        ? _dataBuffer.sublist(_dataBuffer.length - uiBufferSize)
        : List<double>.from(_dataBuffer);
  }

  /// Clear data buffer
  void clearDataBuffer() {
    _dataBuffer.clear();
  }
}