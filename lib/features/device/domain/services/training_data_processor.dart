import 'dart:typed_data';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';

class TrainingDataProcessor {
  /// Process training data from BLE device
  Map<String, dynamic> processTrainingData(Uint8List data) {
    try {
      // Validate data length
      if (data.length < 6) {
        LoggerService.logSystemAction(
          action: 'training_data_validation',
          feature: 'training',
          result: 'invalid_length',
          context: {
            'data_length': data.length,
            'expected_minimum': 6,
          },
        );
        return {'error': 'Invalid data length: ${data.length}'};
      }
      
      // Parse 6-byte data format
      final byteData = ByteData.sublistView(data);
      
      // Extract hall sensor data (first 4 bytes as float32)
      final hallSensorValue = byteData.getFloat32(0, Endian.little);
      
      // Extract gesture state (byte 4)
      final gestureState = data[4];
      
      // Extract button state (byte 5)
      final buttonState = data[5];
      
      final processedData = {
        'hall_sensor': hallSensorValue,
        'gesture_state': gestureState,
        'button_state': buttonState,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'raw_data': data.toList(),
      };
      
      LoggerService.logSystemAction(
        action: 'training_data_processed',
        feature: 'training',
        result: 'success',
        context: {
          'hall_sensor_value': hallSensorValue,
          'gesture_state': gestureState,
          'button_state': buttonState,
          'data_size': data.length,
        },
      );
      
      return processedData;
      
    } catch (e) {
      LoggerService.logError(
        action: 'training_data_processing',
        feature: 'training',
        errorMessage: 'Failed to process training data',
        error: e,
        context: {
          'data_length': data.length,
          'raw_data': data.toList(),
        },
      );
      
      return {'error': 'Processing failed: $e'};
    }
  }
  
  /// Update data buffer with new values
  List<double> updateDataBuffer(List<double> buffer, double newValue, {int maxSize = 100}) {
    final updatedBuffer = List<double>.from(buffer);
    updatedBuffer.add(newValue);
    
    // Keep buffer size manageable
    if (updatedBuffer.length > maxSize) {
      updatedBuffer.removeRange(0, updatedBuffer.length - maxSize);
    }
    
    return updatedBuffer;
  }
  
  /// Detect gesture changes
  bool isGestureChanged(int currentGesture, int previousGesture) {
    return currentGesture != previousGesture;
  }
  
  /// Get gesture name from state
  String getGestureName(int gestureState) {
    switch (gestureState) {
      case BleConstants.gestureNone:
        return 'None';
      case 1: // gesturePinch
        return 'Pinch';
      case 2: // gestureGrip
        return 'Grip';
      case 3: // gestureSpread
        return 'Spread';
      default:
        return 'Unknown ($gestureState)';
    }
  }
  
  /// Log gesture event
  void logGestureEvent(int gestureState, int previousGesture, String sessionId) {
    LoggerService.logBusinessEvent(
      event: 'training_gesture_detected',
      feature: 'training',
      result: 'success',
      context: {
        'session_id': sessionId,
        'gesture_state': gestureState,
        'previous_gesture': previousGesture,
        'gesture_name': getGestureName(gestureState),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }
  
  /// Calculate data statistics
  Map<String, dynamic> calculateDataStats(List<double> buffer) {
    if (buffer.isEmpty) {
      return {
        'count': 0,
        'min': 0.0,
        'max': 0.0,
        'average': 0.0,
      };
    }
    
    final min = buffer.reduce((a, b) => a < b ? a : b);
    final max = buffer.reduce((a, b) => a > b ? a : b);
    final average = buffer.reduce((a, b) => a + b) / buffer.length;
    
    return {
      'count': buffer.length,
      'min': min,
      'max': max,
      'average': average,
    };
  }
}