import '../../../../../core/services/logger_service.dart';
import '../../providers/device_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BlePermissionManager {
  final Ref _ref;
  
  BlePermissionManager(this._ref);

  Future<Map<String, bool>> checkInitialState() async {
    LoggerService.info('BlePermissionManager: Checking initial Bluetooth and permissions state');
    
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

    LoggerService.info('BlePermissionManager: Initial state - BT: $isBluetoothEnabled, Location: $hasLocationPermission, BT Perms: $hasBluetoothPermission');
    
    return {
      'isBluetoothEnabled': isBluetoothEnabled,
      'hasLocationPermission': hasLocationPermission,
      'hasBluetoothPermission': hasBluetoothPermission,
    };
  }

  Future<bool> ensurePermissions() async {
    LoggerService.info('BlePermissionManager: Ensuring all required permissions');
    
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

    LoggerService.info('BlePermissionManager: All permissions ready');
    return true;
  }

  Future<bool> _ensureBluetooth(dynamic scanUsecase) async {
    final enableResult = await scanUsecase.enableBluetooth();
    final bluetoothEnabled = enableResult.fold(
      (failure) => false,
      (enabled) => enabled,
    );
    
    if (!bluetoothEnabled) {
      LoggerService.warning('BlePermissionManager: Failed to enable Bluetooth');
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
      LoggerService.warning('BlePermissionManager: Bluetooth permissions not granted');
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
      LoggerService.warning('BlePermissionManager: Location permission not granted');
      return false;
    }
    
    // State will be updated by the controller
    return true;
  }

  // Remove the _updateControllerState method since we now return values directly
}