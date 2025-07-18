import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../models/ble_device_model.dart';
import '../../core/ble_constants.dart';

class BleConnectionManager {
  final Map<String, StreamController<BleDeviceModel>> _connectionControllers = {};
  final Map<String, StreamSubscription> _deviceStateSubscriptions = {};

  Future<void> connectToDevice(String deviceId) async {
    LoggerService.info('BleConnectionManager: Connecting to device $deviceId');
    
    try {
      // Check bluetooth state first
      final adapterState = await FlutterBluePlus.adapterState.first;
      LoggerService.info('BleConnectionManager: Bluetooth adapter state: $adapterState');
      
      if (adapterState != BluetoothAdapterState.on) {
        throw const DeviceFailure('Bluetooth is not enabled', 'bluetooth_disabled');
      }
      
      // Get device using direct lookup
      BluetoothDevice? device = _getBluetoothDevice(deviceId);
      
      if (device == null) {
        LoggerService.error('BleConnectionManager: Failed to get device $deviceId');
        throw const DeviceFailure('Device not found. Please scan again and try connecting immediately after finding the device.', 'device_not_found');
      }

      // Check if device is already connected
      if (device.isConnected) {
        LoggerService.info('BleConnectionManager: Device $deviceId is already connected');
        return;
      }

      LoggerService.info('BleConnectionManager: Attempting connection to ${device.platformName} ($deviceId)');
      
      // Check the current connection state before attempting to connect
      final currentState = await device.connectionState.first;
      LoggerService.info('BleConnectionManager: Current connection state: $currentState');
      
      // Listen to connection state changes
      device.connectionState.listen((connectionState) {
        LoggerService.info('BleConnectionManager: Connection state for $deviceId: $connectionState');
      });
      
      LoggerService.info('BleConnectionManager: Calling device.connect() now...');
      
      try {
        await device.connect(timeout: BleConstants.connectionTimeout);
        LoggerService.info('BleConnectionManager: device.connect() completed successfully');
        
        // Verify connection is actually established
        final connectionState = await device.connectionState.first;
        if (connectionState != BluetoothConnectionState.connected) {
          throw const DeviceFailure('Connection verification failed', 'connection_verification_failed');
        }
      } on Exception catch (e, stackTrace) {
        LoggerService.error('BleConnectionManager: Flutter Blue Plus Exception: $e');
        LoggerService.error('BleConnectionManager: Stack trace: $stackTrace');
        rethrow;
      }
      
      LoggerService.info('BleConnectionManager: Successfully connected to $deviceId');
      
      // Update connection state
      _updateConnectionState(deviceId, device);
      
    } catch (e) {
      LoggerService.error('BleConnectionManager: Raw connection error - ${e.runtimeType}: $e');
      
      if (e is DeviceFailure) {
        LoggerService.error('BleConnectionManager: DeviceFailure - ${e.message} (${e.code})');
        rethrow;
      }
      
      // Handle specific flutter_blue_plus exceptions
      final failure = _parseConnectionError(e);
      LoggerService.error('BleConnectionManager: Processed error - ${failure.message} (${failure.code})');
      throw failure;
    }
  }

  Future<void> disconnectDevice(String deviceId) async {
    LoggerService.info('BleConnectionManager: Disconnecting device $deviceId');
    
    try {
      BluetoothDevice? device = _getBluetoothDevice(deviceId);
      
      if (device == null) {
        LoggerService.warning('BleConnectionManager: Device $deviceId not found, may already be disconnected');
        return;
      }

      LoggerService.info('BleConnectionManager: Calling device.disconnect() for $deviceId');
      await device.disconnect();
      LoggerService.info('BleConnectionManager: Successfully disconnected $deviceId');
      
      // Stop monitoring device connection state
      _stopDeviceStateMonitoring(deviceId);
      
      // Update connection state
      _updateConnectionState(deviceId, device);
      
    } catch (e) {
      LoggerService.error('BleConnectionManager: Raw disconnection error - ${e.runtimeType}: $e');
      
      if (e is DeviceFailure) {
        LoggerService.error('BleConnectionManager: DeviceFailure during disconnect - ${e.message} (${e.code})');
        rethrow;
      }
      
      final failure = _parseDisconnectionError(e);
      if (failure != null) {
        LoggerService.error('BleConnectionManager: Processed disconnect error - ${failure.message} (${failure.code})');
        throw failure;
      }
    }
  }

  Stream<BleDeviceModel> watchConnectionState(String deviceId) {
    LoggerService.info('BleConnectionManager: watchConnectionState called for device $deviceId');
    
    if (!_connectionControllers.containsKey(deviceId)) {
      LoggerService.info('BleConnectionManager: Creating new stream controller for device $deviceId');
      _connectionControllers[deviceId] = StreamController<BleDeviceModel>.broadcast();
    }
    
    // Get device and start monitoring
    final device = _getBluetoothDevice(deviceId);
    if (device != null) {
      LoggerService.info('BleConnectionManager: Device found, starting monitoring for $deviceId');
      _startDeviceStateMonitoring(deviceId, device);
      
      // Emit current state immediately
      final deviceName = device.platformName.isNotEmpty ? device.platformName : 'Unknown Device';
      final currentState = BleDeviceModel(
        id: deviceId,
        name: deviceName,
        platformName: device.platformName,
        rssi: 0,
        isConnectable: true,
        isConnected: device.isConnected,
        serviceUuids: [],
        lastSeen: DateTime.now(),
      );
      
      LoggerService.info('BleConnectionManager: Emitting initial state for $deviceId - isConnected: ${device.isConnected}');
      
      if (!_connectionControllers[deviceId]!.isClosed) {
        _connectionControllers[deviceId]!.add(currentState);
      }
    } else {
      LoggerService.error('BleConnectionManager: Failed to get device $deviceId for monitoring');
    }
    
    return _connectionControllers[deviceId]!.stream;
  }

  void _updateConnectionState(String deviceId, BluetoothDevice device) {
    if (_connectionControllers.containsKey(deviceId)) {
      final deviceName = device.platformName.isNotEmpty ? device.platformName : 'Unknown Device';
      
      final deviceModel = BleDeviceModel(
        id: deviceId,
        name: deviceName,
        platformName: device.platformName,
        rssi: 0,
        isConnectable: true,
        isConnected: device.isConnected,
        serviceUuids: [],
        lastSeen: DateTime.now(),
      );
      
      if (_connectionControllers.containsKey(deviceId) && 
          !_connectionControllers[deviceId]!.isClosed) {
        _connectionControllers[deviceId]!.add(deviceModel);
      }
    }
  }

  void _startDeviceStateMonitoring(String deviceId, BluetoothDevice device) {
    LoggerService.info('BleConnectionManager: Starting connection state monitoring for $deviceId');
    
    if (_deviceStateSubscriptions.containsKey(deviceId)) {
      LoggerService.info('BleConnectionManager: Already monitoring device $deviceId, skipping');
      return;
    }
    
    _deviceStateSubscriptions[deviceId] = device.connectionState.listen(
      (connectionState) {
        LoggerService.info('BleConnectionManager: Device $deviceId connection state changed to: $connectionState');
        
        final isConnected = connectionState == BluetoothConnectionState.connected;
        
        final deviceName = device.platformName.isNotEmpty ? device.platformName : 'Unknown Device';
        final deviceModel = BleDeviceModel(
          id: deviceId,
          name: deviceName,
          platformName: device.platformName,
          rssi: 0,
          isConnectable: true,
          isConnected: isConnected,
          serviceUuids: [],
          lastSeen: DateTime.now(),
        );
        
        if (!_connectionControllers.containsKey(deviceId)) {
          _connectionControllers[deviceId] = StreamController<BleDeviceModel>.broadcast();
        }
        
        if (_connectionControllers.containsKey(deviceId) && 
            !_connectionControllers[deviceId]!.isClosed) {
          _connectionControllers[deviceId]!.add(deviceModel);
          LoggerService.info('BleConnectionManager: Event added to stream controller');
        } else {
          LoggerService.warning('BleConnectionManager: Cannot add event - controller is closed or missing for $deviceId');
        }
        
        if (!isConnected) {
          LoggerService.warning('BleConnectionManager: Device $deviceId disconnected unexpectedly');
          _stopDeviceStateMonitoring(deviceId);
        }
      },
      onError: (error) {
        LoggerService.error('BleConnectionManager: Error monitoring device $deviceId connection state: $error');
        _stopDeviceStateMonitoring(deviceId);
      },
    );
  }
  
  void _stopDeviceStateMonitoring(String deviceId) {
    if (_deviceStateSubscriptions.containsKey(deviceId)) {
      LoggerService.info('BleConnectionManager: Stopping connection state monitoring for $deviceId');
      _deviceStateSubscriptions[deviceId]?.cancel();
      _deviceStateSubscriptions.remove(deviceId);
    }
  }

  BluetoothDevice? _getBluetoothDevice(String deviceId) {
    LoggerService.info('BleConnectionManager: Getting device $deviceId via direct lookup');
    
    try {
      final connectedDevices = FlutterBluePlus.connectedDevices;
      for (final device in connectedDevices) {
        if (device.remoteId.toString() == deviceId) {
          LoggerService.info('BleConnectionManager: Found device $deviceId in connected devices');
          return device;
        }
      }
      
      LoggerService.info('BleConnectionManager: Creating device $deviceId from MAC address');
      final device = BluetoothDevice.fromId(deviceId);
      LoggerService.info('BleConnectionManager: Successfully created device $deviceId');
      return device;
      
    } catch (e) {
      LoggerService.error('BleConnectionManager: Failed to get device $deviceId: $e');
      return null;
    }
  }

  DeviceFailure _parseConnectionError(dynamic e) {
    String errorCode = 'connection_error';
    String errorMessage = 'Failed to connect to device';
    
    final errorString = e.toString().toLowerCase();
    final errorType = e.runtimeType.toString().toLowerCase();
    
    if (errorString.contains('gatt_error') || errorString.contains('gatt') || errorType.contains('gatt')) {
      errorCode = 'gatt_error';
      errorMessage = 'GATT connection error - device may be busy or out of range';
    } else if (errorString.contains('timeout') || errorType.contains('timeout')) {
      errorCode = 'connection_timeout';
      errorMessage = 'Connection timed out - device may be too far away';
    } else if (errorString.contains('already_connected') || errorString.contains('already connected')) {
      errorCode = 'already_connected';
      errorMessage = 'Device is already connected';
    } else if (errorString.contains('device_disconnected') || errorString.contains('disconnected')) {
      errorCode = 'device_disconnected';
      errorMessage = 'Device disconnected during connection attempt';
    } else if (errorString.contains('permission') || errorType.contains('permission')) {
      errorCode = 'permission_denied';
      errorMessage = 'Bluetooth permission denied';
    } else if (errorString.contains('bluetooth_off') || errorString.contains('disabled')) {
      errorCode = 'bluetooth_disabled';
      errorMessage = 'Bluetooth is disabled';
    } else if (errorString.contains('not_found') || errorString.contains('unknown device')) {
      errorCode = 'device_not_found';
      errorMessage = 'Device not found or not available';
    } else if (errorString.contains('state')) {
      errorCode = 'invalid_state';
      errorMessage = 'Device in invalid state for connection';
    } else {
      errorMessage = 'Failed to connect to device: $errorString';
    }
    
    return DeviceFailure(errorMessage, errorCode);
  }

  DeviceFailure? _parseDisconnectionError(dynamic e) {
    final errorString = e.toString().toLowerCase();
    final errorType = e.runtimeType.toString().toLowerCase();
    
    if (errorString.contains('already disconnected') || errorString.contains('not connected')) {
      LoggerService.info('BleConnectionManager: Device was already disconnected');
      return null; // Not really an error
    }
    
    String errorCode = 'disconnection_error';
    String errorMessage = 'Failed to disconnect device';
    
    if (errorString.contains('gatt') || errorType.contains('gatt')) {
      errorCode = 'gatt_error';
      errorMessage = 'GATT disconnection error';
    } else if (errorString.contains('timeout') || errorType.contains('timeout')) {
      errorCode = 'disconnection_timeout';
      errorMessage = 'Disconnection timed out';
    } else {
      errorMessage = 'Failed to disconnect device: $errorString';
    }
    
    return DeviceFailure(errorMessage, errorCode);
  }

  void dispose() {
    LoggerService.info('BleConnectionManager: Disposing connection manager');
    
    // Close all connection controllers
    for (final controller in _connectionControllers.values) {
      if (!controller.isClosed) {
        controller.close();
      }
    }
    _connectionControllers.clear();
    
    // Cancel all device state monitoring subscriptions
    for (final subscription in _deviceStateSubscriptions.values) {
      subscription.cancel();
    }
    _deviceStateSubscriptions.clear();
  }
}