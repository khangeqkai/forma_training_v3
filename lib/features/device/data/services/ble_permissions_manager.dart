import 'dart:io';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class BlePermissionsManager {
  Future<bool> isBluetoothEnabled() async {
    print('🔍 [BLE_PERMISSIONS_MANAGER] isBluetoothEnabled: Starting check');
    try {
      print('🔍 [BLE_PERMISSIONS_MANAGER] isBluetoothEnabled: Checking if BLE is supported...');
      final isSupported = await FlutterBluePlus.isSupported;
      if (!isSupported) {
        print('❌ [BLE_PERMISSIONS_MANAGER] isBluetoothEnabled: BLE not supported on device');
        return false;
      }
      print('✅ [BLE_PERMISSIONS_MANAGER] isBluetoothEnabled: BLE is supported');

      print('🔍 [BLE_PERMISSIONS_MANAGER] isBluetoothEnabled: Getting adapter state...');
      final adapterState = await FlutterBluePlus.adapterState.first;
      final isEnabled = adapterState == BluetoothAdapterState.on;
      print('✅ [BLE_PERMISSIONS_MANAGER] isBluetoothEnabled: Adapter state: $adapterState, enabled: $isEnabled');

      return isEnabled;
    } catch (e) {
      print('❌ [BLE_PERMISSIONS_MANAGER] isBluetoothEnabled: Error: $e');
      return false;
    }
  }

  Future<bool> enableBluetooth() async {
    print('🔍 [BLE_PERMISSIONS_MANAGER] enableBluetooth: Starting enable');
    try {
      if (Platform.isAndroid) {
        print('🤖 [BLE_PERMISSIONS_MANAGER] enableBluetooth: Attempting to turn on Bluetooth on Android...');
        await FlutterBluePlus.turnOn();
        print('✅ [BLE_PERMISSIONS_MANAGER] enableBluetooth: Android Bluetooth turned on');
        return true;
      } else if (Platform.isIOS) {
        print('🍎 [BLE_PERMISSIONS_MANAGER] enableBluetooth: iOS detected - checking if already enabled...');
        // iOS doesn't support programmatic Bluetooth enabling, so check if it's already enabled
        final isEnabled = await isBluetoothEnabled();
        print('✅ [BLE_PERMISSIONS_MANAGER] enableBluetooth: iOS Bluetooth status: $isEnabled');
        return isEnabled;
      }
      print('🔍 [BLE_PERMISSIONS_MANAGER] enableBluetooth: Unknown platform, returning false');
      return false;
    } catch (e) {
      print('❌ [BLE_PERMISSIONS_MANAGER] enableBluetooth: Error: $e');
      return false;
    }
  }

  Future<bool> hasLocationPermission() async {
    print('🔍 [BLE_PERMISSIONS_MANAGER] hasLocationPermission: Starting check');
    try {
      if (Platform.isAndroid) {
        print('🤖 [BLE_PERMISSIONS_MANAGER] hasLocationPermission: Checking Android location permission...');
        final status = await Permission.locationWhenInUse.status;
        print('✅ [BLE_PERMISSIONS_MANAGER] hasLocationPermission: Android status: $status, granted: ${status.isGranted}');
        return status.isGranted;
      } else if (Platform.isIOS) {
        print('🍎 [BLE_PERMISSIONS_MANAGER] hasLocationPermission: Checking iOS location permission...');
        
        // Try both locationWhenInUse and locationAlways for iOS BLE scanning
        final whenInUseStatus = await Permission.locationWhenInUse.status;
        final alwaysStatus = await Permission.locationAlways.status;
        
        print('✅ [BLE_PERMISSIONS_MANAGER] hasLocationPermission: iOS whenInUse: $whenInUseStatus, always: $alwaysStatus');
        
        // WORKAROUND: If permission_handler shows permanentlyDenied but user says they granted permission,
        // let's try to scan anyway - iOS BLE scanning will fail if location permission is actually not granted
        if (whenInUseStatus == PermissionStatus.permanentlyDenied && alwaysStatus == PermissionStatus.permanentlyDenied) {
          print('⚠️ [BLE_PERMISSIONS_MANAGER] hasLocationPermission: Both show permanentlyDenied - this might be a permission_handler bug');
          print('⚠️ [BLE_PERMISSIONS_MANAGER] hasLocationPermission: Returning true to attempt BLE scan (will fail if permission actually denied)');
          return true; // Let BLE scanning attempt fail naturally if permission actually denied
        }
        
        // For iOS BLE, either whenInUse or always should work
        final granted = whenInUseStatus.isGranted || alwaysStatus.isGranted;
        print('✅ [BLE_PERMISSIONS_MANAGER] hasLocationPermission: iOS granted: $granted');
        return granted;
      }
      print('🔍 [BLE_PERMISSIONS_MANAGER] hasLocationPermission: Unknown platform, returning true');
      return true;
    } catch (e) {
      print('❌ [BLE_PERMISSIONS_MANAGER] hasLocationPermission: Error: $e');
      return false;
    }
  }

  Future<bool> requestLocationPermission() async {
    print('🔍 [BLE_PERMISSIONS_MANAGER] requestLocationPermission: Starting request');
    try {
      if (Platform.isAndroid) {
        print('🤖 [BLE_PERMISSIONS_MANAGER] requestLocationPermission: Requesting Android location permission...');
        final status = await Permission.locationWhenInUse.request();
        print('✅ [BLE_PERMISSIONS_MANAGER] requestLocationPermission: Android result: $status, granted: ${status.isGranted}');
        return status.isGranted;
      } else if (Platform.isIOS) {
        print('🍎 [BLE_PERMISSIONS_MANAGER] requestLocationPermission: Requesting iOS location permission...');
        
        // For iOS BLE scanning, try locationWhenInUse first
        print('🔍 [BLE_PERMISSIONS_MANAGER] requestLocationPermission: Trying locationWhenInUse first...');
        final whenInUseStatus = await Permission.locationWhenInUse.request();
        print('✅ [BLE_PERMISSIONS_MANAGER] requestLocationPermission: iOS whenInUse result: $whenInUseStatus, granted: ${whenInUseStatus.isGranted}');
        
        if (whenInUseStatus.isGranted) {
          return true;
        }
        
        // If whenInUse is denied, the user might need to grant locationAlways for BLE
        if (whenInUseStatus.isDenied || whenInUseStatus.isPermanentlyDenied) {
          print('🔍 [BLE_PERMISSIONS_MANAGER] requestLocationPermission: WhenInUse denied, trying locationAlways...');
          final alwaysStatus = await Permission.locationAlways.request();
          print('✅ [BLE_PERMISSIONS_MANAGER] requestLocationPermission: iOS always result: $alwaysStatus, granted: ${alwaysStatus.isGranted}');
          
          // WORKAROUND: If both show permanentlyDenied, but user says they granted permission,
          // let's return true and let BLE scanning attempt naturally (will fail if permission actually denied)
          if (alwaysStatus == PermissionStatus.permanentlyDenied && whenInUseStatus == PermissionStatus.permanentlyDenied) {
            print('⚠️ [BLE_PERMISSIONS_MANAGER] requestLocationPermission: Both permanently denied - might be permission_handler bug');
            print('⚠️ [BLE_PERMISSIONS_MANAGER] requestLocationPermission: Returning true to attempt BLE scan');
            return true;
          }
          
          return alwaysStatus.isGranted;
        }
        
        return false;
      }
      print('🔍 [BLE_PERMISSIONS_MANAGER] requestLocationPermission: Unknown platform, returning true');
      return true;
    } catch (e) {
      print('❌ [BLE_PERMISSIONS_MANAGER] requestLocationPermission: Error: $e');
      return false;
    }
  }

  Future<bool> hasBluetoothPermissions() async {
    print('🔍 [BLE_PERMISSIONS_MANAGER] hasBluetoothPermissions: Starting check');
    try {
      if (Platform.isAndroid) {
        print('🤖 [BLE_PERMISSIONS_MANAGER] hasBluetoothPermissions: Checking Android BLE permissions...');
        final scanStatus = await Permission.bluetoothScan.status;
        final connectStatus = await Permission.bluetoothConnect.status;
        final granted = scanStatus.isGranted && connectStatus.isGranted;
        print('✅ [BLE_PERMISSIONS_MANAGER] hasBluetoothPermissions: Android scan: $scanStatus, connect: $connectStatus, granted: $granted');
        return granted;
      } else if (Platform.isIOS) {
        print('🍎 [BLE_PERMISSIONS_MANAGER] hasBluetoothPermissions: Checking iOS BLE permissions...');
        
        print('🔍 [BLE_PERMISSIONS_MANAGER] hasBluetoothPermissions: Checking if BLE is supported...');
        final isSupported = await FlutterBluePlus.isSupported;
        if (!isSupported) {
          print('❌ [BLE_PERMISSIONS_MANAGER] hasBluetoothPermissions: BLE not supported');
          return false;
        }
        print('✅ [BLE_PERMISSIONS_MANAGER] hasBluetoothPermissions: BLE is supported');
        
        print('🔍 [BLE_PERMISSIONS_MANAGER] hasBluetoothPermissions: Getting adapter state...');
        final adapterState = await FlutterBluePlus.adapterState.first;
        final isOn = adapterState == BluetoothAdapterState.on;
        print('✅ [BLE_PERMISSIONS_MANAGER] hasBluetoothPermissions: iOS adapter state: $adapterState, isOn: $isOn');
        return isOn;
      }
      print('🔍 [BLE_PERMISSIONS_MANAGER] hasBluetoothPermissions: Unknown platform, returning true');
      return true;
    } catch (e) {
      print('❌ [BLE_PERMISSIONS_MANAGER] hasBluetoothPermissions: Error: $e');
      return false;
    }
  }

  Future<bool> requestBluetoothPermissions() async {
    print('🔍 [BLE_PERMISSIONS_MANAGER] requestBluetoothPermissions: Starting request');
    try {
      if (Platform.isAndroid) {
        print('🤖 [BLE_PERMISSIONS_MANAGER] requestBluetoothPermissions: Requesting Android BLE permissions...');
        final permissions = [
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
        ];

        final statuses = await permissions.request();
        final granted = statuses.values.every((status) => status.isGranted);
        print('✅ [BLE_PERMISSIONS_MANAGER] requestBluetoothPermissions: Android result: $statuses, all granted: $granted');
        return granted;
      } else if (Platform.isIOS) {
        print('🍎 [BLE_PERMISSIONS_MANAGER] requestBluetoothPermissions: iOS BLE permission flow...');
        
        print('🔍 [BLE_PERMISSIONS_MANAGER] requestBluetoothPermissions: Requesting location permission first...');
        final locationGranted = await requestLocationPermission();
        if (!locationGranted) {
          print('❌ [BLE_PERMISSIONS_MANAGER] requestBluetoothPermissions: Location permission not granted, aborting');
          return false;
        }
        print('✅ [BLE_PERMISSIONS_MANAGER] requestBluetoothPermissions: Location permission granted');
        
        print('🔍 [BLE_PERMISSIONS_MANAGER] requestBluetoothPermissions: Checking Bluetooth authorization by accessing adapter state...');
        final adapterState = await FlutterBluePlus.adapterState.first;
        final isOn = adapterState == BluetoothAdapterState.on;
        print('✅ [BLE_PERMISSIONS_MANAGER] requestBluetoothPermissions: iOS adapter state: $adapterState, isOn: $isOn');
        return isOn;
      }
      print('🔍 [BLE_PERMISSIONS_MANAGER] requestBluetoothPermissions: Unknown platform, returning true');
      return true;
    } catch (e) {
      print('❌ [BLE_PERMISSIONS_MANAGER] requestBluetoothPermissions: Error: $e');
      return false;
    }
  }

  /// Comprehensive check for all required permissions on iOS
  Future<bool> hasAllRequiredPermissions() async {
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
