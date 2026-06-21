import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/ble_device_model.dart';
import '../services/ble_scanner.dart';
import '../services/ble_connection_manager.dart';
import '../services/ble_permissions_manager.dart';
import '../../core/ble_constants.dart';

abstract class BleRemoteDataSource {
  Stream<List<BleDeviceModel>> scanForDevices({
    Duration? timeout,
    List<String>? serviceUuids,
  });

  Future<void> connectToDevice(String deviceId);
  Future<void> disconnectDevice(String deviceId);
  Stream<BleDeviceModel> watchConnectionState(String deviceId);
  Future<bool> isBluetoothEnabled();
  Future<bool> enableBluetooth();
  Future<bool> hasLocationPermission();
  Future<bool> requestLocationPermission();
  Future<bool> hasBluetoothPermissions();
  Future<bool> requestBluetoothPermissions();
  Future<List<BleDeviceModel>> getConnectedDevices();
  Future<void> stopScan();
}

class BleRemoteDataSourceImpl implements BleRemoteDataSource {
  final BleScanner _scanner = BleScanner();
  final BleConnectionManager _connectionManager = BleConnectionManager();
  final BlePermissionsManager _permissionsManager = BlePermissionsManager();

  @override
  Stream<List<BleDeviceModel>> scanForDevices({
    Duration? timeout,
    List<String>? serviceUuids,
  }) {
    // Stop scanning before connecting
    return _scanner.scanForDevices(
      timeout: timeout,
      serviceUuids: serviceUuids,
    );
  }

  @override
  Future<void> connectToDevice(String deviceId) async {
    // Stop scanning before connecting
    await _scanner.stopScan();

    await _connectionManager.connectToDevice(deviceId);
  }

  @override
  Future<void> disconnectDevice(String deviceId) async {
    await _connectionManager.disconnectDevice(deviceId);
  }

  @override
  Stream<BleDeviceModel> watchConnectionState(String deviceId) {
    return _connectionManager.watchConnectionState(deviceId);
  }

  @override
  Future<bool> isBluetoothEnabled() async {
    return _permissionsManager.isBluetoothEnabled();
  }

  @override
  Future<bool> enableBluetooth() async {
    return _permissionsManager.enableBluetooth();
  }

  @override
  Future<bool> hasLocationPermission() async {
    return _permissionsManager.hasLocationPermission();
  }

  @override
  Future<bool> requestLocationPermission() async {
    return _permissionsManager.requestLocationPermission();
  }

  @override
  Future<bool> hasBluetoothPermissions() async {
    return _permissionsManager.hasBluetoothPermissions();
  }

  @override
  Future<bool> requestBluetoothPermissions() async {
    return _permissionsManager.requestBluetoothPermissions();
  }

  @override
  Future<List<BleDeviceModel>> getConnectedDevices() async {
    // No fallback: a BLE/platform error (Bluetooth off, permission revoked)
    // must propagate to the repository's Either mapping so callers can tell
    // "lookup failed" apart from "no devices connected".
    final connectedDevices = FlutterBluePlus.connectedDevices;
    final deviceModels = <BleDeviceModel>[];

    for (final device in connectedDevices) {
      final deviceName = device.platformName.isNotEmpty
          ? device.platformName
          : 'Unknown Device';

      // Only return Forma devices
      if (deviceName.startsWith(BleConstants.formaDevicePrefix)) {
        final deviceId = device.remoteId.toString();

        deviceModels.add(BleDeviceModel(
          id: deviceId,
          name: deviceName,
          platformName: device.platformName,
          rssi: 0, // RSSI not available for connected devices
          isConnectable: true,
          isConnected: true,
          serviceUuids: [],
          lastSeen: DateTime.now(),
        ));
      }
    }

    return deviceModels;
  }

  @override
  Future<void> stopScan() async {
    await _scanner.stopScan();
  }

  void dispose() {
    _scanner.dispose();
    _connectionManager.dispose();
  }
}
