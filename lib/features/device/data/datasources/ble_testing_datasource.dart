import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/ble_testing_state.dart';
import '../../domain/entities/discovered_characteristic_entity.dart';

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
      
      // Convert data to appropriate format based on characteristic type
      final displayValue = _formatCharacteristicValue(uuid, data);
      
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
      
      // Convert value to bytes with UUID-specific handling
      final data = _parseWriteValue(uuid, value);
      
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

  /// Discover all available characteristics on the connected device
  Future<List<DiscoveredCharacteristicEntity>> discoverCharacteristics(String deviceId) async {
    LoggerService.info('BleTestingDataSource: Discovering characteristics for device $deviceId');
    
    // Ensure we have the correct device
    if (_connectedDevice == null || _connectedDevice!.remoteId.toString() != deviceId) {
      throw Exception('Device $deviceId not connected or not initialized');
    }
    
    final discoveredCharacteristics = <DiscoveredCharacteristicEntity>[];
    
    try {
      final services = await _connectedDevice!.discoverServices();
      LoggerService.info('BleTestingDataSource: Found ${services.length} services for discovery');
      
      for (final service in services) {
        final serviceUuid = service.serviceUuid.toString().toUpperCase();
        LoggerService.debug('BleTestingDataSource: Processing service $serviceUuid');
        
        for (final characteristic in service.characteristics) {
          final charUuid = characteristic.characteristicUuid.toString().toUpperCase();
          
          // Convert flutter_blue_plus properties to our domain properties
          final properties = <CharacteristicProperty>[];
          if (characteristic.properties.read) properties.add(const CharacteristicProperty.read());
          if (characteristic.properties.write) properties.add(const CharacteristicProperty.write());
          if (characteristic.properties.writeWithoutResponse) properties.add(const CharacteristicProperty.writeWithoutResponse());
          if (characteristic.properties.notify) properties.add(const CharacteristicProperty.notify());
          if (characteristic.properties.indicate) properties.add(const CharacteristicProperty.indicate());
          if (characteristic.properties.broadcast) properties.add(const CharacteristicProperty.broadcast());
          if (characteristic.properties.extendedProperties) properties.add(const CharacteristicProperty.extendedProperties());
          
          final discoveredChar = DiscoveredCharacteristicEntity(
            uuid: charUuid,
            serviceUuid: serviceUuid,
            properties: properties,
          );
          
          discoveredCharacteristics.add(discoveredChar);
          LoggerService.debug('BleTestingDataSource: Added characteristic $charUuid with ${properties.length} properties');
        }
      }
      
      LoggerService.info('BleTestingDataSource: Discovery completed - found ${discoveredCharacteristics.length} characteristics');
      return discoveredCharacteristics;
      
    } catch (e) {
      LoggerService.error('BleTestingDataSource: Failed to discover characteristics - $e');
      throw Exception('Failed to discover device characteristics: $e');
    }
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

  /// Format characteristic value based on its type and UUID
  String _formatCharacteristicValue(String uuid, List<int> data) {
    if (data.isEmpty) return 'Empty';
    
    final upperUuid = uuid.toUpperCase();
    final hexValue = _bytesToHex(data);
    
    // Handle specific characteristic types
    switch (upperUuid) {
      // Device Information Service - String characteristics
      case '2A24': // Model Number String
      case '2A25': // Serial Number String  
      case '2A26': // Firmware Revision String
      case '2A27': // Hardware Revision String
      case '2A28': // Software Revision String
      case '2A29': // Manufacturer Name String
        final stringValue = _decodeString(data);
        return stringValue.isNotEmpty ? '$stringValue (hex: $hexValue)' : 'hex: $hexValue';
      
      // Device Name (Generic Access)
      case '2A00': // Device Name
        final stringValue = _decodeString(data);
        return stringValue.isNotEmpty ? '$stringValue (hex: $hexValue)' : 'hex: $hexValue';
      
      // Battery Level
      case '2A19': // Battery Level
        if (data.isNotEmpty) {
          return '${data[0]}% (hex: $hexValue)';
        }
        return 'hex: $hexValue';
      
      // System ID
      case '2A23': // System ID
        if (data.length >= 8) {
          final manufacturerId = data.sublist(0, 3).reversed.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();
          final oui = data.sublist(5, 8).reversed.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();
          return 'Manufacturer: $manufacturerId, OUI: $oui (hex: $hexValue)';
        }
        return 'hex: $hexValue';
      
      // PnP ID
      case '2A50': // PnP ID
        if (data.length >= 7) {
          final vendorIdSource = data[0] == 1 ? 'Bluetooth SIG' : 'USB IF';
          final vendorId = (data[2] << 8) | data[1];
          final productId = (data[4] << 8) | data[3];
          final productVersion = (data[6] << 8) | data[5];
          return 'Vendor: $vendorId ($vendorIdSource), Product: $productId, Version: $productVersion (hex: $hexValue)';
        }
        return 'hex: $hexValue';
      
      // Appearance
      case '2A01': // Appearance
        if (data.length >= 2) {
          final appearance = (data[1] << 8) | data[0];
          final category = _getAppearanceCategory(appearance);
          return '$category (code: $appearance, hex: $hexValue)';
        }
        return 'hex: $hexValue';
      
      // Connection Parameters
      case '2A04': // Peripheral Preferred Connection Parameters
        if (data.length >= 8) {
          final minInterval = ((data[1] << 8) | data[0]) * 1.25;
          final maxInterval = ((data[3] << 8) | data[2]) * 1.25;
          final latency = (data[5] << 8) | data[4];
          final timeout = ((data[7] << 8) | data[6]) * 10;
          return 'Interval: ${minInterval}ms-${maxInterval}ms, Latency: $latency, Timeout: ${timeout}ms (hex: $hexValue)';
        }
        return 'hex: $hexValue';
      
      // Authentication characteristics (custom Forma)
      case '12345678-1234-1234-1234-123456789AC0': // Device Challenge
      case '12345678-1234-1234-1234-123456789AC1': // App Response
      case '12345678-1234-1234-1234-123456789AC2': // App Challenge
      case '12345678-1234-1234-1234-123456789AC3': // Device Response
        return 'Auth data: $hexValue (${data.length} bytes)';
      
      case '12345678-1234-1234-1234-123456789AC4': // Auth Status
        if (data.isNotEmpty) {
          final status = data[0];
          final statusText = status == 0 ? 'Not authenticated' : 
                           status == 1 ? 'App authenticated' : 
                           status == 2 ? 'Fully authenticated' : 'Unknown';
          return '$statusText (status: $status, hex: $hexValue)';
        }
        return 'hex: $hexValue';
      
      // For all other characteristics, try smart decoding
      default:
        final stringValue = _tryDecodeAsString(data);
        if (stringValue.isNotEmpty) {
          return '$stringValue (hex: $hexValue)';
        }
        
        // If it's a single byte, show as number
        if (data.length == 1) {
          return '${data[0]} (hex: $hexValue)';
        }
        
        // If it's a 2-byte value, show as 16-bit number
        if (data.length == 2) {
          final value = (data[1] << 8) | data[0]; // Little endian
          return '$value (hex: $hexValue)';
        }
        
        // If it's a 4-byte value, show as 32-bit number
        if (data.length == 4) {
          final value = (data[3] << 24) | (data[2] << 16) | (data[1] << 8) | data[0]; // Little endian
          return '$value (hex: $hexValue)';
        }
        
        return 'hex: $hexValue';
    }
  }

  /// Decode string with proper null termination handling
  String _decodeString(List<int> bytes) {
    try {
      // Remove null terminators and trailing nulls
      final cleanBytes = <int>[];
      for (final byte in bytes) {
        if (byte == 0) break; // Stop at first null terminator
        cleanBytes.add(byte);
      }
      
      if (cleanBytes.isEmpty) return '';
      
      // Decode as UTF-8 string
      final string = String.fromCharCodes(cleanBytes);
      
      // Check if it contains only printable characters
      if (string.runes.every((rune) => rune >= 32 && rune <= 126)) {
        return string;
      }
    } catch (e) {
      // Ignore decode errors
    }
    return '';
  }

  /// Get appearance category name from appearance code
  String _getAppearanceCategory(int appearance) {
    final category = (appearance >> 6) & 0x3FF;
    switch (category) {
      case 0: return 'Unknown';
      case 1: return 'Phone';
      case 2: return 'Computer';
      case 3: return 'Watch';
      case 4: return 'Clock';
      case 5: return 'Display';
      case 6: return 'Remote Control';
      case 7: return 'Eye-glasses';
      case 8: return 'Tag';
      case 9: return 'Keyring';
      case 10: return 'Media Player';
      case 11: return 'Barcode Scanner';
      case 12: return 'Thermometer';
      case 13: return 'Heart Rate Sensor';
      case 14: return 'Blood Pressure';
      case 15: return 'Human Interface Device';
      case 16: return 'Glucose Meter';
      case 17: return 'Running Walking Sensor';
      case 18: return 'Cycling';
      case 19: return 'Control Device';
      case 20: return 'Network Device';
      case 21: return 'Sensor';
      case 22: return 'Light Fixtures';
      case 23: return 'Fan';
      case 24: return 'HVAC';
      case 25: return 'Air Conditioning';
      case 26: return 'Humidifier';
      case 27: return 'Heating';
      case 28: return 'Access Control';
      case 29: return 'Motorized Device';
      case 30: return 'Power Device';
      case 31: return 'Light Source';
      default: return 'Category $category';
    }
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

  List<int> _parseWriteValue(String uuid, String value) {
    final upperUuid = uuid.toUpperCase();
    
    // Force string encoding for characteristics that expect text data
    if (_isStringCharacteristic(upperUuid)) {
      return value.codeUnits;
    }
    
    // Handle numeric inputs for characteristics that expect numeric values
    if (_isNumericCharacteristic(upperUuid) && value.isNotEmpty && int.tryParse(value) != null) {
      final numericValue = int.parse(value);
      // For values 0-255, send as single byte (common for sleep time, auth status, etc.)
      if (numericValue >= 0 && numericValue <= 255) {
        return [numericValue];
      }
      // For larger values, convert to little-endian bytes
      if (numericValue <= 65535) {
        return [numericValue & 0xFF, (numericValue >> 8) & 0xFF];
      }
    }
    
    // Try to parse as hex string
    if (value.length % 2 == 0 && RegExp(r'^[0-9A-Fa-f]+$').hasMatch(value)) {
      final bytes = <int>[];
      for (int i = 0; i < value.length; i += 2) {
        final hex = value.substring(i, i + 2);
        bytes.add(int.parse(hex, radix: 16));
      }
      return bytes;
    }
    
    // Otherwise treat as string (convert to UTF-8 bytes)
    return value.codeUnits;
  }
  
  /// Check if characteristic expects string data
  bool _isStringCharacteristic(String uuid) {
    switch (uuid) {
      case BleConstants.nameChangeUuid: // Name Change - always string
      case '2A00': // Device Name - always string
      case '2A24': // Model Number String
      case '2A25': // Serial Number String  
      case '2A26': // Firmware Revision String
      case '2A27': // Hardware Revision String
      case '2A28': // Software Revision String
      case '2A29': // Manufacturer Name String
        return true;
      default:
        return false;
    }
  }
  
  /// Check if characteristic expects numeric data
  bool _isNumericCharacteristic(String uuid) {
    switch (uuid) {
      case BleConstants.sleepTimeUuid: // Sleep Time - single byte (1-30)
      case BleConstants.authStatusUuid: // Auth Status - single byte (0, 1, 2)
      case '2A19': // Battery Level - single byte (0-100)
      case '2A01': // Appearance - 2 bytes
        return true;
      default:
        return false;
    }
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