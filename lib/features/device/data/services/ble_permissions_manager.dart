import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../datasources/web_bluetooth/web_bluetooth_bridge.dart';

/// On web there are no app-level Bluetooth or location permissions: the
/// browser asks the user through its own device picker. The only requirement
/// is that the browser has Web Bluetooth at all, and its absence is thrown as
/// a [DeviceFailure] telling the user which browser to use.
class BlePermissionsManager {
  bool _requireWebBluetooth() {
    if (!WebBluetoothBridge.isApiAvailable) {
      throw webBluetoothUnsupportedFailure();
    }
    return true;
  }

  Future<bool> isBluetoothEnabled() async {
    if (kIsWeb) return _requireWebBluetooth();

    try {
      final isSupported = await FlutterBluePlus.isSupported;
      if (!isSupported) {
        return false;
      }

      final adapterState = await FlutterBluePlus.adapterState.first;
      final isEnabled = adapterState == BluetoothAdapterState.on;

      return isEnabled;
    } catch (e) {
      return false;
    }
  }

  Future<bool> enableBluetooth() async {
    if (kIsWeb) return _requireWebBluetooth();

    try {
      if (Platform.isAndroid) {
        await FlutterBluePlus.turnOn();
        return true;
      } else if (Platform.isIOS) {
        // iOS doesn't support programmatic Bluetooth enabling, so check if it's already enabled
        final isEnabled = await isBluetoothEnabled();
        return isEnabled;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> hasLocationPermission() async {
    if (kIsWeb) return _requireWebBluetooth();

    try {
      if (Platform.isAndroid) {
        final status = await Permission.locationWhenInUse.status;
        return status.isGranted;
      } else if (Platform.isIOS) {
        
        // Try both locationWhenInUse and locationAlways for iOS BLE scanning
        final whenInUseStatus = await Permission.locationWhenInUse.status;
        final alwaysStatus = await Permission.locationAlways.status;
        
        
        // WORKAROUND: If permission_handler shows permanentlyDenied but user says they granted permission,
        // let's try to scan anyway - iOS BLE scanning will fail if location permission is actually not granted
        if (whenInUseStatus == PermissionStatus.permanentlyDenied && alwaysStatus == PermissionStatus.permanentlyDenied) {
          return true; // Let BLE scanning attempt fail naturally if permission actually denied
        }
        
        // For iOS BLE, either whenInUse or always should work
        final granted = whenInUseStatus.isGranted || alwaysStatus.isGranted;
        return granted;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> requestLocationPermission() async {
    if (kIsWeb) return _requireWebBluetooth();

    try {
      if (Platform.isAndroid) {
        final status = await Permission.locationWhenInUse.request();
        return status.isGranted;
      } else if (Platform.isIOS) {
        
        // For iOS BLE scanning, try locationWhenInUse first
        final whenInUseStatus = await Permission.locationWhenInUse.request();
        
        if (whenInUseStatus.isGranted) {
          return true;
        }
        
        // If whenInUse is denied, the user might need to grant locationAlways for BLE
        if (whenInUseStatus.isDenied || whenInUseStatus.isPermanentlyDenied) {
          final alwaysStatus = await Permission.locationAlways.request();
          
          // WORKAROUND: If both show permanentlyDenied, but user says they granted permission,
          // let's return true and let BLE scanning attempt naturally (will fail if permission actually denied)
          if (alwaysStatus == PermissionStatus.permanentlyDenied && whenInUseStatus == PermissionStatus.permanentlyDenied) {
            return true;
          }
          
          return alwaysStatus.isGranted;
        }
        
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> hasBluetoothPermissions() async {
    if (kIsWeb) return _requireWebBluetooth();

    try {
      if (Platform.isAndroid) {
        final scanStatus = await Permission.bluetoothScan.status;
        final connectStatus = await Permission.bluetoothConnect.status;
        final granted = scanStatus.isGranted && connectStatus.isGranted;
        return granted;
      } else if (Platform.isIOS) {
        
        final isSupported = await FlutterBluePlus.isSupported;
        if (!isSupported) {
          return false;
        }
        
        final adapterState = await FlutterBluePlus.adapterState.first;
        final isOn = adapterState == BluetoothAdapterState.on;
        return isOn;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> requestBluetoothPermissions() async {
    if (kIsWeb) return _requireWebBluetooth();

    try {
      if (Platform.isAndroid) {
        final permissions = [
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
        ];

        final statuses = await permissions.request();
        final granted = statuses.values.every((status) => status.isGranted);
        return granted;
      } else if (Platform.isIOS) {
        
        final locationGranted = await requestLocationPermission();
        if (!locationGranted) {
          return false;
        }
        
        final adapterState = await FlutterBluePlus.adapterState.first;
        final isOn = adapterState == BluetoothAdapterState.on;
        return isOn;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Comprehensive check for all required permissions on iOS
  Future<bool> hasAllRequiredPermissions() async {
    if (kIsWeb) return _requireWebBluetooth();

    try {
      if (Platform.isIOS) {
        // Check location permission
        final hasLocation = await hasLocationPermission();
        if (!hasLocation) return false;
        
        // Check Bluetooth authorization
        final hasBluetooth = await hasBluetoothPermissions();
        if (!hasBluetooth) return false;
        
        return true;
      } else if (Platform.isAndroid) {
        final hasLocation = await hasLocationPermission();
        final hasBluetooth = await hasBluetoothPermissions();
        return hasLocation && hasBluetooth;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Request all required permissions on iOS
  Future<bool> requestAllRequiredPermissions() async {
    if (kIsWeb) return _requireWebBluetooth();

    try {
      if (Platform.isIOS) {
        // First request location permission
        final locationGranted = await requestLocationPermission();
        if (!locationGranted) return false;
        
        // Then request Bluetooth permissions
        final bluetoothGranted = await requestBluetoothPermissions();
        return bluetoothGranted;
      } else if (Platform.isAndroid) {
        final locationGranted = await requestLocationPermission();
        final bluetoothGranted = await requestBluetoothPermissions();
        return locationGranted && bluetoothGranted;
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}
