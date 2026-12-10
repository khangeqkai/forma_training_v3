import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/device_connection_state.dart';
import '../../domain/entities/ble_device_entity.dart';
import '../../domain/usecases/filter_and_sort_devices_usecase.dart';
import '../../core/ble_constants.dart';
import 'managers/ble_permission_manager.dart';
import 'managers/ble_device_scan_manager.dart';
import 'managers/ble_device_connection_manager.dart';
import 'managers/ble_connection_monitoring_manager.dart';
import 'managers/ble_error_handler.dart';
import 'managers/ble_connection_retry_manager.dart';
import 'managers/ble_operation_executor.dart';
import '../providers/ble_testing_providers.dart';

part 'device_controller.g.dart';

@Riverpod(keepAlive: true)
class DeviceController extends _$DeviceController {
  late final BlePermissionManager _permissionManager;
  late final BleDeviceScanManager _scanManager;
  late final BleDeviceConnectionManager _connectionManager;
  late final BleConnectionMonitoringManager _monitoringManager;
  late final BleConnectionRetryManager _retryManager;
  late final BleOperationExecutor _operationExecutor;

  /// Bumped when a connect is abandoned (the user disconnects meanwhile). A
  /// connect that ends under an older number is stale: its result is not
  /// reported, and a link it made is dropped again.
  int _connectEpoch = 0;

  @override
  DeviceConnectionState build() {
    // Set up disposal to prevent memory leaks
    ref.onDispose(() {
      dispose();
    });

    _initializeManagers();
    _initializeController();
    return const DeviceConnectionState();
  }

  void _initializeManagers() {
    _permissionManager = BlePermissionManager(ref);
    _scanManager = BleDeviceScanManager(ref);
    _connectionManager = BleDeviceConnectionManager(ref);
    _monitoringManager = BleConnectionMonitoringManager(ref);
    _retryManager = BleConnectionRetryManager();
    _operationExecutor = BleOperationExecutor();
  }

  void _initializeController() {
    _checkInitialState();
  }

  Future<void> _checkInitialState() async {
    try {
      final permissions = await _permissionManager.checkInitialState();

      state = state.copyWith(
        isBluetoothEnabled: permissions['isBluetoothEnabled'] ?? false,
        hasLocationPermission: permissions['hasLocationPermission'] ?? false,
        hasBluetoothPermission: permissions['hasBluetoothPermission'] ?? false,
      );
    } catch (error) {
      // Silently handle error
    }
  }

  Future<void> startScan({Duration? timeout}) async {
    if (state.isScanning) {
      return;
    }

    // Show the scan as running at once: the permission prompts below can take
    // a while and the dialog must not fall back to its idle or result view.
    state = state.copyWith(
      isScanning: true,
      scanState: BleScanState.scanning,
      error: null,
    );

    try {
      // No timeout around this call: it awaits permission prompts and the
      // Bluetooth turn-on, which take as long as the user takes. The scan
      // itself is timed (and stopped) by the scan manager once it starts.
      await _performScan(timeout);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        isScanning: false,
        scanState: BleScanState.error,
        error: BleErrorHandler.getErrorMessage(error),
      );
    }
  }

  Future<void> _performScan(Duration? timeout) async {
    // Check and request permissions first
    final missing = await _permissionManager.ensurePermissions();
    if (missing != null) {
      state = state.copyWith(
        isLoading: false,
        isScanning: false,
        scanState: missing == MissingBlePermission.bluetoothOff
            ? BleScanState.error
            : BleScanState.permissionDenied,
        error: _missingPermissionMessage(missing),
      );
      return;
    }

    // Scanning: only the scan fields change; connected devices stay
    state = state.copyWith(
      isLoading: true,
      error: null,
      scanState: BleScanState.scanning,
      isScanning: true,
      discoveredDevices: [],
      lastScanTime: DateTime.now(),
    );

    await _scanManager.startScan(
      timeout: timeout,
      onDevicesFound: (devices) {
        // An empty list is real: the last device in range switched off
        state = state.copyWith(
          discoveredDevices: devices,
          scanState:
              devices.isNotEmpty ? BleScanState.found : BleScanState.scanning,
          isLoading: false,
        );
      },
      onError: (error) {
        state = state.copyWith(
          isLoading: false,
          isScanning: false,
          scanState: BleScanState.error,
          error: BleErrorHandler.getErrorMessage(error),
        );
      },
      onScanComplete: () {
        state = state.copyWith(
          isLoading: false,
          isScanning: false,
          scanState: state.discoveredDevices.isNotEmpty
              ? BleScanState.found
              : (kIsWeb ? BleScanState.idle : BleScanState.noResults),
        );
      },
    );
  }

  String _missingPermissionMessage(MissingBlePermission missing) {
    switch (missing) {
      case MissingBlePermission.bluetoothOff:
        return AppStrings.bluetoothTurnedOff;
      case MissingBlePermission.bluetooth:
        return Platform.isIOS
            ? AppStrings.bluetoothPermissionMissingIos
            : AppStrings.bluetoothPermissionMissingAndroid;
      case MissingBlePermission.location:
        return AppStrings.locationPermissionMissing;
    }
  }

  /// Native only: whether the next scan will raise OS permission prompts.
  Future<bool> needsOsPermissionPrompt() =>
      _permissionManager.needsOsPermissionPrompt();

  Future<void> openPermissionSettings() async {
    try {
      await _permissionManager.openSystemSettings();
    } catch (error) {
      state = state.copyWith(error: BleErrorHandler.getErrorMessage(error));
    }
  }

  Future<void> stopScan() async {
    try {
      await _scanManager.stopScan();

      state = state.copyWith(
        isLoading: false,
        isScanning: false,
        scanState: state.discoveredDevices.isNotEmpty
            ? BleScanState.found
            : (state.scanState == BleScanState.noResults
                ? BleScanState.noResults // timeout already reported "nothing found"
                : BleScanState.idle),
      );
    } catch (error) {
      state = state.copyWith(
        error: BleErrorHandler.getErrorMessage(error),
      );
    }
  }

  /// A connect the user (or a training session) asked for. It replaces any
  /// retry still scheduled and starts a fresh attempt count.
  Future<void> connectToDevice(BleDeviceEntity device) async {
    if (state.connectionStep == BleConnectionStep.connecting) {
      return;
    }
    _retryManager.cancelRetry();
    state = state.copyWith(connectionAttempts: 0);
    await _connectAttempt(device);
  }

  /// One attempt; a retryable failure schedules the next one.
  Future<void> _connectAttempt(BleDeviceEntity device) async {
    if (state.connectionStep == BleConnectionStep.connecting) {
      return;
    }

    state = state.copyWith(
      isLoading: true,
      error: null,
      connectionStep: BleConnectionStep.connecting,
      connectingDevice: device,
      selectedDevice: device,
      connectionAttempts: state.connectionAttempts + 1,
      lastConnectionTime: DateTime.now(),
    );

    // No timer of our own: the connect itself times out (after
    // BleConstants.connectionTimeout) and reports one outcome here. A second
    // timer would report failure while the connect is still running.
    await _performConnection(device, _connectEpoch);
  }

  Future<void> _performConnection(BleDeviceEntity device, int epoch) async {
    await _connectionManager.connectToDevice(
      device: device,
      onError: (failure) {
        if (epoch != _connectEpoch) return;
        // A temporary failure is retried, up to the attempt limit
        if (BleErrorHandler.shouldRetryConnection(failure) &&
            _retryManager.shouldRetryConnection(
              failure: failure,
              connectionAttempts: state.connectionAttempts,
            )) {
          // Not "connecting" while waiting, so the retry can start
          state = state.copyWith(
            connectionStep: BleConnectionStep.disconnected,
            error: BleErrorHandler.getErrorMessage(failure),
          );
          _retryManager.scheduleConnectionRetry(
            device: device,
            connectionAttempts: state.connectionAttempts,
            onRetry: _connectAttempt,
          );
        } else {
          state = state.copyWith(
            isLoading: false,
            connectionStep: BleConnectionStep.error,
            connectingDevice: null,
            connectionAttempts: 0,
            error: BleErrorHandler.getErrorMessage(failure),
          );
        }
      },
      onSuccess: (device) {
        if (epoch != _connectEpoch) {
          // The user disconnected while this was connecting
          unawaited(_connectionManager.disconnectDevice(
            device: device,
            onError: (_) {},
            onSuccess: (_) {},
          ));
          return;
        }
        // Start monitoring connection state FIRST
        _monitoringManager.startConnectionMonitoring(
          deviceId: device.id,
          onDeviceUpdated: _handleDeviceConnectionUpdate,
          onError: (error) {
            // Silently handle error
          },
        );

        // Update connected devices list
        final updatedConnectedDevices =
            List<BleDeviceEntity>.from(state.connectedDevices);
        if (!updatedConnectedDevices.any((d) => d.id == device.id)) {
          updatedConnectedDevices.add(device.copyWith(isConnected: true));
        }

        state = state.copyWith(
          isLoading: false,
          connectionStep: BleConnectionStep.connected,
          connectingDevice: null,
          connectedDevices: updatedConnectedDevices,
          discoveredDevices: [], // Clear discovered devices after successful connection
          isScanning: false, // Stop scanning after successful connection
          error: null,
          connectionAttempts: 0, // Reset attempts on successful connection
        );

        // Initialize BLE testing session and read battery level after successful connection
        Future.delayed(const Duration(milliseconds: 500), () async {
          await _initializeBleSessionAndReadBattery(device);
        });
      },
    );
  }

  /// Disconnects [device]. Returns null on success, otherwise the failure
  /// message (also kept in the state's `error`).
  Future<String?> disconnectDevice(BleDeviceEntity device) async {
    String? failureMessage;
    // A retry scheduled for the device would connect it again
    _retryManager.cancelRetry();
    _connectEpoch++;
    state = state.copyWith(
      isLoading: true,
      error: null,
      connectionStep: BleConnectionStep.disconnecting,
    );

    await _connectionManager.disconnectDevice(
      device: device,
      onError: (error) {
        failureMessage = BleErrorHandler.getErrorMessage(error);
        state = state.copyWith(
          isLoading: false,
          connectionStep: BleConnectionStep.error,
          error: failureMessage,
        );
      },
      onSuccess: (device) {
        // Remove from connected devices
        final updatedConnectedDevices =
            state.connectedDevices.where((d) => d.id != device.id).toList();

        state = state.copyWith(
          isLoading: false,
          connectionStep: BleConnectionStep.disconnected,
          connectedDevices: updatedConnectedDevices,
          discoveredDevices: [],
          selectedDevice: state.selectedDevice?.id == device.id
              ? null
              : state.selectedDevice,
          error: null,
        );

        // Stop monitoring this device
        _monitoringManager.stopConnectionMonitoring(device.id);
      },
    );
    return failureMessage;
  }

  Future<void> refreshConnectedDevices() async {
    try {
      final devices = await _connectionManager.getConnectedDevices();

      state = state.copyWith(
        connectedDevices: devices,
        connectionStep: devices.isNotEmpty
            ? BleConnectionStep.connected
            : BleConnectionStep.disconnected,
      );

      // Start monitoring all connected devices
      _monitoringManager.startMonitoringForAllDevices(
        devices: devices,
        onDeviceUpdated: _handleDeviceConnectionUpdate,
        onError: (error) {
          // Silently handle error
        },
      );
    } catch (error) {
      // The list is left as it is: devices that can't be read are not
      // "no devices"
      debugPrint('Could not refresh connected devices: $error');
    }
  }

  void _handleDeviceConnectionUpdate(BleDeviceEntity device) {
    if (!device.isConnected) {
      // Device disconnected
      final updatedConnectedDevices =
          state.connectedDevices.where((d) => d.id != device.id).toList();

      final updatedDiscoveredDevices = state.discoveredDevices.map((d) {
        if (d.id == device.id) {
          return d.copyWith(isConnected: false);
        }
        return d;
      }).toList();

      state = state.copyWith(
        connectedDevices: updatedConnectedDevices,
        discoveredDevices: updatedDiscoveredDevices,
        connectionStep: updatedConnectedDevices.isEmpty
            ? BleConnectionStep.disconnected
            : state.connectionStep,
        selectedDevice:
            state.selectedDevice?.id == device.id ? null : state.selectedDevice,
        error: null,
      );
    } else {
      // Device connected
      final isAlreadyInList =
          state.connectedDevices.any((d) => d.id == device.id);
      if (!isAlreadyInList) {
        final updatedConnectedDevices =
            List<BleDeviceEntity>.from(state.connectedDevices);
        updatedConnectedDevices.add(device.copyWith(isConnected: true));

        final updatedDiscoveredDevices = state.discoveredDevices.map((d) {
          if (d.id == device.id) {
            return d.copyWith(isConnected: true);
          }
          return d;
        }).toList();

        state = state.copyWith(
          connectedDevices: updatedConnectedDevices,
          discoveredDevices: updatedDiscoveredDevices,
          connectionStep: BleConnectionStep.connected,
        );
      }
    }
  }

  /// Get filtered and sorted Forma devices using domain logic
  List<BleDeviceEntity> get filteredDevices {
    final usecase = FilterAndSortDevicesUsecase();
    return usecase.call(state.discoveredDevices);
  }

  /// Get the best device (strongest signal) using domain logic
  BleDeviceEntity? get bestDevice {
    final usecase = FilterAndSortDevicesUsecase();
    return usecase.getBestDevice(state.discoveredDevices);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void selectDevice(BleDeviceEntity? device) {
    state = state.copyWith(selectedDevice: device);
  }

  Future<void> refreshConnectedDevicesWithTimeout() async {
    try {
      await _operationExecutor.executeRefreshOperation(
        'Refresh connected devices',
        refreshConnectedDevices,
      );
    } catch (error) {
      // Silently handle error
    }
  }

  /// Initialize BLE testing session and read battery level
  Future<void> _initializeBleSessionAndReadBattery(
      BleDeviceEntity device) async {
    try {
      // Initialize BLE testing session with the device
      final initializeUseCase = ref.read(initializeBleTestingUseCaseProvider);
      await initializeUseCase(device.id);

      // Now read the battery level
      await readBatteryLevel(device);
    } catch (error) {
      // E.g. a training session holds the BLE session on another device:
      // this device's battery is read when it is next initialised.
      debugPrint('Battery not read for ${device.id}: $error');
    }
  }

  /// Read battery level for a connected device
  Future<void> readBatteryLevel(BleDeviceEntity device) async {
    try {
      // The BLE connection is shared: point it at this device first
      await ref.read(bleTestingRepositoryProvider).ensureDevice(device.id);

      // Use the same use case pattern as BLE testing controller
      final readUseCase = ref.read(readBleCharacteristicUseCaseProvider);
      final result = await readUseCase(BleConstants.batteryLevelUuid);

      result.when(
        success: (uuid, value) {
          if (value != null) {
            // Parse battery level from the formatted result
            // The value should be in format "XX% (hex: ...)"
            final batteryMatch = RegExp(r'(\d+)%').firstMatch(value);
            if (batteryMatch != null) {
              final batteryLevel = int.parse(batteryMatch.group(1)!);

              // Update the device in connected devices list
              final updatedConnectedDevices = state.connectedDevices.map((d) {
                if (d.id == device.id) {
                  return d.copyWith(batteryLevel: batteryLevel);
                }
                return d;
              }).toList();

              state = state.copyWith(connectedDevices: updatedConnectedDevices);
            }
          }
        },
        error: (uuid, message) {
          // Silently handle error
        },
      );
    } catch (error) {
      // Silently handle error
    }
  }

  /// Manually refresh battery level for connected devices (for testing)
  Future<void> refreshBatteryLevels() async {
    for (final device in state.connectedDevices) {
      try {
        await _initializeBleSessionAndReadBattery(device);
      } catch (error) {
        // Silently handle error
      }
    }
  }

  void dispose() {
    _scanManager.dispose();
    _monitoringManager.dispose();
    _retryManager.dispose();
  }
}

/// Provider for filtered and sorted Forma devices
/// Watches device state and automatically updates when discovered devices change
@riverpod
List<BleDeviceEntity> filteredDevices(Ref ref) {
  final deviceState = ref.watch(deviceControllerProvider);
  final usecase = FilterAndSortDevicesUsecase();
  return usecase.call(deviceState.discoveredDevices);
}

/// Provider for the best device (strongest signal)
/// Watches device state and automatically updates when discovered devices change
@riverpod
BleDeviceEntity? bestDevice(Ref ref) {
  final deviceState = ref.watch(deviceControllerProvider);
  final usecase = FilterAndSortDevicesUsecase();
  return usecase.getBestDevice(deviceState.discoveredDevices);
}
