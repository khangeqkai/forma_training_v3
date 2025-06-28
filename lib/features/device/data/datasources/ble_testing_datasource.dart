import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/ble_testing_state.dart';

/// Data source for BLE testing operations
/// Handles direct bluetooth operations and characteristic management
class BleTestingDataSource {
  BluetoothDevice? _connectedDevice;
  final Map<String, BluetoothCharacteristic> _characteristics = {};

  /// Initialize testing session with a connected device
  Future<void> initializeWithDevice(String deviceId) async {
    LoggerService.info('BleTestingDataSource: Initializing with device $deviceId');
    
    try {
      // Get the actual connected BluetoothDevice from the system
      _connectedDevice = _getConnectedBluetoothDevice(deviceId);
      
      if (_connectedDevice == null) {
        throw Exception('Device $deviceId not found in connected devices');
      }
      
      if (!_connectedDevice!.isConnected) {
        throw Exception('Device $deviceId is not connected');
      }
      
      // Discover all services and characteristics
      await _discoverAllCharacteristics();
      
      LoggerService.info('BleTestingDataSource: Initialization completed');
      
    } catch (e) {
      LoggerService.error('BleTestingDataSource: Initialization failed - $e');
      throw Exception('Failed to initialize testing: ${e.toString()}');
    }
  }

  /// Read a characteristic by UUID
  Future<BleOperationResult> readCharacteristic(String uuid) async {
    LoggerService.info('BleTestingDataSource: Reading characteristic $uuid');
    LoggerService.info('BleTestingDataSource: _connectedDevice is null: ${_connectedDevice == null}');
    LoggerService.info('BleTestingDataSource: Available characteristics: ${_characteristics.length}');
    
    if (_connectedDevice == null) {
      LoggerService.error('BleTestingDataSource: _connectedDevice is null - device was lost after initialization');
      return BleOperationResult.error(
        uuid: uuid,
        message: 'No device connected',
      );
    }
    
    if (!_connectedDevice!.isConnected) {
      return BleOperationResult.error(
        uuid: uuid,
        message: 'Device is not connected',
      );
    }
    
    try {
      // Find characteristic
      final characteristic = _characteristics[uuid.toUpperCase()];
      if (characteristic == null) {
        throw Exception('Characteristic $uuid not found on device');
      }
      
      // Check if characteristic supports reading
      if (!characteristic.properties.read) {
        throw Exception('Characteristic $uuid does not support reading');
      }
      
      // Read the characteristic
      final data = await characteristic.read();
      
      // Convert data to hex string
      final hexValue = _bytesToHex(data);
      final stringValue = _tryDecodeAsString(data);
      final displayValue = stringValue.isNotEmpty ? '$hexValue ($stringValue)' : hexValue;
      
      LoggerService.info('BleTestingDataSource: Read $uuid successfully: $displayValue');
      
      return BleOperationResult.success(
        uuid: uuid,
        value: displayValue,
      );
      
    } catch (e) {
      LoggerService.error('BleTestingDataSource: Failed to read $uuid - $e');
      
      return BleOperationResult.error(
        uuid: uuid,
        message: e.toString(),
      );
    }
  }

  /// Write to a characteristic by UUID
  Future<BleOperationResult> writeCharacteristic(String uuid, String value) async {
    LoggerService.info('BleTestingDataSource: Writing to characteristic $uuid: $value');
    
    if (_connectedDevice == null) {
      return BleOperationResult.error(
        uuid: uuid,
        message: 'No device connected',
      );
    }
    
    if (!_connectedDevice!.isConnected) {
      return BleOperationResult.error(
        uuid: uuid,
        message: 'Device is not connected',
      );
    }
    
    try {
      // Find characteristic
      final characteristic = _characteristics[uuid.toUpperCase()];
      if (characteristic == null) {
        throw Exception('Characteristic $uuid not found on device');
      }
      
      // Check if characteristic supports writing
      if (!characteristic.properties.write && !characteristic.properties.writeWithoutResponse) {
        throw Exception('Characteristic $uuid does not support writing');
      }
      
      // Convert value to bytes
      final data = _parseWriteValue(value);
      
      // Write to the characteristic
      await characteristic.write(data);
      
      LoggerService.info('BleTestingDataSource: Write to $uuid completed successfully');
      
      return BleOperationResult.success(uuid: uuid);
      
    } catch (e) {
      LoggerService.error('BleTestingDataSource: Failed to write to $uuid - $e');
      
      return BleOperationResult.error(
        uuid: uuid,
        message: e.toString(),
      );
    }
  }

  /// Get all known characteristics and their capabilities
  Future<Map<String, Map<String, dynamic>>> getAvailableCharacteristics() async {
    return {
      // Authentication Service
      BleConstants.deviceChallengeUuid: {
        'name': 'Device Challenge',
        'description': 'Device sends random challenge to app (Phase 1)',
        'canRead': true,
        'canWrite': false,
        'service': 'Authentication',
      },
      BleConstants.appResponseUuid: {
        'name': 'App Response',
        'description': 'App sends HMAC response to device challenge (Phase 1)',
        'canRead': false,
        'canWrite': true,
        'service': 'Authentication',
      },
      BleConstants.appChallengeUuid: {
        'name': 'App Challenge',
        'description': 'App sends random challenge to device (Phase 2)',
        'canRead': false,
        'canWrite': true,
        'service': 'Authentication',
      },
      BleConstants.deviceResponseUuid: {
        'name': 'Device Response',
        'description': 'Device sends HMAC response to app challenge (Phase 2)',
        'canRead': true,
        'canWrite': false,
        'service': 'Authentication',
      },
      BleConstants.authStatusUuid: {
        'name': 'Auth Status',
        'description': 'Authentication progress (0=none, 1=app auth, 2=full auth)',
        'canRead': true,
        'canWrite': false,
        'service': 'Authentication',
      },
      
      // Standard BLE
      BleConstants.batteryLevelUuid.toUpperCase(): {
        'name': 'Battery Level',
        'description': 'Device battery level percentage (0-100%)',
        'canRead': true,
        'canWrite': false,
        'service': 'Standard BLE',
      },
      BleConstants.deviceNameUuid.toUpperCase(): {
        'name': 'Device Name',
        'description': 'BLE device name identifier',
        'canRead': true,
        'canWrite': true,
        'service': 'Standard BLE',
      },
      
      // Custom Management
      BleConstants.nameChangeUuid: {
        'name': 'Name Change',
        'description': 'Change device display name',
        'canRead': true,
        'canWrite': true,
        'service': 'Custom Management',
      },
      BleConstants.sleepTimeUuid: {
        'name': 'Sleep Time',
        'description': 'Configure device sleep/idle timeout',
        'canRead': true,
        'canWrite': true,
        'service': 'Custom Management',
      },
    };
  }

  /// Check if a characteristic is available on the connected device
  Future<bool> isCharacteristicAvailable(String uuid) async {
    return _characteristics.containsKey(uuid.toUpperCase());
  }

  /// Get the actual capabilities of a characteristic from the device
  Future<Map<String, bool>> getCharacteristicCapabilities(String uuid) async {
    final characteristic = _characteristics[uuid.toUpperCase()];
    if (characteristic == null) {
      return {'read': false, 'write': false, 'notify': false};
    }
    
    return {
      'read': characteristic.properties.read,
      'write': characteristic.properties.write || characteristic.properties.writeWithoutResponse,
      'notify': characteristic.properties.notify || characteristic.properties.indicate,
    };
  }

  /// Cleanup testing session
  Future<void> cleanup() async {
    LoggerService.info('BleTestingDataSource: Cleaning up');
    _connectedDevice = null;
    _characteristics.clear();
  }

  /// Discover all available characteristics on the device
  Future<void> _discoverAllCharacteristics() async {
    if (_connectedDevice == null) return;
    
    LoggerService.info('BleTestingDataSource: Discovering characteristics');
    
    final services = await _connectedDevice!.discoverServices();
    LoggerService.info('BleTestingDataSource: Found ${services.length} services');
    
    _characteristics.clear();
    
    for (final service in services) {
      LoggerService.debug('BleTestingDataSource: Service ${service.serviceUuid}');
      
      for (final characteristic in service.characteristics) {
        final uuid = characteristic.characteristicUuid.toString().toUpperCase();
        _characteristics[uuid] = characteristic;
        LoggerService.debug('BleTestingDataSource: Characteristic $uuid');
      }
    }
    
    LoggerService.info('BleTestingDataSource: Found ${_characteristics.length} characteristics');
  }

  /// Helper methods for data conversion
  String _bytesToHex(List<int> bytes) {
    if (bytes.isEmpty) return 'Empty';
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();
  }

  String _tryDecodeAsString(List<int> bytes) {
    try {
      // Try to decode as UTF-8 string
      final string = String.fromCharCodes(bytes);
      // Check if it contains only printable ASCII characters
      if (string.runes.every((rune) => rune >= 32 && rune <= 126)) {
        return string;
      }
    } catch (e) {
      // Ignore decode errors
    }
    return '';
  }

  List<int> _parseWriteValue(String value) {
    // Try to parse as hex string first
    if (value.length % 2 == 0 && RegExp(r'^[0-9A-Fa-f]+$').hasMatch(value)) {
      final bytes = <int>[];
      for (int i = 0; i < value.length; i += 2) {
        final hex = value.substring(i, i + 2);
        bytes.add(int.parse(hex, radix: 16));
      }
      return bytes;
    }
    
    // Otherwise treat as string
    return value.codeUnits;
  }

  /// Get the actual connected BluetoothDevice from the system
  BluetoothDevice? _getConnectedBluetoothDevice(String deviceId) {
    try {
      // First, try to find in system's connected devices (most reliable)
      final connectedDevices = FlutterBluePlus.connectedDevices;
      LoggerService.info('BleTestingDataSource: Looking for device $deviceId in ${connectedDevices.length} connected devices');
      
      for (final device in connectedDevices) {
        final currentDeviceId = device.remoteId.toString();
        LoggerService.debug('BleTestingDataSource: Checking device $currentDeviceId (connected: ${device.isConnected})');
        
        if (currentDeviceId == deviceId) {
          LoggerService.info('BleTestingDataSource: Found connected device $deviceId (isConnected: ${device.isConnected})');
          return device;
        }
      }
      
      LoggerService.warning('BleTestingDataSource: Device $deviceId not found in connected devices list');
      
      // Debug: List all connected device IDs
      final deviceIds = connectedDevices.map((d) => d.remoteId.toString()).toList();
      LoggerService.info('BleTestingDataSource: Available connected device IDs: $deviceIds');
      
      // Fallback: Try creating device from ID and check if it's actually connected
      LoggerService.info('BleTestingDataSource: Trying fallback - creating device from ID');
      final fallbackDevice = BluetoothDevice.fromId(deviceId);
      LoggerService.info('BleTestingDataSource: Fallback device isConnected: ${fallbackDevice.isConnected}');
      
      if (fallbackDevice.isConnected) {
        LoggerService.info('BleTestingDataSource: Fallback device is connected, using it');
        return fallbackDevice;
      }
      
      return null;
      
    } catch (e) {
      LoggerService.error('BleTestingDataSource: Failed to get device $deviceId: $e');
      return null;
    }
  }
}