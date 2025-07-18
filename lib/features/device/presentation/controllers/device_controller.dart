import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/logger_service.dart';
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

part 'device_controller.g.dart';

@riverpod
class DeviceController extends _$DeviceController {
  late final BlePermissionManager _permissionManager;
  late final BleDeviceScanManager _scanManager;
  late final BleDeviceConnectionManager _connectionManager;
  late final BleConnectionMonitoringManager _monitoringManager;
  late final BleConnectionRetryManager _retryManager;
  late final BleOperationExecutor _operationExecutor;

  @override
  DeviceConnectionState build() {
    // Set up disposal to prevent memory leaks
    ref.onDispose(() {
      LoggerService.info('DeviceController: Riverpod disposing controller');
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
    LoggerService.info('DeviceController: Initializing controller');
    _checkInitialState();
  }

  Future<void> _checkInitialState() async {
    LoggerService.info('DeviceController: Checking initial Bluetooth and permissions state');
    
    try {
      final permissions = await _permissionManager.checkInitialState();
      
      state = state.copyWith(
        isBluetoothEnabled: permissions['isBluetoothEnabled'] ?? false,
        hasLocationPermission: permissions['hasLocationPermission'] ?? false,
        hasBluetoothPermission: permissions['hasBluetoothPermission'] ?? false,
      );
    } catch (error) {
      LoggerService.error('DeviceController: Error checking initial state - $error');
    }
  }

  Future<void> startScan({Duration? timeout}) async {
    LoggerService.info('DeviceController: Starting device scan');
    
    if (state.isScanning) {
      LoggerService.warning('DeviceController: Scan already in progress');
      return;
    }

    try {
      await _operationExecutor.executeWithTimeout(
        () => _performScan(timeout),
        timeout ?? BleConstants.scanTimeout,
        'Scan operation timed out',
      );
    } catch (error) {
      LoggerService.error('DeviceController: Scan operation failed with timeout or error: $error');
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
    final permissionsReady = await _permissionManager.ensurePermissions();
    if (!permissionsReady) {
      state = state.copyWith(
        isLoading: false,
        isScanning: false,
        scanState: BleScanState.error,
        error: 'Required permissions not granted. Please enable Bluetooth and location permissions.',
      );
      return;
    }

    await _scanManager.startScan(
      timeout: timeout,
      onDevicesFound: (devices) {
        LoggerService.info('DeviceController: Received ${devices.length} devices from scan');
        
        if (devices.isNotEmpty) {
          state = state.copyWith(
            discoveredDevices: devices,
            scanState: BleScanState.found,
            isLoading: false,
          );
        }
      },
      onError: (error) {
        LoggerService.error('DeviceController: Scan error - $error');
        state = state.copyWith(
          isLoading: false,
          isScanning: false,
          scanState: BleScanState.error,
          error: BleErrorHandler.getErrorMessage(error),
        );
      },
      onScanComplete: () {
        LoggerService.info('DeviceController: Scan completed');
        state = state.copyWith(
          isLoading: false,
          isScanning: false,
          scanState: state.discoveredDevices.isNotEmpty ? BleScanState.found : BleScanState.idle,
        );
      },
      updateState: (newState) {
        state = newState;
      },
    );
  }

  Future<void> stopScan() async {
    LoggerService.info('DeviceController: Stopping device scan');
    
    try {
      await _scanManager.stopScan();
      
      state = state.copyWith(
        isLoading: false,
        isScanning: false,
        scanState: state.discoveredDevices.isNotEmpty ? BleScanState.found : BleScanState.idle,
      );
      
      LoggerService.info('DeviceController: Scan stopped successfully');
    } catch (error) {
      LoggerService.error('DeviceController: Error stopping scan - $error');
      state = state.copyWith(
        error: BleErrorHandler.getErrorMessage(error),
      );
    }
  }

  Future<void> connectToDevice(BleDeviceEntity device) async {
    LoggerService.info('DeviceController: Attempting to connect to device ${device.name} (${device.id})');
    
    if (state.connectionStep == BleConnectionStep.connecting) {
      LoggerService.warning('DeviceController: Connection already in progress');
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

    await _operationExecutor.executeConnectionOperation(
      'Connection to ${device.name}',
      () => _performConnection(device),
      onError: (error) {
        state = state.copyWith(
          isLoading: false,
          connectionStep: BleConnectionStep.error,
          connectingDevice: null,
          error: error,
        );
      },
    );
  }

  Future<void> _performConnection(BleDeviceEntity device) async {
    await _connectionManager.connectToDevice(
      device: device,
      updateState: (newState) {
        state = newState;
      },
      onError: (error) {
        final failure = BleErrorHandler.getErrorMessage(error);
        
        // Check if we should retry
        if (BleErrorHandler.shouldRetryConnection(failure as dynamic) && 
            _retryManager.shouldRetryConnection(
              failure: failure as dynamic,
              connectionAttempts: state.connectionAttempts,
            )) {
          LoggerService.info('DeviceController: Scheduling connection retry (attempt ${state.connectionAttempts + 1})');
          _retryManager.scheduleConnectionRetry(
            device: device,
            connectionAttempts: state.connectionAttempts,
            onRetry: (device) => connectToDevice(device),
          );
        } else {
          state = state.copyWith(
            isLoading: false,
            connectionStep: BleConnectionStep.error,
            connectingDevice: null,
            error: failure,
          );
        }
      },
      onSuccess: (device) {
        // Start monitoring connection state FIRST
        _monitoringManager.startConnectionMonitoring(
          deviceId: device.id,
          onDeviceUpdated: _handleDeviceConnectionUpdate,
          onError: (error) {
            LoggerService.error('DeviceController: Connection monitoring error - $error');
          },
        );
        
        // Update connected devices list
        final updatedConnectedDevices = List<BleDeviceEntity>.from(state.connectedDevices);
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
      },
    );
  }

  Future<void> disconnectDevice(BleDeviceEntity device) async {
    LoggerService.info('DeviceController: Disconnecting device ${device.name} (${device.id})');
    
    state = state.copyWith(
      isLoading: true,
      error: null,
      connectionStep: BleConnectionStep.disconnecting,
    );

    await _connectionManager.disconnectDevice(
      device: device,
      updateState: (newState) {
        state = newState;
      },
      onError: (error) {
        state = state.copyWith(
          isLoading: false,
          connectionStep: BleConnectionStep.error,
          error: BleErrorHandler.getErrorMessage(error),
        );
      },
      onSuccess: (device) {
        // Remove from connected devices
        final updatedConnectedDevices = state.connectedDevices
            .where((d) => d.id != device.id)
            .toList();
        
        state = state.copyWith(
          isLoading: false,
          connectionStep: BleConnectionStep.disconnected,
          connectedDevices: updatedConnectedDevices,
          discoveredDevices: [],
          selectedDevice: state.selectedDevice?.id == device.id ? null : state.selectedDevice,
          error: null,
        );
        
        // Stop monitoring this device
        _monitoringManager.stopConnectionMonitoring(device.id);
      },
    );
  }

  Future<void> refreshConnectedDevices() async {
    LoggerService.info('DeviceController: Refreshing connected devices');
    
    try {
      final devices = await _connectionManager.getConnectedDevices();
      
      state = state.copyWith(
        connectedDevices: devices,
        connectionStep: devices.isNotEmpty ? BleConnectionStep.connected : BleConnectionStep.disconnected,
      );
      
      // Start monitoring all connected devices
      _monitoringManager.startMonitoringForAllDevices(
        devices: devices,
        onDeviceUpdated: _handleDeviceConnectionUpdate,
        onError: (error) {
          LoggerService.error('DeviceController: Connection monitoring error - $error');
        },
      );
    } catch (error) {
      LoggerService.error('DeviceController: Error refreshing connected devices - $error');
    }
  }

  void _handleDeviceConnectionUpdate(BleDeviceEntity device) {
    if (!device.isConnected) {
      // Device disconnected
      final updatedConnectedDevices = state.connectedDevices
          .where((d) => d.id != device.id)
          .toList();
      
      final updatedDiscoveredDevices = state.discoveredDevices.map((d) {
        if (d.id == device.id) {
          return d.copyWith(isConnected: false);
        }
        return d;
      }).toList();
      
      state = state.copyWith(
        connectedDevices: updatedConnectedDevices,
        discoveredDevices: updatedDiscoveredDevices,
        connectionStep: updatedConnectedDevices.isEmpty ? BleConnectionStep.disconnected : state.connectionStep,
        selectedDevice: state.selectedDevice?.id == device.id ? null : state.selectedDevice,
        error: null,
      );
    } else {
      // Device connected
      final isAlreadyInList = state.connectedDevices.any((d) => d.id == device.id);
      if (!isAlreadyInList) {
        final updatedConnectedDevices = List<BleDeviceEntity>.from(state.connectedDevices);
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
    LoggerService.info('DeviceController: Selected device: ${device?.name ?? 'none'}');
    state = state.copyWith(selectedDevice: device);
  }

  Future<void> refreshConnectedDevicesWithTimeout() async {
    try {
      await _operationExecutor.executeRefreshOperation(
        'Refresh connected devices',
        refreshConnectedDevices,
      );
    } catch (error) {
      LoggerService.error('DeviceController: Refresh connected devices failed: $error');
    }
  }

  void dispose() {
    LoggerService.info('DeviceController: Disposing controller');
    _scanManager.dispose();
    _monitoringManager.dispose();
    _retryManager.dispose();
    LoggerService.info('DeviceController: Controller disposed successfully');
  }
}