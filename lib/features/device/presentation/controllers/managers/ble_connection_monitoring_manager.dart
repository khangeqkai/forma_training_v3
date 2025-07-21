import 'dart:async';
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
    // Cancel existing subscription for this device
    _connectionSubscriptions[deviceId]?.cancel();
    
    final statusUsecase = _ref.read(getConnectionStatusUsecaseProvider);
    
    _connectionSubscriptions[deviceId] = statusUsecase.call(deviceId).listen(
      (device) {
        // Validate device data before processing
        if (device.name.isEmpty || device.id.isEmpty) {
          return;
        }
        
        onDeviceUpdated(device);
      },
      onError: (error) {
        onError(error.toString());
      },
    );
  }

  void stopConnectionMonitoring([String? deviceId]) {
    if (deviceId != null) {
      _connectionSubscriptions[deviceId]?.cancel();
      _connectionSubscriptions.remove(deviceId);
    } else {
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
    for (final device in devices) {
      startConnectionMonitoring(
        deviceId: device.id,
        onDeviceUpdated: onDeviceUpdated,
        onError: onError,
      );
    }
  }

  void dispose() {
    stopConnectionMonitoring(); // Stop all connection monitoring
  }
}