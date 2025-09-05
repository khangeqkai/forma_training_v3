import 'dart:io';
import '../../providers/device_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BlePermissionManager {
  final Ref _ref;

  BlePermissionManager(this._ref);

  Future<Map<String, bool>> checkInitialState() async {
    final scanUsecase = _ref.read(scanForDevicesUsecaseProvider);

    // Check Bluetooth enabled
    final bluetoothResult = await scanUsecase.checkBluetoothEnabled();
    final isBluetoothEnabled = bluetoothResult.fold(
      (failure) {
        return false;
      },
      (enabled) {
        return enabled;
      },
    );

    // Check location permission (Android requirement)
    final locationResult = await scanUsecase.checkLocationPermission();
    final hasLocationPermission = locationResult.fold(
      (failure) {
        return false;
      },
      (granted) {
        return granted;
      },
    );

    // Check Bluetooth permissions
    final bluetoothPermissionsResult =
        await scanUsecase.checkBluetoothPermissions();
    final hasBluetoothPermission = bluetoothPermissionsResult.fold(
      (failure) {
        return false;
      },
      (granted) {
        return granted;
      },
    );

    final result = {
      'isBluetoothEnabled': isBluetoothEnabled,
      'hasLocationPermission': hasLocationPermission,
      'hasBluetoothPermission': hasBluetoothPermission,
    };
    
    return result;
  }

  Future<bool> ensurePermissions() async {
    final scanUsecase = _ref.read(scanForDevicesUsecaseProvider);

    // Check and enable Bluetooth
    final bluetoothEnabled = await _ensureBluetooth(scanUsecase);
    if (!bluetoothEnabled) {
      return false;
    }

    // For iOS, use the proper sequential permission flow
    // For Android, use the original flow
    if (Platform.isIOS) {
      
      // Request location permission first (required for iOS BLE scanning)
      final locationPermissionGranted =
          await _ensureLocationPermission(scanUsecase);
      if (!locationPermissionGranted) {
        return false;
      }

      // Then request Bluetooth permissions
      final bluetoothPermissionGranted =
          await _ensureBluetoothPermission(scanUsecase);
      if (!bluetoothPermissionGranted) {
        return false;
      }
    } else {
      
      // Android flow
      final bluetoothPermissionGranted =
          await _ensureBluetoothPermission(scanUsecase);
      if (!bluetoothPermissionGranted) {
        return false;
      }

      final locationPermissionGranted =
          await _ensureLocationPermission(scanUsecase);
      if (!locationPermissionGranted) {
        return false;
      }
    }

    return true;
  }

  Future<bool> _ensureBluetooth(dynamic scanUsecase) async {
    final enableResult = await scanUsecase.enableBluetooth();
    final bluetoothEnabled = enableResult.fold(
      (failure) {
        return false;
      },
      (enabled) {
        return enabled;
      },
    );

    if (!bluetoothEnabled) {
      return false;
    }

    return true;
  }

  Future<bool> _ensureBluetoothPermission(dynamic scanUsecase) async {
    final permissionResult = await scanUsecase.requestBluetoothPermissions();
    final bluetoothPermissionGranted = permissionResult.fold(
      (failure) {
        return false;
      },
      (granted) {
        return granted;
      },
    );

    if (!bluetoothPermissionGranted) {
      return false;
    }

    return true;
  }

  Future<bool> _ensureLocationPermission(dynamic scanUsecase) async {
    final locationResult = await scanUsecase.requestLocationPermission();
    final locationPermissionGranted = locationResult.fold(
      (failure) {
        return false;
      },
      (granted) {
        return granted;
      },
    );

    if (!locationPermissionGranted) {
      return false;
    }

    return true;
  }

  // Remove the _updateControllerState method since we now return values directly
}
