import 'dart:async';
import '../../core/ble_constants.dart';
import 'ble_connection_service.dart';

/// Service for managing BLE training mode operations
class BleTrainingModeService {
  final BleConnectionService _connectionService;

  BleTrainingModeService(this._connectionService);

  /// Enable notifications for training data stream
  Future<void> enableTrainingDataNotifications(
      Function(List<int>) onDataReceived) async {
    // If no device connected, try to reconnect to a Forma device
    if (!_connectionService.isConnected) {
      await _connectionService.reconnectToFormaDevice();
    }

    // Double-check device connection
    if (!_connectionService.isConnected) {
      throw Exception('No Forma device connected for notifications');
    }

    final characteristic = _connectionService
        .getCharacteristic(BleConstants.trainingDataStreamUuid);
    if (characteristic == null) {
      throw Exception('Training data stream characteristic not found');
    }

    if (!characteristic.properties.notify) {
      throw Exception(
          'Training data stream characteristic does not support notifications');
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
    } catch (e) {
      rethrow;
    }
  }

  /// Disable notifications for training data stream
  Future<void> disableTrainingDataNotifications() async {
    if (!_connectionService.isConnected) {
      throw Exception('No device connected');
    }

    final characteristic = _connectionService
        .getCharacteristic(BleConstants.trainingDataStreamUuid);
    if (characteristic == null) {
      throw Exception('Training data stream characteristic not found');
    }

    try {
      await characteristic.setNotifyValue(false);
    } catch (e) {
      rethrow;
    }
  }

  /// Check if training characteristics are available
  bool hasTrainingCharacteristics() {
    final controlUuid = BleConstants.trainingModeControlUuid.toUpperCase();
    final dataUuid = BleConstants.trainingDataStreamUuid.toUpperCase();

    final hasControl =
        _connectionService.isCharacteristicAvailable(controlUuid);
    final hasData = _connectionService.isCharacteristicAvailable(dataUuid);

    return hasControl && hasData;
  }
}
