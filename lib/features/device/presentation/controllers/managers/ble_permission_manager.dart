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
      (failure) => false,
      (enabled) => enabled,
    );

    // Check location permission (Android requirement)
    final locationResult = await scanUsecase.checkLocationPermission();
    final hasLocationPermission = locationResult.fold(
      (failure) => false,
      (granted) => granted,
    );

    // Check Bluetooth permissions
    final bluetoothPermissionsResult = await scanUsecase.checkBluetoothPermissions();
    final hasBluetoothPermission = bluetoothPermissionsResult.fold(
      (failure) => false,
      (granted) => granted,
    );
    
    return {
      'isBluetoothEnabled': isBluetoothEnabled,
      'hasLocationPermission': hasLocationPermission,
      'hasBluetoothPermission': hasBluetoothPermission,
    };
  }

  Future<bool> ensurePermissions() async {
    final scanUsecase = _ref.read(scanForDevicesUsecaseProvider);
    
    // Check and enable Bluetooth
    final bluetoothEnabled = await _ensureBluetooth(scanUsecase);
    if (!bluetoothEnabled) return false;
    
    // Request Bluetooth permissions
    final bluetoothPermissionGranted = await _ensureBluetoothPermission(scanUsecase);
    if (!bluetoothPermissionGranted) return false;
    
    // Request location permission (Android requirement)
    final locationPermissionGranted = await _ensureLocationPermission(scanUsecase);
    if (!locationPermissionGranted) return false;

    return true;
  }

  Future<bool> _ensureBluetooth(dynamic scanUsecase) async {
    final enableResult = await scanUsecase.enableBluetooth();
    final bluetoothEnabled = enableResult.fold(
      (failure) => false,
      (enabled) => enabled,
    );
    
    if (!bluetoothEnabled) {
      return false;
    }
    
    // State will be updated by the controller
    return true;
  }

  Future<bool> _ensureBluetoothPermission(dynamic scanUsecase) async {
    final permissionResult = await scanUsecase.requestBluetoothPermissions();
    final bluetoothPermissionGranted = permissionResult.fold(
      (failure) => false,
      (granted) => granted,
    );
    
    if (!bluetoothPermissionGranted) {
      return false;
    }
    
    // State will be updated by the controller
    return true;
  }

  Future<bool> _ensureLocationPermission(dynamic scanUsecase) async {
    final locationResult = await scanUsecase.requestLocationPermission();
    final locationPermissionGranted = locationResult.fold(
      (failure) => false,
      (granted) => granted,
    );
    
    if (!locationPermissionGranted) {
      return false;
    }
    
    // State will be updated by the controller
    return true;
  }

  // Remove the _updateControllerState method since we now return values directly
}