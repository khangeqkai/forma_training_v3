import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/entities/device_connection_state.dart';
import '../../domain/entities/ble_device_entity.dart';
import '../../domain/entities/authentication_state_entity.dart';
import '../../domain/usecases/filter_and_sort_devices_usecase.dart';
import '../providers/device_providers.dart';
import '../providers/authentication_providers.dart';
import '../../core/ble_constants.dart';

part 'device_controller.g.dart';

@riverpod
class DeviceController extends _$DeviceController {
  StreamSubscription? _scanSubscription;
  final Map<String, StreamSubscription> _connectionSubscriptions = {};
  Timer? _reconnectTimer;

  @override
  DeviceConnectionState build() {
    // Set up disposal to prevent memory leaks
    ref.onDispose(() {
      LoggerService.info('DeviceController: Riverpod disposing controller');
      dispose();
    });
    
    _initializeController();
    return const DeviceConnectionState();
  }

  void _initializeController() {
    LoggerService.info('DeviceController: Initializing controller');
    // Check initial Bluetooth state and permissions
    _checkInitialState();
  }

  Future<void> _checkInitialState() async {
    LoggerService.info('DeviceController: Checking initial Bluetooth and permissions state');
    
    final scanUsecase = ref.read(scanForDevicesUsecaseProvider);
    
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

    state = state.copyWith(
      isBluetoothEnabled: isBluetoothEnabled,
      hasLocationPermission: hasLocationPermission,
      hasBluetoothPermission: hasBluetoothPermission,
    );

    LoggerService.info('DeviceController: Initial state - BT: $isBluetoothEnabled, Location: $hasLocationPermission, BT Perms: $hasBluetoothPermission');
  }

  Future<void> startScan({Duration? timeout}) async {
    LoggerService.info('DeviceController: Starting device scan');
    
    if (state.isScanning) {
      LoggerService.warning('DeviceController: Scan already in progress');
      return;
    }

    // Add timeout wrapper for the entire scan operation
    try {
      await _executeWithTimeout(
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
        error: _getErrorMessage(error),
      );
    }
  }

  Future<void> _performScan(Duration? timeout) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      scanState: BleScanState.scanning,
      isScanning: true,
      discoveredDevices: [],
      lastScanTime: DateTime.now(),
    );

    try {
      // Check and request permissions first
      final permissionsReady = await _ensurePermissions();
      if (!permissionsReady) {
        state = state.copyWith(
          isLoading: false,
          isScanning: false,
          scanState: BleScanState.error,
          error: 'Required permissions not granted. Please enable Bluetooth and location permissions.',
        );
        return;
      }

      final scanUsecase = ref.read(scanForDevicesUsecaseProvider);
      
      // Start listening to scan results
      _scanSubscription?.cancel();
      _scanSubscription = scanUsecase.call(timeout: timeout ?? BleConstants.scanTimeout)
          .listen(
            (devices) {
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
                error: _getErrorMessage(error),
              );
            },
            onDone: () {
              LoggerService.info('DeviceController: Scan completed');
              state = state.copyWith(
                isLoading: false,
                isScanning: false,
                scanState: state.discoveredDevices.isNotEmpty ? BleScanState.found : BleScanState.idle,
              );
            },
          );

      // Set timeout for scan completion
      Timer(timeout ?? BleConstants.scanTimeout, () {
        if (state.isScanning) {
          stopScan();
        }
      });

    } catch (error) {
      LoggerService.error('DeviceController: Error starting scan - $error');
      state = state.copyWith(
        isLoading: false,
        isScanning: false,
        scanState: BleScanState.error,
        error: _getErrorMessage(error),
      );
    }
  }

  Future<void> stopScan() async {
    LoggerService.info('DeviceController: Stopping device scan');
    
    try {
      final scanUsecase = ref.read(scanForDevicesUsecaseProvider);
      await scanUsecase.stopScan();
      
      _scanSubscription?.cancel();
      _scanSubscription = null;
      
      state = state.copyWith(
        isLoading: false,
        isScanning: false,
        scanState: state.discoveredDevices.isNotEmpty ? BleScanState.found : BleScanState.idle,
      );
      
      LoggerService.info('DeviceController: Scan stopped successfully');
    } catch (error) {
      LoggerService.error('DeviceController: Error stopping scan - $error');
      state = state.copyWith(
        error: _getErrorMessage(error),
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

    // Use enhanced error boundary for connection operation
    await _executeConnectionOperation(
      'Connection to ${device.name}',
      () => _performConnection(device),
    );
  }

  Future<void> _performConnection(BleDeviceEntity device) async {
    final connectUsecase = ref.read(connectToDeviceUsecaseProvider);
    
    // Start connection
    final result = await connectUsecase.call(device.id);
    
    result.fold(
      (failure) {
        LoggerService.error('DeviceController: Connection failed - ${failure.message} (Code: ${failure.code})');
        
        // Auto-retry connection for certain errors
        if (_shouldRetryConnection(failure) && BleConstants.shouldRetry(state.connectionAttempts)) {
          LoggerService.info('DeviceController: Scheduling connection retry (attempt ${state.connectionAttempts + 1})');
          _scheduleConnectionRetry(device);
        } else {
          // If not retrying, update state to show error
          state = state.copyWith(
            isLoading: false,
            connectionStep: BleConnectionStep.error,
            connectingDevice: null,
            error: _getConnectionErrorMessage(failure),
          );
        }
      },
      (_) async {
        LoggerService.info('DeviceController: Successfully connected to ${device.name}');
        
        // Start monitoring connection state FIRST before updating state
        // This ensures we don't miss any immediate disconnection events
        _startConnectionMonitoring(device.id);
        
        // Update connected devices list using proper immutable pattern
        final updatedConnectedDevices = List<BleDeviceEntity>.from(state.connectedDevices);
        if (!updatedConnectedDevices.any((d) => d.id == device.id)) {
          updatedConnectedDevices.add(device.copyWith(isConnected: true));
        }
        
        // Also update discovered devices to show correct connection status
        final updatedDiscoveredDevices = state.discoveredDevices.map((d) {
          if (d.id == device.id) {
            return d.copyWith(isConnected: true);
          }
          return d;
        }).toList();
        
        state = state.copyWith(
          isLoading: false,
          connectionStep: BleConnectionStep.connected,
          connectingDevice: null,
          connectedDevices: updatedConnectedDevices,
          discoveredDevices: updatedDiscoveredDevices,
          error: null,
          connectionAttempts: 0, // Reset attempts on successful connection
        );
        
        // Perform authentication after successful connection
        await _performAuthentication(device);
      },
    );
  }

  /// Perform device authentication after successful connection
  Future<void> _performAuthentication(BleDeviceEntity device) async {
    LoggerService.info('DeviceController: Starting authentication for device ${device.name}');
    
    try {
      // Update state to show authentication in progress
      state = state.copyWith(
        isAuthenticating: true,
        authenticationProgress: 0,
        authenticationError: null,
        lastAuthenticationTime: DateTime.now(),
      );
      
      // Get the actual BluetoothDevice from the connected devices
      final bluetoothDevice = await _getBluetoothDevice(device.id);
      if (bluetoothDevice == null || !bluetoothDevice.isConnected) {
        throw const DeviceFailure(
          'Device not connected or not available for authentication',
          'device_not_available'
        );
      }
      
      // Create authentication use case (providers will be created later)
      final authenticateUsecase = ref.read(authenticateDeviceUsecaseProvider);
      
      // Update progress
      state = state.copyWith(authenticationProgress: 10);
      
      // Perform authentication
      final authResult = await authenticateUsecase.call(bluetoothDevice);
      
      authResult.fold(
        (failure) {
          LoggerService.error('DeviceController: Authentication failed - ${failure.message}');
          
          state = state.copyWith(
            isAuthenticating: false,
            isAuthenticated: false,
            authenticationError: failure.message,
            authenticationProgress: 0,
          );
          
          // Optionally disconnect on authentication failure
          _handleAuthenticationFailure(device, failure);
        },
        (session) {
          LoggerService.info('DeviceController: Authentication successful for ${device.name}');
          
          // Create authentication state entity
          final authState = AuthenticationStateEntity(
            deviceId: device.id,
            authState: AuthState.fullyAuthenticated,
            startTime: session.startTime,
            completionTime: session.lastActivityTime,
            isInProgress: false,
            hasAppAuthenticated: true,
            hasDeviceAuthenticated: true,
          );
          
          state = state.copyWith(
            isAuthenticating: false,
            isAuthenticated: true,
            authenticationState: authState,
            authenticationSession: session,
            authenticationProgress: 100,
            authenticationError: null,
          );
          
          LoggerService.info('DeviceController: ✅ Device ${device.name} is now fully authenticated and secure');
        },
      );
      
    } catch (e) {
      LoggerService.error('DeviceController: Authentication process failed - $e');
      
      state = state.copyWith(
        isAuthenticating: false,
        isAuthenticated: false,
        authenticationError: 'Authentication failed: ${e.toString()}',
        authenticationProgress: 0,
      );
      
      // Handle authentication failure
      if (e is DeviceFailure) {
        _handleAuthenticationFailure(device, e);
      } else {
        _handleAuthenticationFailure(device, DeviceFailure(
          'Unexpected authentication error: ${e.toString()}',
          'auth_unexpected_error'
        ));
      }
    }
  }
  
  /// Handle authentication failure
  void _handleAuthenticationFailure(BleDeviceEntity device, Failure failure) {
    LoggerService.warning('DeviceController: Handling authentication failure for ${device.name}');
    
    // For security reasons, disconnect devices that fail authentication
    if (failure.code == 'device_auth_failed' || 
        failure.code == 'auth_service_not_found' ||
        failure.code == 'missing_auth_characteristics') {
      LoggerService.warning('DeviceController: Disconnecting device due to authentication failure');
      
      // Disconnect the device in the background
      disconnectDevice(device).catchError((error) {
        LoggerService.error('DeviceController: Failed to disconnect after auth failure - $error');
      });
    }
  }
  
  /// Get BluetoothDevice from device ID
  Future<BluetoothDevice?> _getBluetoothDevice(String deviceId) async {
    try {
      // First, try to find in system's connected devices
      final connectedDevices = FlutterBluePlus.connectedDevices;
      for (final device in connectedDevices) {
        if (device.remoteId.toString() == deviceId) {
          return device;
        }
      }
      
      // If not connected, create from MAC address
      return BluetoothDevice.fromId(deviceId);
      
    } catch (e) {
      LoggerService.error('DeviceController: Failed to get BluetoothDevice - $e');
      return null;
    }
  }
  
  /// Get authentication status for a device
  Future<void> checkAuthenticationStatus(String deviceId) async {
    try {
      final getAuthStatusUsecase = ref.read(getAuthenticationStatusUsecaseProvider);
      final result = await getAuthStatusUsecase.call(deviceId);
      
      result.fold(
        (failure) {
          LoggerService.error('DeviceController: Failed to get auth status - ${failure.message}');
        },
        (authState) {
          LoggerService.info('DeviceController: Auth status for $deviceId: ${authState.statusDescription}');
          
          state = state.copyWith(
            authenticationState: authState,
            isAuthenticated: authState.isFullyAuthenticated,
            authenticationProgress: authState.progressPercentage,
          );
        },
      );
    } catch (e) {
      LoggerService.error('DeviceController: Error checking auth status - $e');
    }
  }
  
  /// Invalidate authentication session
  Future<void> invalidateAuthenticationSession() async {
    if (state.authenticationSession == null) {
      LoggerService.warning('DeviceController: No active session to invalidate');
      return;
    }
    
    try {
      final sessionUsecase = ref.read(manageAuthenticationSessionUsecaseProvider);
      final result = await sessionUsecase.invalidateSession(state.authenticationSession!.sessionId);
      
      result.fold(
        (failure) {
          LoggerService.error('DeviceController: Failed to invalidate session - ${failure.message}');
        },
        (_) {
          LoggerService.info('DeviceController: Authentication session invalidated');
          
          state = state.copyWith(
            isAuthenticated: false,
            authenticationSession: null,
            authenticationState: null,
            authenticationProgress: 0,
          );
        },
      );
    } catch (e) {
      LoggerService.error('DeviceController: Error invalidating session - $e');
    }
  }
  
  /// Clean up authentication state on device disconnect
  Future<void> _cleanupAuthenticationOnDisconnect() async {
    if (state.authenticationSession != null) {
      try {
        LoggerService.info('DeviceController: Cleaning up authentication session on disconnect');
        
        final sessionUsecase = ref.read(manageAuthenticationSessionUsecaseProvider);
        await sessionUsecase.invalidateSession(state.authenticationSession!.sessionId);
        
        LoggerService.info('DeviceController: Authentication session cleaned up successfully');
      } catch (e) {
        LoggerService.error('DeviceController: Error cleaning up authentication session - $e');
      }
    }
  }

  Future<void> disconnectDevice(BleDeviceEntity device) async {
    LoggerService.info('DeviceController: Disconnecting device ${device.name} (${device.id})');
    
    state = state.copyWith(
      isLoading: true,
      error: null,
      connectionStep: BleConnectionStep.disconnecting,
    );

    try {
      final disconnectUsecase = ref.read(disconnectDeviceUsecaseProvider);
      
      final result = await disconnectUsecase.call(device.id);
      
      result.fold(
        (failure) {
          LoggerService.error('DeviceController: Disconnection failed - ${failure.message} (Code: ${failure.code})');
          state = state.copyWith(
            isLoading: false,
            connectionStep: BleConnectionStep.error,
            error: _getErrorMessage(failure),
          );
        },
        (_) {
          LoggerService.info('DeviceController: Successfully disconnected ${device.name}');
          
          // Remove from connected devices
          final updatedConnectedDevices = state.connectedDevices
              .where((d) => d.id != device.id)
              .toList();
          
          // Also update discovered devices to show correct connection status
          final updatedDiscoveredDevices = state.discoveredDevices.map((d) {
            if (d.id == device.id) {
              return d.copyWith(isConnected: false);
            }
            return d;
          }).toList();
          
          state = state.copyWith(
            isLoading: false,
            connectionStep: BleConnectionStep.disconnected,
            connectedDevices: updatedConnectedDevices,
            discoveredDevices: updatedDiscoveredDevices,
            selectedDevice: state.selectedDevice?.id == device.id ? null : state.selectedDevice,
            error: null,
            // Clear authentication state on disconnect
            isAuthenticated: false,
            isAuthenticating: false,
            authenticationState: null,
            authenticationSession: null,
            authenticationProgress: 0,
            authenticationError: null,
          );
          
          // Invalidate authentication session if it exists
          _cleanupAuthenticationOnDisconnect();
          
          // Stop monitoring this device
          _stopConnectionMonitoring(device.id);
        },
      );
      
    } catch (error) {
      LoggerService.error('DeviceController: Unexpected disconnection error - $error');
      state = state.copyWith(
        isLoading: false,
        connectionStep: BleConnectionStep.error,
        error: 'Unexpected error occurred during disconnection: ${error.toString()}',
      );
    }
  }

  Future<void> refreshConnectedDevices() async {
    LoggerService.info('DeviceController: Refreshing connected devices');
    
    try {
      final connectUsecase = ref.read(connectToDeviceUsecaseProvider);
      
      final result = await connectUsecase.getConnectedDevices();
      
      result.fold(
        (failure) {
          LoggerService.error('DeviceController: Failed to get connected devices - ${failure.message}');
        },
        (devices) {
          LoggerService.info('DeviceController: Found ${devices.length} connected devices');
          state = state.copyWith(
            connectedDevices: devices,
            connectionStep: devices.isNotEmpty ? BleConnectionStep.connected : BleConnectionStep.disconnected,
          );
          
          // Start monitoring all connected devices
          LoggerService.info('DeviceController: Starting monitoring for ${devices.length} connected devices');
          for (final device in devices) {
            _startConnectionMonitoring(device.id);
          }
        },
      );
      
    } catch (error) {
      LoggerService.error('DeviceController: Error refreshing connected devices - $error');
    }
  }

  Future<bool> _ensurePermissions() async {
    LoggerService.info('DeviceController: Ensuring all required permissions');
    
    final scanUsecase = ref.read(scanForDevicesUsecaseProvider);
    
    // Check and enable Bluetooth
    if (!state.isBluetoothEnabled) {
      final enableResult = await scanUsecase.enableBluetooth();
      final bluetoothEnabled = enableResult.fold(
        (failure) => false,
        (enabled) => enabled,
      );
      
      if (!bluetoothEnabled) {
        LoggerService.warning('DeviceController: Failed to enable Bluetooth');
        return false;
      }
      
      state = state.copyWith(isBluetoothEnabled: true);
    }

    // Request Bluetooth permissions
    if (!state.hasBluetoothPermission) {
      final permissionResult = await scanUsecase.requestBluetoothPermissions();
      final bluetoothPermissionGranted = permissionResult.fold(
        (failure) => false,
        (granted) => granted,
      );
      
      if (!bluetoothPermissionGranted) {
        LoggerService.warning('DeviceController: Bluetooth permissions not granted');
        return false;
      }
      
      state = state.copyWith(hasBluetoothPermission: true);
    }

    // Request location permission (Android requirement)
    if (!state.hasLocationPermission) {
      final locationResult = await scanUsecase.requestLocationPermission();
      final locationPermissionGranted = locationResult.fold(
        (failure) => false,
        (granted) => granted,
      );
      
      if (!locationPermissionGranted) {
        LoggerService.warning('DeviceController: Location permission not granted');
        return false;
      }
      
      state = state.copyWith(hasLocationPermission: true);
    }

    LoggerService.info('DeviceController: All permissions ready');
    return true;
  }

  void _startConnectionMonitoring(String deviceId) {
    LoggerService.info('DeviceController: Starting connection monitoring for device $deviceId');
    
    // Cancel existing subscription for this device
    _connectionSubscriptions[deviceId]?.cancel();
    
    final statusUsecase = ref.read(getConnectionStatusUsecaseProvider);
    LoggerService.info('DeviceController: Creating subscription for device $deviceId');
    
    _connectionSubscriptions[deviceId] = statusUsecase.call(deviceId).listen(
      (device) {
        LoggerService.info('DeviceController: Received connection state update for ${device.name} - connected: ${device.isConnected}');
        
        if (!device.isConnected) {
          // Device disconnected - update state immediately
          final updatedConnectedDevices = state.connectedDevices
              .where((d) => d.id != device.id)
              .toList();
          
          // Also update discovered devices to show correct connection status
          final updatedDiscoveredDevices = state.discoveredDevices.map((d) {
            if (d.id == device.id) {
              return d.copyWith(isConnected: false);
            }
            return d;
          }).toList();
          
          LoggerService.info('DeviceController: Device ${device.name} disconnected, updating UI state');
          LoggerService.info('DeviceController: Before update - connected devices: ${state.connectedDevices.length}');
          LoggerService.info('DeviceController: After update - connected devices: ${updatedConnectedDevices.length}');
          
          state = state.copyWith(
            connectedDevices: updatedConnectedDevices,
            discoveredDevices: updatedDiscoveredDevices,
            connectionStep: updatedConnectedDevices.isEmpty ? BleConnectionStep.disconnected : state.connectionStep,
            selectedDevice: state.selectedDevice?.id == device.id ? null : state.selectedDevice,
            error: null, // Clear any previous errors
          );
          
          LoggerService.info('DeviceController: State updated successfully');
        } else {
          // Device connected - ensure it's in our connected devices list
          final isAlreadyInList = state.connectedDevices.any((d) => d.id == device.id);
          if (!isAlreadyInList) {
            final updatedConnectedDevices = List<BleDeviceEntity>.from(state.connectedDevices);
            updatedConnectedDevices.add(device.copyWith(isConnected: true));
            
            // Also update discovered devices to show correct connection status
            final updatedDiscoveredDevices = state.discoveredDevices.map((d) {
              if (d.id == device.id) {
                return d.copyWith(isConnected: true);
              }
              return d;
            }).toList();
            
            LoggerService.info('DeviceController: Device ${device.name} connected, adding to UI state');
            
            state = state.copyWith(
              connectedDevices: updatedConnectedDevices,
              discoveredDevices: updatedDiscoveredDevices,
              connectionStep: BleConnectionStep.connected,
            );
          }
        }
      },
      onError: (error) {
        LoggerService.error('DeviceController: Connection monitoring error - $error');
        // Don't stop monitoring on errors, just log them
      },
    );
  }

  void _stopConnectionMonitoring([String? deviceId]) {
    if (deviceId != null) {
      LoggerService.info('DeviceController: Stopping connection monitoring for device $deviceId');
      _connectionSubscriptions[deviceId]?.cancel();
      _connectionSubscriptions.remove(deviceId);
    } else {
      LoggerService.info('DeviceController: Stopping all connection monitoring');
      for (final subscription in _connectionSubscriptions.values) {
        subscription.cancel();
      }
      _connectionSubscriptions.clear();
    }
  }

  void _scheduleConnectionRetry(BleDeviceEntity device) {
    _reconnectTimer?.cancel();
    
    // Use exponential backoff for retry delays
    final retryDelay = BleConstants.getRetryDelay(state.connectionAttempts);
    
    LoggerService.info('DeviceController: Scheduling retry in ${retryDelay.inSeconds} seconds');
    _reconnectTimer = Timer(retryDelay, () {
      LoggerService.info('DeviceController: Retrying connection to ${device.name}');
      connectToDevice(device);
    });
  }

  bool _shouldRetryConnection(Failure failure) {
    // Retry for temporary connection issues
    const retryableCodes = [
      'connection_timeout',
      'device_disconnected',
      'connection_lost',
      'bluetooth_unavailable',
    ];
    
    return retryableCodes.contains(failure.code);
  }

  String _getErrorMessage(dynamic error) {
    if (error is Failure) {
      return _getConnectionErrorMessage(error);
    }
    
    return 'An unexpected error occurred: ${error.toString()}';
  }

  String _getConnectionErrorMessage(Failure failure) {
    LoggerService.debug('DeviceController: Converting failure to user message - Code: ${failure.code}');
    
    switch (failure.code) {
      case 'device_not_found':
        return 'Device not found. Please scan for devices first, then connect immediately after the device appears in the list.';
      case 'connection_timeout':
        return 'Connection timed out. Move closer to the device and try again.';
      case 'gatt_error':
        return 'Connection error. The device may be busy or connected to another phone. Try turning the device off and on, then reconnect.';
      case 'already_connected':
        return 'Device is already connected to this or another device. Check if it\'s connected elsewhere.';
      case 'device_disconnected':
      case 'connection_lost':
        return 'Device disconnected during connection. Please check the device battery and try again.';
      case 'disconnection_error':
        return 'Failed to disconnect device. The device may have already disconnected or is out of range.';
      case 'disconnection_timeout':
        return 'Disconnection timed out. The device may be out of range but should disconnect automatically.';
      case 'bluetooth_disabled':
      case 'bluetooth_unavailable':
        return 'Bluetooth is disabled. Please enable Bluetooth in your phone settings.';
      case 'permission_denied':
      case 'permission_request_error':
        return 'Bluetooth permissions required. Please grant all requested permissions in Settings.';
      case 'scan_error':
        return 'Failed to scan for devices. Please enable Bluetooth and location services.';
      case 'device_busy':
        return 'Device is busy with another connection. Wait a moment and try again.';
      case 'pairing_failed':
        return 'Pairing failed. Reset the device if possible and try again.';
      case 'connection_verification_failed':
        return 'Connection established but verification failed. The device may have disconnected immediately after connecting.';
      case 'connection_error':
      default:
        return 'Connection failed. Ensure the Forma device is in pairing mode, nearby (within 3 meters), and not connected to another device.';
    }
  }

  /// Get filtered and sorted Forma devices using domain logic
  /// This replaces the business logic that was in the widget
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

  /// Execute an operation with a timeout
  Future<T> _executeWithTimeout<T>(
    Future<T> Function() operation,
    Duration timeout,
    String timeoutMessage,
  ) async {
    try {
      return await operation().timeout(
        timeout,
        onTimeout: () {
          throw TimeoutException(timeoutMessage, timeout);
        },
      );
    } on TimeoutException catch (e) {
      LoggerService.error('DeviceController: Operation timed out: ${e.message}');
      rethrow;
    } catch (error) {
      LoggerService.error('DeviceController: Operation failed: $error');
      rethrow;
    }
  }

  /// Enhanced error boundary for connection operations
  Future<void> _executeConnectionOperation(
    String operationName,
    Future<void> Function() operation,
    {Duration? timeout}
  ) async {
    final operationTimeout = timeout ?? BleConstants.connectionTimeout;
    
    try {
      LoggerService.info('DeviceController: Starting $operationName with ${operationTimeout.inSeconds}s timeout');
      
      await _executeWithTimeout(
        operation,
        operationTimeout,
        '$operationName timed out after ${operationTimeout.inSeconds} seconds',
      );
      
      LoggerService.info('DeviceController: $operationName completed successfully');
    } on TimeoutException catch (e) {
      LoggerService.error('DeviceController: $operationName timed out: ${e.message}');
      state = state.copyWith(
        isLoading: false,
        connectionStep: BleConnectionStep.error,
        connectingDevice: null,
        error: 'Connection timed out. Please try again.',
      );
    } catch (error) {
      LoggerService.error('DeviceController: $operationName failed: $error');
      state = state.copyWith(
        isLoading: false,
        connectionStep: BleConnectionStep.error,
        connectingDevice: null,
        error: _getErrorMessage(error),
      );
    }
  }

  /// Enhanced refresh with error handling and timeout
  Future<void> refreshConnectedDevicesWithTimeout() async {
    try {
      await _executeWithTimeout(
        refreshConnectedDevices,
        const Duration(seconds: 10),
        'Refresh connected devices timed out',
      );
    } catch (error) {
      LoggerService.error('DeviceController: Refresh connected devices failed: $error');
      // Don't update state here since this is typically called on init
      // Just log the error
    }
  }

  void dispose() {
    LoggerService.info('DeviceController: Disposing controller');
    _scanSubscription?.cancel();
    _stopConnectionMonitoring(); // Stop all connection monitoring
    _reconnectTimer?.cancel();
  }
}