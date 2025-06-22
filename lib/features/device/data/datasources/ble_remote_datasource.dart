import 'dart:async';
import 'dart:io';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../models/ble_device_model.dart';
import '../../core/ble_constants.dart';

abstract class BleRemoteDataSource {
  Stream<List<BleDeviceModel>> scanForDevices({
    Duration? timeout,
    List<String>? serviceUuids,
  });
  
  Future<void> connectToDevice(String deviceId);
  Future<void> disconnectDevice(String deviceId);
  Stream<BleDeviceModel> watchConnectionState(String deviceId);
  Future<bool> isBluetoothEnabled();
  Future<bool> enableBluetooth();
  Future<bool> hasLocationPermission();
  Future<bool> requestLocationPermission();
  Future<bool> hasBluetoothPermissions();
  Future<bool> requestBluetoothPermissions();
  Future<List<BleDeviceModel>> getConnectedDevices();
  Future<void> stopScan();
}

class BleRemoteDataSourceImpl implements BleRemoteDataSource {
  final StreamController<List<BleDeviceModel>> _scanController = StreamController.broadcast();
  final Map<String, StreamController<BleDeviceModel>> _connectionControllers = {};
  final Map<String, StreamSubscription> _deviceStateSubscriptions = {};
  Timer? _scanTimer;
  bool _isScanning = false;

  @override
  Stream<List<BleDeviceModel>> scanForDevices({
    Duration? timeout,
    List<String>? serviceUuids,
  }) async* {
    LoggerService.info('BleRemoteDataSource: Starting device scan');
    
    try {
      if (_isScanning) {
        LoggerService.warning('BleRemoteDataSource: Scan already in progress');
        yield* _scanController.stream;
        return;
      }

      _isScanning = true;
      final discoveredDevices = <String, BleDeviceModel>{};

      // Emit empty list initially
      if (!_scanController.isClosed) {
        _scanController.add([]);
        LoggerService.info('BleRemoteDataSource: Emitted empty initial list');
      }

      // Listen to scan results
      FlutterBluePlus.scanResults.listen((results) {
        LoggerService.info('BleRemoteDataSource: Received ${results.length} scan results');
        final filteredDevices = <BleDeviceModel>[];
        
        for (final result in results) {
          final device = result.device;
          final deviceName = device.platformName.isNotEmpty ? device.platformName : 'Unknown Device';
          
          LoggerService.debug('BleRemoteDataSource: Found BLE device: $deviceName');
          
          // TEMPORARY: Show all devices for debugging (normally filter for Forma devices)
          if (deviceName.isNotEmpty && deviceName != 'Unknown Device') {
          // if (deviceName.startsWith(BleConstants.formaDevicePrefix)) {
            final deviceId = device.remoteId.toString();
            final deviceModel = BleDeviceModel(
              id: deviceId,
              name: deviceName,
              platformName: device.platformName,
              rssi: result.rssi,
              isConnectable: result.advertisementData.connectable,
              isConnected: device.isConnected,
              serviceUuids: result.advertisementData.serviceUuids.map((uuid) => uuid.toString()).toList(),
              lastSeen: DateTime.now(),
              manufacturerData: result.advertisementData.manufacturerData.map(
                (key, value) => MapEntry(key.toString(), value),
              ),
            );
            
            // Store in local discovered devices map
            discoveredDevices[deviceId] = deviceModel;
            filteredDevices.add(deviceModel);
            
            LoggerService.info('BleRemoteDataSource: Found device $deviceName ($deviceId)');
          }
        }
        
        if (filteredDevices.isNotEmpty) {
          LoggerService.info('BleRemoteDataSource: Found ${filteredDevices.length} devices');
        }
        
        // Only add to controller if it's not closed and we're still scanning
        if (!_scanController.isClosed && _isScanning) {
          final deviceList = discoveredDevices.values.toList();
          LoggerService.info('BleRemoteDataSource: Emitting ${deviceList.length} devices to stream');
          _scanController.add(deviceList);
        } else {
          LoggerService.warning('BleRemoteDataSource: Cannot emit devices - controller closed: ${_scanController.isClosed}, scanning: $_isScanning');
        }
      });

      // Start scanning
      await FlutterBluePlus.startScan(
        timeout: timeout ?? BleConstants.scanTimeout,
        withServices: serviceUuids?.map((uuid) => Guid(uuid)).toList() ?? [],
      );

      // Set up timeout
      _scanTimer = Timer(timeout ?? BleConstants.scanTimeout, () {
        LoggerService.info('BleRemoteDataSource: Scan timeout reached');
        stopScan();
      });

      yield* _scanController.stream;
      
    } catch (e) {
      LoggerService.error('BleRemoteDataSource: Scan error - $e');
      _isScanning = false;
      throw DeviceFailure('Failed to scan for devices: $e', 'scan_error');
    }
  }

  @override
  Future<void> connectToDevice(String deviceId) async {
    LoggerService.info('BleRemoteDataSource: Connecting to device $deviceId');
    
    try {
      // Check bluetooth state first
      final adapterState = await FlutterBluePlus.adapterState.first;
      LoggerService.info('BleRemoteDataSource: Bluetooth adapter state: $adapterState');
      
      if (adapterState != BluetoothAdapterState.on) {
        throw const DeviceFailure('Bluetooth is not enabled', 'bluetooth_disabled');
      }
      
      // Stop scanning before connecting
      if (_isScanning) {
        await stopScan();
        LoggerService.info('BleRemoteDataSource: Stopped scanning before connection');
      }
      
      // Get device using direct lookup (no cache needed)
      BluetoothDevice? device = _getBluetoothDevice(deviceId);
      
      if (device == null) {
        LoggerService.error('BleRemoteDataSource: Failed to get device $deviceId');
        throw const DeviceFailure('Device not found. Please scan again and try connecting immediately after finding the device.', 'device_not_found');
      }

      // Check if device is already connected
      if (device.isConnected) {
        LoggerService.info('BleRemoteDataSource: Device $deviceId is already connected');
        return;
      }

      LoggerService.info('BleRemoteDataSource: Attempting connection to ${device.platformName} ($deviceId)');
      LoggerService.info('BleRemoteDataSource: Device current state - isConnected: ${device.isConnected}');
      
      // Check the current connection state before attempting to connect
      final currentState = await device.connectionState.first;
      LoggerService.info('BleRemoteDataSource: Current connection state: $currentState');
      
      // Listen to connection state changes
      device.connectionState.listen((connectionState) {
        LoggerService.info('BleRemoteDataSource: Connection state for $deviceId: $connectionState');
      });
      
      LoggerService.info('BleRemoteDataSource: Calling device.connect() now...');
      
      try {
        await device.connect(timeout: BleConstants.connectionTimeout);
        LoggerService.info('BleRemoteDataSource: device.connect() completed successfully');
        
        // Verify connection is actually established by checking connection state
        final connectionState = await device.connectionState.first;
        if (connectionState != BluetoothConnectionState.connected) {
          throw const DeviceFailure('Connection verification failed', 'connection_verification_failed');
        }
      } on Exception catch (e, stackTrace) {
        LoggerService.error('BleRemoteDataSource: Flutter Blue Plus Exception: $e');
        LoggerService.error('BleRemoteDataSource: Stack trace: $stackTrace');
        rethrow;
      } catch (e, stackTrace) {
        LoggerService.error('BleRemoteDataSource: General error during connect: $e');
        LoggerService.error('BleRemoteDataSource: Stack trace: $stackTrace');
        rethrow;
      }
      LoggerService.info('BleRemoteDataSource: Successfully connected to $deviceId');
      
      // Update connection state
      _updateConnectionState(deviceId, device);
      
      // Note: Connection monitoring will be started when watchConnectionState is called
      // This ensures the controller has set up its listener first
      
    } catch (e) {
      // Log the raw error first
      LoggerService.error('BleRemoteDataSource: Raw connection error - ${e.runtimeType}: $e');
      
      // Don't re-throw DeviceFailure, just pass it through
      if (e is DeviceFailure) {
        LoggerService.error('BleRemoteDataSource: DeviceFailure - ${e.message} (${e.code})');
        rethrow;
      }
      
      // Handle specific flutter_blue_plus exceptions
      String errorCode = 'connection_error';
      String errorMessage = 'Failed to connect to device';
      
      final errorString = e.toString().toLowerCase();
      final errorType = e.runtimeType.toString().toLowerCase();
      
      LoggerService.debug('BleRemoteDataSource: Error type: $errorType, Message: $errorString');
      
      if (errorString.contains('gatt_error') || errorString.contains('gatt') || errorType.contains('gatt')) {
        errorCode = 'gatt_error';
        errorMessage = 'GATT connection error - device may be busy or out of range';
      } else if (errorString.contains('timeout') || errorType.contains('timeout')) {
        errorCode = 'connection_timeout';
        errorMessage = 'Connection timed out - device may be too far away';
      } else if (errorString.contains('already_connected') || errorString.contains('already connected')) {
        errorCode = 'already_connected';
        errorMessage = 'Device is already connected';
      } else if (errorString.contains('device_disconnected') || errorString.contains('disconnected')) {
        errorCode = 'device_disconnected';
        errorMessage = 'Device disconnected during connection attempt';
      } else if (errorString.contains('permission') || errorType.contains('permission')) {
        errorCode = 'permission_denied';
        errorMessage = 'Bluetooth permission denied';
      } else if (errorString.contains('bluetooth_off') || errorString.contains('disabled')) {
        errorCode = 'bluetooth_disabled';
        errorMessage = 'Bluetooth is disabled';
      } else if (errorString.contains('not_found') || errorString.contains('unknown device')) {
        errorCode = 'device_not_found';
        errorMessage = 'Device not found or not available';
      } else if (errorString.contains('state')) {
        errorCode = 'invalid_state';
        errorMessage = 'Device in invalid state for connection';
      } else {
        errorMessage = 'Failed to connect to device: $errorString';
      }
      
      LoggerService.error('BleRemoteDataSource: Processed error - $errorMessage ($errorCode)');
      throw DeviceFailure(errorMessage, errorCode);
    }
  }

  @override
  Future<void> disconnectDevice(String deviceId) async {
    LoggerService.info('BleRemoteDataSource: Disconnecting device $deviceId');
    
    try {
      // Get device using direct lookup
      BluetoothDevice? device = _getBluetoothDevice(deviceId);
      
      if (device == null) {
        LoggerService.warning('BleRemoteDataSource: Device $deviceId not found, may already be disconnected');
        return; // Consider it already disconnected
      }

      LoggerService.info('BleRemoteDataSource: Calling device.disconnect() for $deviceId');
      await device.disconnect();
      LoggerService.info('BleRemoteDataSource: Successfully disconnected $deviceId');
      
      // Stop monitoring device connection state
      _stopDeviceStateMonitoring(deviceId);
      
      // Update connection state
      _updateConnectionState(deviceId, device);
      
    } catch (e) {
      // Log the raw error first
      LoggerService.error('BleRemoteDataSource: Raw disconnection error - ${e.runtimeType}: $e');
      
      // Don't re-throw DeviceFailure, just pass it through
      if (e is DeviceFailure) {
        LoggerService.error('BleRemoteDataSource: DeviceFailure during disconnect - ${e.message} (${e.code})');
        rethrow;
      }
      
      // Handle specific flutter_blue_plus exceptions for disconnect
      String errorCode = 'disconnection_error';
      String errorMessage = 'Failed to disconnect device';
      
      final errorString = e.toString().toLowerCase();
      final errorType = e.runtimeType.toString().toLowerCase();
      
      LoggerService.debug('BleRemoteDataSource: Disconnect error type: $errorType, Message: $errorString');
      
      if (errorString.contains('already disconnected') || errorString.contains('not connected')) {
        LoggerService.info('BleRemoteDataSource: Device was already disconnected');
        return; // Not really an error
      } else if (errorString.contains('gatt') || errorType.contains('gatt')) {
        errorCode = 'gatt_error';
        errorMessage = 'GATT disconnection error';
      } else if (errorString.contains('timeout') || errorType.contains('timeout')) {
        errorCode = 'disconnection_timeout';
        errorMessage = 'Disconnection timed out';
      } else {
        errorMessage = 'Failed to disconnect device: $errorString';
      }
      
      LoggerService.error('BleRemoteDataSource: Processed disconnect error - $errorMessage ($errorCode)');
      throw DeviceFailure(errorMessage, errorCode);
    }
  }

  @override
  Stream<BleDeviceModel> watchConnectionState(String deviceId) {
    LoggerService.info('BleRemoteDataSource: watchConnectionState called for device $deviceId');
    
    if (!_connectionControllers.containsKey(deviceId)) {
      LoggerService.info('BleRemoteDataSource: Creating new stream controller for device $deviceId');
      _connectionControllers[deviceId] = StreamController<BleDeviceModel>.broadcast();
    }
    
    // Get device and start monitoring
    final device = _getBluetoothDevice(deviceId);
    if (device != null) {
      LoggerService.info('BleRemoteDataSource: Device found, starting monitoring for $deviceId');
      _startDeviceStateMonitoring(deviceId, device);
      
      // Emit current state immediately
      final deviceName = device.platformName.isNotEmpty ? device.platformName : 'Unknown Device';
      final currentState = BleDeviceModel(
        id: deviceId,
        name: deviceName,
        platformName: device.platformName,
        rssi: 0,
        isConnectable: true,
        isConnected: device.isConnected,
        serviceUuids: [],
        lastSeen: DateTime.now(),
      );
      
      LoggerService.info('BleRemoteDataSource: Emitting initial state for $deviceId - isConnected: ${device.isConnected}');
      
      // Only add initial state if controller is not closed
      if (!_connectionControllers[deviceId]!.isClosed) {
        _connectionControllers[deviceId]!.add(currentState);
      }
    } else {
      LoggerService.error('BleRemoteDataSource: Failed to get device $deviceId for monitoring');
    }
    
    LoggerService.info('BleRemoteDataSource: Returning stream for device $deviceId');
    return _connectionControllers[deviceId]!.stream;
  }

  @override
  Future<bool> isBluetoothEnabled() async {
    try {
      final isSupported = await FlutterBluePlus.isSupported;
      if (!isSupported) {
        LoggerService.warning('BleRemoteDataSource: Bluetooth not supported on this device');
        return false;
      }

      final adapterState = await FlutterBluePlus.adapterState.first;
      final isEnabled = adapterState == BluetoothAdapterState.on;
      
      LoggerService.info('BleRemoteDataSource: Bluetooth enabled: $isEnabled');
      return isEnabled;
      
    } catch (e) {
      LoggerService.error('BleRemoteDataSource: Error checking Bluetooth state - $e');
      return false;
    }
  }

  @override
  Future<bool> enableBluetooth() async {
    try {
      if (Platform.isAndroid) {
        await FlutterBluePlus.turnOn();
        return true;
      }
      return false; // iOS doesn't support programmatic Bluetooth enabling
    } catch (e) {
      LoggerService.error('BleRemoteDataSource: Error enabling Bluetooth - $e');
      return false;
    }
  }

  @override
  Future<bool> hasLocationPermission() async {
    try {
      if (Platform.isAndroid) {
        final status = await Permission.locationWhenInUse.status;
        return status.isGranted;
      }
      return true; // iOS doesn't require location permission for BLE scanning
    } catch (e) {
      LoggerService.error('BleRemoteDataSource: Error checking location permission - $e');
      return false;
    }
  }

  @override
  Future<bool> requestLocationPermission() async {
    try {
      if (Platform.isAndroid) {
        final status = await Permission.locationWhenInUse.request();
        return status.isGranted;
      }
      return true;
    } catch (e) {
      LoggerService.error('BleRemoteDataSource: Error requesting location permission - $e');
      return false;
    }
  }

  @override
  Future<bool> hasBluetoothPermissions() async {
    try {
      if (Platform.isAndroid) {
        final scanStatus = await Permission.bluetoothScan.status;
        final connectStatus = await Permission.bluetoothConnect.status;
        return scanStatus.isGranted && connectStatus.isGranted;
      }
      return true; // iOS doesn't require explicit Bluetooth permissions
    } catch (e) {
      LoggerService.error('BleRemoteDataSource: Error checking Bluetooth permissions - $e');
      return false;
    }
  }

  @override
  Future<bool> requestBluetoothPermissions() async {
    try {
      if (Platform.isAndroid) {
        final permissions = [
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
        ];
        
        final statuses = await permissions.request();
        return statuses.values.every((status) => status.isGranted);
      }
      return true;
    } catch (e) {
      LoggerService.error('BleRemoteDataSource: Error requesting Bluetooth permissions - $e');
      return false;
    }
  }

  @override
  Future<List<BleDeviceModel>> getConnectedDevices() async {
    try {
      final connectedDevices = FlutterBluePlus.connectedDevices;
      final deviceModels = <BleDeviceModel>[];
      
      for (final device in connectedDevices) {
        final deviceName = device.platformName.isNotEmpty ? device.platformName : 'Unknown Device';
        
        // Only return Forma devices
        if (deviceName.startsWith(BleConstants.formaDevicePrefix)) {
          final deviceId = device.remoteId.toString();
          
          deviceModels.add(BleDeviceModel(
            id: deviceId,
            name: deviceName,
            platformName: device.platformName,
            rssi: 0, // RSSI not available for connected devices
            isConnectable: true,
            isConnected: true,
            serviceUuids: [],
            lastSeen: DateTime.now(),
          ));
        }
      }
      
      LoggerService.info('BleRemoteDataSource: Found ${deviceModels.length} connected Forma devices');
      return deviceModels;
      
    } catch (e) {
      LoggerService.error('BleRemoteDataSource: Error getting connected devices - $e');
      return [];
    }
  }

  @override
  Future<void> stopScan() async {
    try {
      if (_isScanning) {
        LoggerService.info('BleRemoteDataSource: Stopping scan');
        _isScanning = false; // Set this first to stop new events
        
        await FlutterBluePlus.stopScan();
        _scanTimer?.cancel();
        _scanTimer = null;
        
        LoggerService.info('BleRemoteDataSource: Scan stopped successfully');
      }
    } catch (e) {
      LoggerService.error('BleRemoteDataSource: Error stopping scan - $e');
      _isScanning = false; // Ensure state is correct even if stop fails
    }
  }

  void _updateConnectionState(String deviceId, BluetoothDevice device) {
    if (_connectionControllers.containsKey(deviceId)) {
      final deviceName = device.platformName.isNotEmpty ? device.platformName : 'Unknown Device';
      
      final deviceModel = BleDeviceModel(
        id: deviceId,
        name: deviceName,
        platformName: device.platformName,
        rssi: 0,
        isConnectable: true,
        isConnected: device.isConnected,
        serviceUuids: [],
        lastSeen: DateTime.now(),
      );
      
      // Only add to controller if it exists and is not closed
      if (_connectionControllers.containsKey(deviceId) && 
          !_connectionControllers[deviceId]!.isClosed) {
        _connectionControllers[deviceId]!.add(deviceModel);
      }
    }
  }

  void _startDeviceStateMonitoring(String deviceId, BluetoothDevice device) {
    LoggerService.info('BleRemoteDataSource: Starting connection state monitoring for $deviceId');
    
    // Check if we're already monitoring this device
    if (_deviceStateSubscriptions.containsKey(deviceId)) {
      LoggerService.info('BleRemoteDataSource: Already monitoring device $deviceId, skipping');
      return;
    }
    
    // Listen to device connection state changes
    _deviceStateSubscriptions[deviceId] = device.connectionState.listen(
      (connectionState) {
        LoggerService.info('BleRemoteDataSource: Device $deviceId connection state changed to: $connectionState');
        
        final isConnected = connectionState == BluetoothConnectionState.connected;
        
        // Update the device model and notify listeners
        final deviceName = device.platformName.isNotEmpty ? device.platformName : 'Unknown Device';
        final deviceModel = BleDeviceModel(
          id: deviceId,
          name: deviceName,
          platformName: device.platformName,
          rssi: 0,
          isConnectable: true,
          isConnected: isConnected,
          serviceUuids: [],
          lastSeen: DateTime.now(),
        );
        
        // Ensure connection controller exists
        if (!_connectionControllers.containsKey(deviceId)) {
          _connectionControllers[deviceId] = StreamController<BleDeviceModel>.broadcast();
        }
        
        // Notify connection state watchers
        LoggerService.info('BleRemoteDataSource: Notifying connection state change for $deviceId - isConnected: $isConnected');
        LoggerService.info('BleRemoteDataSource: Connection controller exists: ${_connectionControllers.containsKey(deviceId)}');
        LoggerService.info('BleRemoteDataSource: Has listeners: ${_connectionControllers[deviceId]?.hasListener ?? false}');
        
        // Only add to controller if it exists and is not closed
        if (_connectionControllers.containsKey(deviceId) && 
            !_connectionControllers[deviceId]!.isClosed) {
          _connectionControllers[deviceId]!.add(deviceModel);
          LoggerService.info('BleRemoteDataSource: Event added to stream controller');
        } else {
          LoggerService.warning('BleRemoteDataSource: Cannot add event - controller is closed or missing for $deviceId');
        }
        
        // If device disconnected unexpectedly, clean up
        if (!isConnected) {
          LoggerService.warning('BleRemoteDataSource: Device $deviceId disconnected unexpectedly');
          
          // Stop monitoring after notifying listeners
          _stopDeviceStateMonitoring(deviceId);
        }
      },
      onError: (error) {
        LoggerService.error('BleRemoteDataSource: Error monitoring device $deviceId connection state: $error');
        _stopDeviceStateMonitoring(deviceId);
      },
    );
  }
  
  void _stopDeviceStateMonitoring(String deviceId) {
    if (_deviceStateSubscriptions.containsKey(deviceId)) {
      LoggerService.info('BleRemoteDataSource: Stopping connection state monitoring for $deviceId');
      _deviceStateSubscriptions[deviceId]?.cancel();
      _deviceStateSubscriptions.remove(deviceId);
    }
  }

  BluetoothDevice? _getBluetoothDevice(String deviceId) {
    LoggerService.info('BleRemoteDataSource: Getting device $deviceId via direct lookup');
    
    try {
      // First, try to find in system's connected devices (most reliable)
      final connectedDevices = FlutterBluePlus.connectedDevices;
      for (final device in connectedDevices) {
        if (device.remoteId.toString() == deviceId) {
          LoggerService.info('BleRemoteDataSource: Found device $deviceId in connected devices');
          return device;
        }
      }
      
      // If not connected, create from MAC address (primary method now)
      LoggerService.info('BleRemoteDataSource: Creating device $deviceId from MAC address');
      final device = BluetoothDevice.fromId(deviceId);
      LoggerService.info('BleRemoteDataSource: Successfully created device $deviceId');
      return device;
      
    } catch (e) {
      LoggerService.error('BleRemoteDataSource: Failed to get device $deviceId: $e');
      return null;
    }
  }

  void dispose() {
    LoggerService.info('BleRemoteDataSource: Disposing data source');
    
    // Stop scanning first to prevent new events
    _isScanning = false;
    _scanTimer?.cancel();
    
    // Close scan controller if not already closed
    if (!_scanController.isClosed) {
      _scanController.close();
    }
    
    // Close all connection controllers
    for (final controller in _connectionControllers.values) {
      if (!controller.isClosed) {
        controller.close();
      }
    }
    _connectionControllers.clear();
    
    // Cancel all device state monitoring subscriptions
    for (final subscription in _deviceStateSubscriptions.values) {
      subscription.cancel();
    }
    _deviceStateSubscriptions.clear();
  }
}