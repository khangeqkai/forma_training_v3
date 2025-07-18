import 'dart:async';
import '../../../../../core/services/logger_service.dart';
import '../../../domain/entities/ble_device_entity.dart';
import '../../providers/device_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BleConnectionMonitoringManager {
  final Ref _ref;
  final Map<String, StreamSubscription> _connectionSubscriptions = {};
  
  BleConnectionMonitoringManager(this._ref);

  void startConnectionMonitoring({
    required String deviceId,
    required Function(BleDeviceEntity) onDeviceUpdated,
    required Function(String) onError,
  }) {
    LoggerService.info('BleConnectionMonitoringManager: Starting connection monitoring for device $deviceId');
    
    // Cancel existing subscription for this device
    _connectionSubscriptions[deviceId]?.cancel();
    
    final statusUsecase = _ref.read(getConnectionStatusUsecaseProvider);
    LoggerService.info('BleConnectionMonitoringManager: Creating subscription for device $deviceId');
    
    _connectionSubscriptions[deviceId] = statusUsecase.call(deviceId).listen(
      (device) {
        LoggerService.info('BleConnectionMonitoringManager: Received connection state update for ${device.name} - connected: ${device.isConnected}');
        
        // Validate device data before processing
        if (device.name.isEmpty || device.id.isEmpty) {
          LoggerService.error('BleConnectionMonitoringManager: Received device with empty data - name: ${device.name}, id: ${device.id}');
          return;
        }
        
        onDeviceUpdated(device);
      },
      onError: (error) {
        LoggerService.error('BleConnectionMonitoringManager: Connection monitoring error - $error');
        onError(error.toString());
      },
    );
  }

  void stopConnectionMonitoring([String? deviceId]) {
    if (deviceId != null) {
      LoggerService.info('BleConnectionMonitoringManager: Stopping connection monitoring for device $deviceId');
      _connectionSubscriptions[deviceId]?.cancel();
      _connectionSubscriptions.remove(deviceId);
    } else {
      LoggerService.info('BleConnectionMonitoringManager: Stopping all connection monitoring');
      for (final subscription in _connectionSubscriptions.values) {
        subscription.cancel();
      }
      _connectionSubscriptions.clear();
    }
  }

  void startMonitoringForAllDevices({
    required List<BleDeviceEntity> devices,
    required Function(BleDeviceEntity) onDeviceUpdated,
    required Function(String) onError,
  }) {
    LoggerService.info('BleConnectionMonitoringManager: Starting monitoring for ${devices.length} connected devices');
    
    for (final device in devices) {
      startConnectionMonitoring(
        deviceId: device.id,
        onDeviceUpdated: onDeviceUpdated,
        onError: onError,
      );
    }
  }

  void dispose() {
    LoggerService.info('BleConnectionMonitoringManager: Disposing monitoring manager');
    LoggerService.info('BleConnectionMonitoringManager: Active connection subscriptions: ${_connectionSubscriptions.length}');
    stopConnectionMonitoring(); // Stop all connection monitoring
  }
}