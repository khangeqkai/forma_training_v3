import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/errors/failures.dart';
import '../models/ble_device_model.dart';
import '../../core/ble_constants.dart';

class BleConnectionManager {
  final Map<String, StreamController<BleDeviceModel>> _connectionControllers =
      {};
  final Map<String, StreamSubscription> _deviceStateSubscriptions = {};

  Future<void> connectToDevice(String deviceId) async {
    try {
      // Check bluetooth state first. Browsers expose no adapter state; there
      // the device id only exists because the user just picked it from the
      // browser's Bluetooth list, and a powered-off adapter fails the connect.
      if (!kIsWeb) {
        final adapterState = await FlutterBluePlus.adapterState.first;

        if (adapterState != BluetoothAdapterState.on) {
          throw const DeviceFailure(
              'Bluetooth is not enabled', 'bluetooth_disabled');
        }
      }

      // Get device using direct lookup
      BluetoothDevice? device = _getBluetoothDevice(deviceId);

      if (device == null) {
        throw const DeviceFailure(
            'Device not found. Please scan again and try connecting immediately after finding the device.',
            'device_not_found');
      }

      // Check if device is already connected
      if (device.isConnected) {
        return;
      }

      if (kIsWeb) {
        // flutter_blue_plus times out only the wait for the connection
        // state, not the browser's own gatt.connect(), which can hang. Give
        // that one limit too, and cancel the attempt when it passes.
        await device
            .connect(timeout: BleConstants.connectionTimeout)
            .timeout(BleConstants.connectionTimeout, onTimeout: () async {
          // The timeout is what gets reported; a failed cancel is logged
          await device.disconnect().catchError((Object e) =>
              debugPrint('Cancelling a timed-out connect failed: $e'));
          throw const DeviceFailure(
              'Connection timed out. Please try again.', 'connection_timeout');
        });
      } else {
        await device.connect(timeout: BleConstants.connectionTimeout);
      }

      // Verify connection is actually established
      final connectionState = await device.connectionState.first;
      if (connectionState != BluetoothConnectionState.connected) {
        throw const DeviceFailure(
            'Connection verification failed', 'connection_verification_failed');
      }

      // Update connection state
      _updateConnectionState(deviceId, device);
    } catch (e) {
      if (e is DeviceFailure) {
        rethrow;
      }

      // Handle specific flutter_blue_plus exceptions
      final failure = _parseConnectionError(e);
      throw failure;
    }
  }

  Future<void> disconnectDevice(String deviceId) async {
    try {
      BluetoothDevice? device = _getBluetoothDevice(deviceId);

      if (device == null) {
        return;
      }

      await device.disconnect();

      // Stop monitoring device connection state
      _stopDeviceStateMonitoring(deviceId);

      // Update connection state
      _updateConnectionState(deviceId, device);
    } catch (e) {
      if (e is DeviceFailure) {
        rethrow;
      }

      final failure = _parseDisconnectionError(e);
      if (failure != null) {
        throw failure;
      }
    }
  }

  Stream<BleDeviceModel> watchConnectionState(String deviceId) {
    if (!_connectionControllers.containsKey(deviceId)) {
      _connectionControllers[deviceId] =
          StreamController<BleDeviceModel>.broadcast();
    }

    // Get device and start monitoring
    final device = _getBluetoothDevice(deviceId);
    if (device != null) {
      _startDeviceStateMonitoring(deviceId, device);

      // Emit current state immediately
      final deviceName = device.platformName.isNotEmpty
          ? device.platformName
          : 'Unknown Device';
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

      if (!_connectionControllers[deviceId]!.isClosed) {
        _connectionControllers[deviceId]!.add(currentState);
      }
    }

    return _connectionControllers[deviceId]!.stream;
  }

  void _updateConnectionState(String deviceId, BluetoothDevice device) {
    if (_connectionControllers.containsKey(deviceId)) {
      final deviceName = device.platformName.isNotEmpty
          ? device.platformName
          : 'Unknown Device';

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
    if (_deviceStateSubscriptions.containsKey(deviceId)) {
      return;
    }

    _deviceStateSubscriptions[deviceId] = device.connectionState.listen(
      (connectionState) {
        final isConnected =
            connectionState == BluetoothConnectionState.connected;

        final deviceName = device.platformName.isNotEmpty
            ? device.platformName
            : 'Unknown Device';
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
          _connectionControllers[deviceId] =
              StreamController<BleDeviceModel>.broadcast();
        }

        if (_connectionControllers.containsKey(deviceId) &&
            !_connectionControllers[deviceId]!.isClosed) {
          _connectionControllers[deviceId]!.add(deviceModel);
        }

        if (!isConnected) {
          _stopDeviceStateMonitoring(deviceId);
        }
      },
      onError: (error) {
        _stopDeviceStateMonitoring(deviceId);
      },
    );
  }

  void _stopDeviceStateMonitoring(String deviceId) {
    if (_deviceStateSubscriptions.containsKey(deviceId)) {
      _deviceStateSubscriptions[deviceId]?.cancel();
      _deviceStateSubscriptions.remove(deviceId);
    }
  }

  BluetoothDevice? _getBluetoothDevice(String deviceId) {
    try {
      final connectedDevices = FlutterBluePlus.connectedDevices;
      for (final device in connectedDevices) {
        if (device.remoteId.toString() == deviceId) {
          return device;
        }
      }

      final device = BluetoothDevice.fromId(deviceId);
      return device;
    } catch (e) {
      return null;
    }
  }

  DeviceFailure _parseConnectionError(dynamic e) {
    String errorCode = 'connection_error';
    String errorMessage = 'Failed to connect to device';

    final errorString = e.toString().toLowerCase();
    final errorType = e.runtimeType.toString().toLowerCase();

    if (errorString.contains('gatt_error') ||
        errorString.contains('gatt') ||
        errorType.contains('gatt')) {
      errorCode = 'gatt_error';
      errorMessage =
          'GATT connection error - device may be busy or out of range';
    } else if (errorString.contains('timeout') ||
        errorType.contains('timeout')) {
      errorCode = 'connection_timeout';
      errorMessage = 'Connection timed out - device may be too far away';
    } else if (errorString.contains('already_connected') ||
        errorString.contains('already connected')) {
      errorCode = 'already_connected';
      errorMessage = 'Device is already connected';
    } else if (errorString.contains('device_disconnected') ||
        errorString.contains('disconnected')) {
      errorCode = 'device_disconnected';
      errorMessage = 'Device disconnected during connection attempt';
    } else if (errorString.contains('permission') ||
        errorType.contains('permission')) {
      errorCode = 'permission_denied';
      errorMessage = 'Bluetooth permission denied';
    } else if (errorString.contains('bluetooth_off') ||
        errorString.contains('disabled')) {
      errorCode = 'bluetooth_disabled';
      errorMessage = 'Bluetooth is disabled';
    } else if (errorString.contains('not_found') ||
        errorString.contains('unknown device')) {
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

    if (errorString.contains('already disconnected') ||
        errorString.contains('not connected')) {
      return null; // Not really an error
    }

    String errorCode = 'disconnection_error';
    String errorMessage = 'Failed to disconnect device';

    if (errorString.contains('gatt') || errorType.contains('gatt')) {
      errorCode = 'gatt_error';
      errorMessage = 'GATT disconnection error';
    } else if (errorString.contains('timeout') ||
        errorType.contains('timeout')) {
      errorCode = 'disconnection_timeout';
      errorMessage = 'Disconnection timed out';
    } else {
      errorMessage = 'Failed to disconnect device: $errorString';
    }

    return DeviceFailure(errorMessage, errorCode);
  }

  void dispose() {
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
