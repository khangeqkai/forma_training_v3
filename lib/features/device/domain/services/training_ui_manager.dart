import 'dart:async';
import '../../../../core/services/logger_service.dart';

class TrainingUiManager {
  Timer? _uiUpdateTimer;
  
  /// Start UI update timer
  void startUiUpdateTimer(Function() onUpdate) {
    _uiUpdateTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      onUpdate();
    });
    
    LoggerService.logSystemAction(
      action: 'training_ui_timer_started',
      feature: 'training',
      result: 'success',
      context: {
        'update_interval_ms': 100,
      },
    );
  }
  
  /// Stop UI update timer
  void stopUiUpdateTimer() {
    _uiUpdateTimer?.cancel();
    _uiUpdateTimer = null;
    
    LoggerService.logSystemAction(
      action: 'training_ui_timer_stopped',
      feature: 'training',
      result: 'success',
      context: {},
    );
  }
  
  /// Update recent data buffer for UI display
  List<double> updateRecentDataBuffer(List<double> buffer, double newValue) {
    final updatedBuffer = List<double>.from(buffer);
    updatedBuffer.add(newValue);
    
    // Keep only last 20 values for UI display
    if (updatedBuffer.length > 20) {
      updatedBuffer.removeAt(0);
    }
    
    return updatedBuffer;
  }
  
  /// Check if data is recent (within last 2 seconds)
  bool isDataRecent(DateTime lastDataReceived) {
    final now = DateTime.now();
    final timeSinceLastData = now.difference(lastDataReceived);
    return timeSinceLastData.inSeconds < 2;
  }
  
  /// Get UI status based on training state
  String getUiStatus({
    required bool isTrainingActive,
    required bool isConnected,
    required bool hasCharacteristics,
    required bool isDataRecent,
    String? errorMessage,
  }) {
    if (errorMessage != null) {
      return 'Error: $errorMessage';
    }
    
    if (!isConnected) {
      return 'Device not connected';
    }
    
    if (!hasCharacteristics) {
      return 'Training characteristics not available';
    }
    
    if (!isTrainingActive) {
      return 'Training not active';
    }
    
    if (!isDataRecent) {
      return 'No recent data';
    }
    
    return 'Training active';
  }
  
  /// Dispose resources
  void dispose() {
    stopUiUpdateTimer();
  }
}