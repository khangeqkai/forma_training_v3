import 'dart:async';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';
import 'ble_connection_service.dart';

/// Service for managing BLE training mode operations
class BleTrainingModeService {
  final BleConnectionService _connectionService;

  BleTrainingModeService(this._connectionService);

  /// Enable notifications for training data stream
  Future<void> enableTrainingDataNotifications(Function(List<int>) onDataReceived) async {
    LoggerService.info('BleTrainingModeService: Attempting to enable training data notifications');
    LoggerService.info('BleTrainingModeService: Device connected: ${_connectionService.isConnected}');
    LoggerService.info('BleTrainingModeService: Available characteristics: ${_connectionService.characteristicsCount}');
    
    // If no device connected, try to reconnect to a Forma device
    if (!_connectionService.isConnected) {
      LoggerService.info('BleTrainingModeService: No device connected, searching for Forma devices...');
      await _connectionService.reconnectToFormaDevice();
    }
    
    // Double-check device connection
    if (!_connectionService.isConnected) {
      throw Exception('No Forma device connected for notifications');
    }

    final characteristic = _connectionService.getCharacteristic(BleConstants.trainingDataStreamUuid);
    if (characteristic == null) {
      LoggerService.error('BleTrainingModeService: Training data stream characteristic not found');
      throw Exception('Training data stream characteristic not found');
    }

    if (!characteristic.properties.notify) {
      throw Exception('Training data stream characteristic does not support notifications');
    }

    try {
      // Enable notifications
      await characteristic.setNotifyValue(true);
      
      // Listen for data
      characteristic.lastValueStream.listen((data) {
        if (data.isNotEmpty) {
          onDataReceived(data);
        }
      });

      LoggerService.info('BleTrainingModeService: Training data notifications enabled');
    } catch (e) {
      LoggerService.error('BleTrainingModeService: Failed to enable training data notifications - $e');
      rethrow;
    }
  }

  /// Disable notifications for training data stream
  Future<void> disableTrainingDataNotifications() async {
    if (!_connectionService.isConnected) {
      throw Exception('No device connected');
    }

    final characteristic = _connectionService.getCharacteristic(BleConstants.trainingDataStreamUuid);
    if (characteristic == null) {
      throw Exception('Training data stream characteristic not found');
    }

    try {
      await characteristic.setNotifyValue(false);
      LoggerService.info('BleTrainingModeService: Training data notifications disabled');
    } catch (e) {
      LoggerService.error('BleTrainingModeService: Failed to disable training data notifications - $e');
      rethrow;
    }
  }

  /// Check if training characteristics are available
  bool hasTrainingCharacteristics() {
    final controlUuid = BleConstants.trainingModeControlUuid.toUpperCase();
    final dataUuid = BleConstants.trainingDataStreamUuid.toUpperCase();
    
    final hasControl = _connectionService.isCharacteristicAvailable(controlUuid);
    final hasData = _connectionService.isCharacteristicAvailable(dataUuid);
    
    LoggerService.info('BleTrainingModeService: hasTrainingCharacteristics check:');
    LoggerService.info('BleTrainingModeService: - Control UUID ($controlUuid): $hasControl');
    LoggerService.info('BleTrainingModeService: - Data UUID ($dataUuid): $hasData');
    LoggerService.info('BleTrainingModeService: - Total characteristics: ${_connectionService.characteristicsCount}');
    
    return hasControl && hasData;
  }
}