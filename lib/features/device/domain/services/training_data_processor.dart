import 'dart:typed_data';
import '../../core/ble_constants.dart';

class TrainingDataProcessor {
  // Voltage state tracking for alternating channels
  double _leftVoltage = 1.55;
  double _rightVoltage = 1.55;
  int _leftTimestamp = 0;
  int _rightTimestamp = 0;

  /// Process training data from BLE device (new 3-byte format)
  Map<String, dynamic> processTrainingData(Uint8List data) {
    try {
      // Validate data length for new 3-byte format
      if (data.length < 3) {
        return {'error': 'Invalid data length: ${data.length}'};
      }

      // Parse 3-byte data format according to FormaDue V3 specification
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      // Step 1: Extract Weight (12 bits)
      final weightLow = data[0]; // bits 0-7
      final weightHigh = data[1] & 0x0F; // bits 8-11 (mask lower 4 bits)
      final encodedWeight = (weightHigh << 8) | weightLow;
      final actualWeightKg = (encodedWeight / 10.0) * 25.0; // Multiply by 25 for UI load testing

      // Step 2: Extract Gesture (1 bit)
      final gestureBit = (data[1] >> 4) & 0x01; // Extract bit 4
      final gestureDetected = gestureBit == 1;
      
      // Step 3: Extract Hall State (1 bit)  
      final hallBit = (data[1] >> 5) & 0x01; // Extract bit 5
      final hallTriggered = hallBit == 1;
      
      // Step 4: Extract Channel (1 bit)
      final channelBit = (data[1] >> 6) & 0x01; // Extract bit 6
      final isRightChannel = channelBit == 1;
      
      // Step 5: Extract Voltage (8 bits)
      final encodedVoltage = data[2]; // Full byte
      final normalized = encodedVoltage / 255.0;
      final actualVoltage = 1.55 + (normalized * 0.3);
      
      // Update voltage state tracking
      if (isRightChannel) {
        _rightVoltage = actualVoltage;
        _rightTimestamp = timestamp;
      } else {
        _leftVoltage = actualVoltage;
        _leftTimestamp = timestamp;
      }

      final processedData = {
        'hall_sensor': actualWeightKg, // Weight value for backward compatibility
        'gesture_state': gestureDetected ? 1 : 0, // Convert to int for compatibility
        'button_state': hallTriggered ? 1 : 0, // Hall state for compatibility
        'weight_kg': actualWeightKg,
        'gesture_detected': gestureDetected,
        'hall_triggered': hallTriggered,
        'voltage_channel': isRightChannel ? 'right' : 'left',
        'current_voltage': actualVoltage,
        'left_voltage': _leftVoltage,
        'right_voltage': _rightVoltage,
        'left_voltage_age_ms': timestamp - _leftTimestamp,
        'right_voltage_age_ms': timestamp - _rightTimestamp,
        'timestamp': timestamp,
        'raw_data': data.toList(),
      };

      return processedData;
    } catch (e) {
      return {'error': 'Processing failed: $e'};
    }
  }

  /// Update data buffer with new values
  List<double> updateDataBuffer(List<double> buffer, double newValue,
      {int maxSize = 100}) {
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
