import 'dart:collection';
import 'package:flutter/foundation.dart';

/// Service to calculate rolling moving average for force data
/// Uses a 112ms window for smoothing max pull readings
class RollingAverageService {
  static const int _windowDurationMs = 112; // 112ms window as requested
  
  // Calculate window size: 112ms at 67Hz ≈ 7.5 samples, round to 8
  static const int _windowSize = 8; // (112ms / 1000ms) * 67Hz ≈ 7.5, rounded to 8
  
  final Queue<double> _dataWindow = Queue<double>();
  double _runningSum = 0.0;
  double _currentAverage = 0.0;
  
  // Track if we're in max pull mode
  bool _isMaxPullMode = false;
  
  /// Enable/disable max pull mode averaging
  void setMaxPullMode(bool enabled) {
    if (_isMaxPullMode != enabled) {
      _isMaxPullMode = enabled;
      if (!enabled) {
        // Clear when exiting max pull mode
        clear();
      }
      debugPrint('🔄 [RollingAverage] Max pull mode: $enabled (window: ${_windowDurationMs}ms, size: $_windowSize samples)');
    }
  }
  
  /// Add a new data point and calculate the rolling average
  double addDataPoint(double value, {required String trainingType}) {
    // Only apply rolling average for max_pull and sustainable_force training
    if (trainingType != 'max_pull' && trainingType != 'sustainable_force') {
      _currentAverage = value;
      return value; // Return raw value for other training types
    }
    
    // Add new value to window
    _dataWindow.addLast(value);
    _runningSum += value;
    
    // Remove oldest value if window exceeds size
    if (_dataWindow.length > _windowSize) {
      final removedValue = _dataWindow.removeFirst();
      _runningSum -= removedValue;
    }
    
    // Calculate average
    if (_dataWindow.isNotEmpty) {
      _currentAverage = _runningSum / _dataWindow.length;
    } else {
      _currentAverage = 0.0;
    }
    
    return _currentAverage;
  }
  
  /// Get the current rolling average without adding new data
  double get currentAverage => _currentAverage;
  
  /// Get the current window size (for debugging)
  int get currentWindowSize => _dataWindow.length;
  
  /// Check if window is full
  bool get isWindowFull => _dataWindow.length >= _windowSize;
  
  /// Clear the rolling average window
  void clear() {
    _dataWindow.clear();
    _runningSum = 0.0;
    _currentAverage = 0.0;
  }
  
  /// Get statistics about the current window (for debugging)
  Map<String, dynamic> getWindowStats() {
    if (_dataWindow.isEmpty) {
      return {
        'windowSize': 0,
        'average': 0.0,
        'min': 0.0,
        'max': 0.0,
        'sum': 0.0,
      };
    }
    
    final values = _dataWindow.toList();
    values.sort();
    
    return {
      'windowSize': _dataWindow.length,
      'targetSize': _windowSize,
      'average': _currentAverage,
      'min': values.first,
      'max': values.last,
      'sum': _runningSum,
      'windowDurationMs': _windowDurationMs,
    };
  }
}