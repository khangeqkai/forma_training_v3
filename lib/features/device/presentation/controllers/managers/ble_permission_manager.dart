import 'dart:io';
import '../../providers/device_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BlePermissionManager {
  final Ref _ref;

  BlePermissionManager(this._ref);

  Future<Map<String, bool>> checkInitialState() async {
    print('🔍 [BLE_PERMISSION_MANAGER] Starting checkInitialState()');
    final scanUsecase = _ref.read(scanForDevicesUsecaseProvider);

    // Check Bluetooth enabled
    print('🔍 [BLE_PERMISSION_MANAGER] Checking Bluetooth enabled...');
    final bluetoothResult = await scanUsecase.checkBluetoothEnabled();
    final isBluetoothEnabled = bluetoothResult.fold(
      (failure) {
        print('❌ [BLE_PERMISSION_MANAGER] Bluetooth check failed: $failure');
        return false;
      },
      (enabled) {
        print('✅ [BLE_PERMISSION_MANAGER] Bluetooth enabled: $enabled');
        return enabled;
      },
    );

    // Check location permission (Android requirement)
    print('🔍 [BLE_PERMISSION_MANAGER] Checking location permission...');
    final locationResult = await scanUsecase.checkLocationPermission();
    final hasLocationPermission = locationResult.fold(
      (failure) {
        print('❌ [BLE_PERMISSION_MANAGER] Location permission check failed: $failure');
        return false;
      },
      (granted) {
        print('✅ [BLE_PERMISSION_MANAGER] Location permission granted: $granted');
        return granted;
      },
    );

    // Check Bluetooth permissions
    print('🔍 [BLE_PERMISSION_MANAGER] Checking Bluetooth permissions...');
    final bluetoothPermissionsResult =
        await scanUsecase.checkBluetoothPermissions();
    final hasBluetoothPermission = bluetoothPermissionsResult.fold(
      (failure) {
        print('❌ [BLE_PERMISSION_MANAGER] Bluetooth permissions check failed: $failure');
        return false;
      },
      (granted) {
        print('✅ [BLE_PERMISSION_MANAGER] Bluetooth permissions granted: $granted');
        return granted;
      },
    );

    final result = {
      'isBluetoothEnabled': isBluetoothEnabled,
      'hasLocationPermission': hasLocationPermission,
      'hasBluetoothPermission': hasBluetoothPermission,
    };
    
    print('🔍 [BLE_PERMISSION_MANAGER] checkInitialState result: $result');
    return result;
  }

  Future<bool> ensurePermissions() async {
    print('🔍 [BLE_PERMISSION_MANAGER] Starting ensurePermissions()');
    final scanUsecase = _ref.read(scanForDevicesUsecaseProvider);

    // Check and enable Bluetooth
    print('🔍 [BLE_PERMISSION_MANAGER] Ensuring Bluetooth...');
    final bluetoothEnabled = await _ensureBluetooth(scanUsecase);
    if (!bluetoothEnabled) {
      print('❌ [BLE_PERMISSION_MANAGER] Bluetooth not enabled, aborting');
      return false;
    }
    print('✅ [BLE_PERMISSION_MANAGER] Bluetooth enabled successfully');

    // For iOS, use the proper sequential permission flow
    // For Android, use the original flow
    if (Platform.isIOS) {
      print('🍎 [BLE_PERMISSION_MANAGER] Using iOS permission flow');
      
      // Request location permission first (required for iOS BLE scanning)
      print('🔍 [BLE_PERMISSION_MANAGER] Ensuring location permission...');
      final locationPermissionGranted =
          await _ensureLocationPermission(scanUsecase);
      if (!locationPermissionGranted) {
        print('❌ [BLE_PERMISSION_MANAGER] Location permission not granted, aborting');
        return false;
      }
      print('✅ [BLE_PERMISSION_MANAGER] Location permission granted successfully');

      // Then request Bluetooth permissions
      print('🔍 [BLE_PERMISSION_MANAGER] Ensuring Bluetooth permissions...');
      final bluetoothPermissionGranted =
          await _ensureBluetoothPermission(scanUsecase);
      if (!bluetoothPermissionGranted) {
        print('❌ [BLE_PERMISSION_MANAGER] Bluetooth permissions not granted, aborting');
        return false;
      }
      print('✅ [BLE_PERMISSION_MANAGER] Bluetooth permissions granted successfully');
    } else {
      print('🤖 [BLE_PERMISSION_MANAGER] Using Android permission flow');
      
      // Android flow
      final bluetoothPermissionGranted =
          await _ensureBluetoothPermission(scanUsecase);
      if (!bluetoothPermissionGranted) {
        print('❌ [BLE_PERMISSION_MANAGER] Bluetooth permissions not granted, aborting');
        return false;
      }
      print('✅ [BLE_PERMISSION_MANAGER] Bluetooth permissions granted successfully');

      final locationPermissionGranted =
          await _ensureLocationPermission(scanUsecase);
      if (!locationPermissionGranted) {
        print('❌ [BLE_PERMISSION_MANAGER] Location permission not granted, aborting');
        return false;
      }
      print('✅ [BLE_PERMISSION_MANAGER] Location permission granted successfully');
    }

    print('✅ [BLE_PERMISSION_MANAGER] All permissions ensured successfully');
    return true;
  }

  Future<bool> _ensureBluetooth(dynamic scanUsecase) async {
    print('🔍 [BLE_PERMISSION_MANAGER] _ensureBluetooth: Calling enableBluetooth...');
    final enableResult = await scanUsecase.enableBluetooth();
    final bluetoothEnabled = enableResult.fold(
      (failure) {
        print('❌ [BLE_PERMISSION_MANAGER] _ensureBluetooth: Enable failed: $failure');
        return false;
      },
      (enabled) {
        print('✅ [BLE_PERMISSION_MANAGER] _ensureBluetooth: Enable result: $enabled');
        return enabled;
      },
    );

    if (!bluetoothEnabled) {
      print('❌ [BLE_PERMISSION_MANAGER] _ensureBluetooth: Bluetooth not enabled');
      return false;
    }

    print('✅ [BLE_PERMISSION_MANAGER] _ensureBluetooth: Success');
    return true;
  }

  Future<bool> _ensureBluetoothPermission(dynamic scanUsecase) async {
    print('🔍 [BLE_PERMISSION_MANAGER] _ensureBluetoothPermission: Calling requestBluetoothPermissions...');
    final permissionResult = await scanUsecase.requestBluetoothPermissions();
    final bluetoothPermissionGranted = permissionResult.fold(
      (failure) {
        print('❌ [BLE_PERMISSION_MANAGER] _ensureBluetoothPermission: Request failed: $failure');
        return false;
      },
      (granted) {
        print('✅ [BLE_PERMISSION_MANAGER] _ensureBluetoothPermission: Request result: $granted');
        return granted;
      },
    );

    if (!bluetoothPermissionGranted) {
      print('❌ [BLE_PERMISSION_MANAGER] _ensureBluetoothPermission: Permission not granted');
      return false;
    }

    print('✅ [BLE_PERMISSION_MANAGER] _ensureBluetoothPermission: Success');
    return true;
  }

  Future<bool> _ensureLocationPermission(dynamic scanUsecase) async {
    print('🔍 [BLE_PERMISSION_MANAGER] _ensureLocationPermission: Calling requestLocationPermission...');
    final locationResult = await scanUsecase.requestLocationPermission();
    final locationPermissionGranted = locationResult.fold(
      (failure) {
        print('❌ [BLE_PERMISSION_MANAGER] _ensureLocationPermission: Request failed: $failure');
        return false;
      },
      (granted) {
        print('✅ [BLE_PERMISSION_MANAGER] _ensureLocationPermission: Request result: $granted');
        return granted;
      },
    );

    if (!locationPermissionGranted) {
      print('❌ [BLE_PERMISSION_MANAGER] _ensureLocationPermission: Permission not granted');
      return false;
    }

    print('✅ [BLE_PERMISSION_MANAGER] _ensureLocationPermission: Success');
    return true;
  }

  // Remove the _updateControllerState method since we now return values directly
}
