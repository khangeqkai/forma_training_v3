import 'dart:async';
import '../../../../../core/services/logger_service.dart';
import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/ble_device_entity.dart';
import '../../../core/ble_constants.dart';

class BleConnectionRetryManager {
  Timer? _reconnectTimer;
  
  void scheduleConnectionRetry({
    required BleDeviceEntity device,
    required int connectionAttempts,
    required Function(BleDeviceEntity) onRetry,
  }) {
    _reconnectTimer?.cancel();
    
    // Use exponential backoff for retry delays
    final retryDelay = BleConstants.getRetryDelay(connectionAttempts);
    
    LoggerService.info('BleConnectionRetryManager: Scheduling retry in ${retryDelay.inSeconds} seconds');
    _reconnectTimer = Timer(retryDelay, () {
      LoggerService.info('BleConnectionRetryManager: Retrying connection to ${device.name}');
      onRetry(device);
    });
  }

  bool shouldRetryConnection({
    required Failure failure,
    required int connectionAttempts,
  }) {
    // Check if we should retry based on failure type
    if (!_isRetryableFailure(failure)) {
      return false;
    }
    
    // Check if we haven't exceeded retry limit
    return BleConstants.shouldRetry(connectionAttempts);
  }

  bool _isRetryableFailure(Failure failure) {
    // Retry for temporary connection issues
    const retryableCodes = [
      'connection_timeout',
      'device_disconnected',
      'connection_lost',
      'bluetooth_unavailable',
    ];
    
    return retryableCodes.contains(failure.code);
  }

  void cancelRetry() {
    LoggerService.info('BleConnectionRetryManager: Cancelling scheduled retry');
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  void dispose() {
    LoggerService.info('BleConnectionRetryManager: Disposing retry manager');
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }
}