import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/discovered_characteristic_entity.dart';

/// Service for managing BLE device connections and characteristic discovery
class BleConnectionService {
  BluetoothDevice? _connectedDevice;
  final Map<String, BluetoothCharacteristic> _characteristics = {};

  /// Initialize connection with a connected device
  Future<void> initializeWithDevice(String deviceId) async {
    final stopwatch = LoggerService.startPerformanceTracking('ble_connection_init', feature: 'device');
    
    LoggerService.logAction(
      action: 'ble_connection_init',
      feature: 'device',
      result: 'initiated',
      context: {'device_id': deviceId},
    );
    
    try {
      _connectedDevice = _getConnectedBluetoothDevice(deviceId);
      
      if (_connectedDevice == null) {
        LoggerService.logError(
          action: 'ble_connection_init',
          feature: 'device',
          errorMessage: 'Device not found in connected devices',
          context: {
            'device_id': deviceId,
            'performance_ms': stopwatch.elapsedMilliseconds,
          },
        );
        throw Exception('Device $deviceId not found in connected devices');
      }
      
      if (!_connectedDevice!.isConnected) {
        LoggerService.logError(
          action: 'ble_connection_init',
          feature: 'device',
          errorMessage: 'Device is not connected',
          context: {
            'device_id': deviceId,
            'performance_ms': stopwatch.elapsedMilliseconds,
          },
        );
        throw Exception('Device $deviceId is not connected');
      }
      
      await _discoverAllCharacteristics();
      
      LoggerService.logAction(
        action: 'ble_connection_init',
        feature: 'device',
        result: 'success',
        context: {
          'device_id': deviceId,
          'characteristics_count': _characteristics.length,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
    } catch (e) {
      LoggerService.logError(
        action: 'ble_connection_init',
        feature: 'device',
        errorMessage: 'Initialization failed',
        error: e,
        context: {
          'device_id': deviceId,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      throw Exception('Failed to initialize connection: ${e.toString()}');
    }
  }

  /// Discover all available characteristics on the connected device
  Future<List<DiscoveredCharacteristicEntity>> discoverCharacteristics(String deviceId) async {
    LoggerService.info('BleConnectionService: Discovering characteristics for device $deviceId');
    
    if (_connectedDevice == null || _connectedDevice!.remoteId.toString() != deviceId) {
      throw Exception('Device $deviceId not connected or not initialized');
    }
    
    final discoveredCharacteristics = <DiscoveredCharacteristicEntity>[];
    
    try {
      final services = await _connectedDevice!.discoverServices();
      LoggerService.info('BleConnectionService: Found ${services.length} services for discovery');
      
      for (final service in services) {
        final serviceUuid = service.serviceUuid.toString().toUpperCase();
        LoggerService.debug('BleConnectionService: Processing service $serviceUuid');
        
        for (final characteristic in service.characteristics) {
          final charUuid = characteristic.characteristicUuid.toString().toUpperCase();
          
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
          LoggerService.debug('BleConnectionService: Added characteristic $charUuid with ${properties.length} properties');
        }
      }
      
      LoggerService.info('BleConnectionService: Discovery completed - found ${discoveredCharacteristics.length} characteristics');
      return discoveredCharacteristics;
      
    } catch (e) {
      LoggerService.error('BleConnectionService: Failed to discover characteristics - $e');
      throw Exception('Failed to discover device characteristics: $e');
    }
  }

  /// Check if a characteristic is available on the connected device
  bool isCharacteristicAvailable(String uuid) {
    return _characteristics.containsKey(uuid.toUpperCase());
  }

  /// Get the actual capabilities of a characteristic from the device
  Map<String, bool> getCharacteristicCapabilities(String uuid) {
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

  /// Get characteristic by UUID
  BluetoothCharacteristic? getCharacteristic(String uuid) {
    return _characteristics[uuid.toUpperCase()];
  }

  /// Get connected device
  BluetoothDevice? get connectedDevice => _connectedDevice;

  /// Check if device is connected
  bool get isConnected => _connectedDevice?.isConnected ?? false;

  /// Get characteristics count
  int get characteristicsCount => _characteristics.length;

  /// Reconnect to any available Forma device
  Future<void> reconnectToFormaDevice() async {
    try {
      final connectedDevices = FlutterBluePlus.connectedDevices;
      LoggerService.info('BleConnectionService: Found ${connectedDevices.length} connected devices');
      
      for (final device in connectedDevices) {
        LoggerService.info('BleConnectionService: Checking device: ${device.platformName} (${device.remoteId})');
        
        if (device.platformName.startsWith(BleConstants.formaDevicePrefix)) {
          LoggerService.info('BleConnectionService: Found Forma device: ${device.platformName}');
          _connectedDevice = device;
          
          await _discoverAllCharacteristics();
          
          LoggerService.info('BleConnectionService: Successfully reconnected to Forma device');
          return;
        }
      }
      
      LoggerService.warning('BleConnectionService: No Forma devices found in connected devices');
      
    } catch (e) {
      LoggerService.error('BleConnectionService: Failed to reconnect to Forma device - $e');
    }
  }

  /// Cleanup connection resources
  Future<void> cleanup() async {
    LoggerService.info('BleConnectionService: Cleaning up');
    if (_connectedDevice == null || !_connectedDevice!.isConnected) {
      LoggerService.info('BleConnectionService: Device disconnected, clearing characteristics');
      _characteristics.clear();
      _connectedDevice = null;
    } else {
      LoggerService.info('BleConnectionService: Device still connected, keeping characteristics');
    }
  }

  /// Discover all available characteristics on the device
  Future<void> _discoverAllCharacteristics() async {
    if (_connectedDevice == null) return;
    
    LoggerService.info('BleConnectionService: Discovering characteristics');
    
    final services = await _connectedDevice!.discoverServices();
    LoggerService.info('BleConnectionService: Found ${services.length} services');
    
    _characteristics.clear();
    
    for (final service in services) {
      LoggerService.debug('BleConnectionService: Service ${service.serviceUuid}');
      
      for (final characteristic in service.characteristics) {
        final uuid = characteristic.characteristicUuid.toString().toUpperCase();
        _characteristics[uuid] = characteristic;
        LoggerService.debug('BleConnectionService: Characteristic $uuid');
      }
    }
    
    LoggerService.info('BleConnectionService: Found ${_characteristics.length} characteristics');
  }

  /// Get the actual connected BluetoothDevice from the system
  BluetoothDevice? _getConnectedBluetoothDevice(String deviceId) {
    try {
      final connectedDevices = FlutterBluePlus.connectedDevices;
      LoggerService.info('BleConnectionService: Looking for device $deviceId in ${connectedDevices.length} connected devices');
      
      for (final device in connectedDevices) {
        final currentDeviceId = device.remoteId.toString();
        LoggerService.debug('BleConnectionService: Checking device $currentDeviceId (connected: ${device.isConnected})');
        
        if (currentDeviceId == deviceId) {
          LoggerService.info('BleConnectionService: Found connected device $deviceId (isConnected: ${device.isConnected})');
          return device;
        }
      }
      
      LoggerService.warning('BleConnectionService: Device $deviceId not found in connected devices list');
      
      final deviceIds = connectedDevices.map((d) => d.remoteId.toString()).toList();
      LoggerService.info('BleConnectionService: Available connected device IDs: $deviceIds');
      
      LoggerService.info('BleConnectionService: Trying fallback - creating device from ID');
      final fallbackDevice = BluetoothDevice.fromId(deviceId);
      LoggerService.info('BleConnectionService: Fallback device isConnected: ${fallbackDevice.isConnected}');
      
      if (fallbackDevice.isConnected) {
        LoggerService.info('BleConnectionService: Fallback device is connected, using it');
        return fallbackDevice;
      }
      
      return null;
      
    } catch (e) {
      LoggerService.error('BleConnectionService: Failed to get device $deviceId: $e');
      return null;
    }
  }
}