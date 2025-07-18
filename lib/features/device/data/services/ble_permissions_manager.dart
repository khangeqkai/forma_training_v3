import 'dart:io';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/services/logger_service.dart';

class BlePermissionsManager {
  Future<bool> isBluetoothEnabled() async {
    try {
      final isSupported = await FlutterBluePlus.isSupported;
      if (!isSupported) {
        LoggerService.warning('BlePermissionsManager: Bluetooth not supported on this device');
        return false;
      }

      final adapterState = await FlutterBluePlus.adapterState.first;
      final isEnabled = adapterState == BluetoothAdapterState.on;
      
      LoggerService.info('BlePermissionsManager: Bluetooth enabled: $isEnabled');
      return isEnabled;
      
    } catch (e) {
      LoggerService.error('BlePermissionsManager: Error checking Bluetooth state - $e');
      return false;
    }
  }

  Future<bool> enableBluetooth() async {
    try {
      if (Platform.isAndroid) {
        await FlutterBluePlus.turnOn();
        return true;
      }
      return false; // iOS doesn't support programmatic Bluetooth enabling
    } catch (e) {
      LoggerService.error('BlePermissionsManager: Error enabling Bluetooth - $e');
      return false;
    }
  }

  Future<bool> hasLocationPermission() async {
    try {
      if (Platform.isAndroid) {
        final status = await Permission.locationWhenInUse.status;
        return status.isGranted;
      }
      return true; // iOS doesn't require location permission for BLE scanning
    } catch (e) {
      LoggerService.error('BlePermissionsManager: Error checking location permission - $e');
      return false;
    }
  }

  Future<bool> requestLocationPermission() async {
    try {
      if (Platform.isAndroid) {
        final status = await Permission.locationWhenInUse.request();
        return status.isGranted;
      }
      return true;
    } catch (e) {
      LoggerService.error('BlePermissionsManager: Error requesting location permission - $e');
      return false;
    }
  }

  Future<bool> hasBluetoothPermissions() async {
    try {
      if (Platform.isAndroid) {
        final scanStatus = await Permission.bluetoothScan.status;
        final connectStatus = await Permission.bluetoothConnect.status;
        return scanStatus.isGranted && connectStatus.isGranted;
      }
      return true; // iOS doesn't require explicit Bluetooth permissions
    } catch (e) {
      LoggerService.error('BlePermissionsManager: Error checking Bluetooth permissions - $e');
      return false;
    }
  }

  Future<bool> requestBluetoothPermissions() async {
    try {
      if (Platform.isAndroid) {
        final permissions = [
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
        ];
        
        final statuses = await permissions.request();
        return statuses.values.every((status) => status.isGranted);
      }
      return true;
    } catch (e) {
      LoggerService.error('BlePermissionsManager: Error requesting Bluetooth permissions - $e');
      return false;
    }
  }
}