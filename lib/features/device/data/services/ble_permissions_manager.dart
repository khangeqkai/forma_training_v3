import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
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

  /// Last Android SDK level that needs location to scan. From Android 12
  /// (SDK 31) BLUETOOTH_SCAN is declared neverForLocation; iOS never needs it.
  static const int lastAndroidSdkNeedingLocation = 30;

  /// Whether a BLE scan needs the location permission on this platform.
  @visibleForTesting
  static bool locationRequired({required bool isAndroid, int? androidSdkInt}) {
    if (!isAndroid) return false;
    if (androidSdkInt == null) {
      throw StateError('Android SDK level unknown');
    }
    return androidSdkInt <= lastAndroidSdkNeedingLocation;
  }

  Future<bool> _scanNeedsLocation() async {
    if (!Platform.isAndroid) return false;
    final info = await DeviceInfoPlugin().androidInfo;
    return locationRequired(
        isAndroid: true, androidSdkInt: info.version.sdkInt);
  }

  /// True when location is granted, or when scanning does not need it here.
  Future<bool> hasLocationPermission() async {
    if (kIsWeb) return _requireWebBluetooth();

    try {
      if (!await _scanNeedsLocation()) return true;
      final status = await Permission.locationWhenInUse.status;
      return status.isGranted;
    } catch (e) {
      return false;
    }
  }

  Future<bool> requestLocationPermission() async {
    if (kIsWeb) return _requireWebBluetooth();

    try {
      if (!await _scanNeedsLocation()) return true;
      final status = await Permission.locationWhenInUse.request();
      return status.isGranted;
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
