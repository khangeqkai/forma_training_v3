import 'dart:async';
import '../../core/ble_constants.dart';
import 'ble_connection_service.dart';

/// Service for managing BLE training mode operations
class BleTrainingModeService {
  final BleConnectionService _connectionService;
  StreamSubscription? _dataStreamSubscription; // CRITICAL FIX: Store subscription

  BleTrainingModeService(this._connectionService);

  /// Enable notifications for training data stream
  Future<void> enableTrainingDataNotifications(
      Function(List<int>) onDataReceived) async {
    // If the session's device dropped, re-attach to that same device
    if (!_connectionService.isConnected) {
      await _connectionService.reconnectToLastDevice();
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
      // CRITICAL FIX: Cancel existing subscription to prevent double streams
      await _dataStreamSubscription?.cancel();
      _dataStreamSubscription = null;
      
      // Enable notifications
      await characteristic.setNotifyValue(true);

      // CRITICAL FIX: Store the subscription so we can cancel it later
      _dataStreamSubscription = characteristic.onValueReceived.listen((data) {
        if (data.isNotEmpty) {
          onDataReceived(data);
        }
      });
      _connectionService.markSessionActive(true);
    } catch (e) {
      rethrow;
    }
  }

  /// Disable notifications for training data stream
  Future<void> disableTrainingDataNotifications() async {
    // Stop listening first: after a disconnect the checks below throw, and the
    // listener on the dead connection must not outlive the session.
    await _dataStreamSubscription?.cancel();
    _dataStreamSubscription = null;
    _connectionService.markSessionActive(false);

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
  
  /// CRITICAL FIX: Dispose method to clean up stream subscriptions
  Future<void> dispose() async {
    await _dataStreamSubscription?.cancel();
    _dataStreamSubscription = null;
    _connectionService.markSessionActive(false);
  }
}
