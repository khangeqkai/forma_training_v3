import 'package:freezed_annotation/freezed_annotation.dart';
import 'ble_device_entity.dart';
import 'authentication_state_entity.dart';
import 'authentication_session_entity.dart';

part 'device_connection_state.freezed.dart';

@freezed
class DeviceConnectionState with _$DeviceConnectionState {
  const factory DeviceConnectionState({
    @Default(false) bool isLoading,
    @Default(false) bool isBluetoothEnabled,
    @Default(false) bool hasLocationPermission,
    @Default(false) bool hasBluetoothPermission,
    @Default(BleConnectionStep.disconnected) BleConnectionStep connectionStep,
    @Default(BleScanState.idle) BleScanState scanState,
    @Default([]) List<BleDeviceEntity> discoveredDevices,
    @Default([]) List<BleDeviceEntity> connectedDevices,
    BleDeviceEntity? selectedDevice,
    BleDeviceEntity? connectingDevice,
    String? error,
    @Default(0) int scanTimeoutSeconds,
    @Default(false) bool isScanning,
    @Default(0) int connectionAttempts,
    DateTime? lastScanTime,
    DateTime? lastConnectionTime,
    // Authentication state tracking
    @Default(false) bool isAuthenticating,
    @Default(false) bool isAuthenticated,
    AuthenticationStateEntity? authenticationState,
    AuthenticationSessionEntity? authenticationSession,
    @Default(0) int authenticationProgress,
    String? authenticationError,
    DateTime? lastAuthenticationTime,
  }) = _DeviceConnectionState;
}