import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../domain/entities/discovered_characteristic_entity.dart';

/// Service for managing BLE device connections and characteristic discovery
class BleConnectionService {
  BluetoothDevice? _connectedDevice;
  final Map<String, BluetoothCharacteristic> _characteristics = {};

  /// The device the last initialisation chose; a reconnect returns to it.
  String? _deviceId;

  /// Set while a training stream is open on [_deviceId]: the service is
  /// shared, so pointing it at another device would move the session.
  bool _sessionActive = false;

  /// The device a training stream is open on, if any.
  String? get sessionDeviceId => _sessionActive ? _deviceId : null;

  /// Called by the training stream when it opens and closes.
  void markSessionActive(bool active) => _sessionActive = active;

  /// Initialize connection with a connected device. Throws [StateError]
  /// while a training stream is open on a different device.
  Future<void> initializeWithDevice(String deviceId) async {
    if (_sessionActive && _deviceId != null && _deviceId != deviceId) {
      throw StateError(
          'A training session is using device $_deviceId; finish it before using $deviceId');
    }
    try {
      // Checked before the service points at it: a failed initialisation
      // leaves the earlier device in place
      final device = _getConnectedBluetoothDevice(deviceId);

      if (device == null) {
        throw Exception('Device $deviceId not found in connected devices');
      }

      if (!device.isConnected) {
        throw Exception('Device $deviceId is not connected');
      }

      _connectedDevice = device;
      _deviceId = deviceId;
      await _discoverAllCharacteristics();
    } catch (e) {
      throw Exception('Failed to initialize connection: ${e.toString()}');
    }
  }

  /// The device the service points at now.
  String? get deviceId => _deviceId;

  /// Points the service at [deviceId] unless it already is. The service is
  /// shared, so a read or write meant for one device calls this first: another
  /// device's initialisation may have moved it. Throws [StateError] while a
  /// training stream is open on a different device.
  Future<void> ensureDevice(String deviceId) async {
    if (_deviceId == deviceId && isConnected) return;
    await initializeWithDevice(deviceId);
  }

  /// Discover all available characteristics on the connected device
  Future<List<DiscoveredCharacteristicEntity>> discoverCharacteristics(
      String deviceId) async {
    if (_connectedDevice == null ||
        _connectedDevice!.remoteId.toString() != deviceId) {
      throw Exception('Device $deviceId not connected or not initialized');
    }

    final discoveredCharacteristics = <DiscoveredCharacteristicEntity>[];

    try {
      final services = await _connectedDevice!.discoverServices();

      for (final service in services) {
        final serviceUuid = service.serviceUuid.toString().toUpperCase();

        for (final characteristic in service.characteristics) {
          final charUuid =
              characteristic.characteristicUuid.toString().toUpperCase();

          final properties = <CharacteristicProperty>[];
          if (characteristic.properties.read) {
            properties.add(const CharacteristicProperty.read());
          }
          if (characteristic.properties.write) {
            properties.add(const CharacteristicProperty.write());
          }
          if (characteristic.properties.writeWithoutResponse) {
            properties.add(const CharacteristicProperty.writeWithoutResponse());
          }
          if (characteristic.properties.notify) {
            properties.add(const CharacteristicProperty.notify());
          }
          if (characteristic.properties.indicate) {
            properties.add(const CharacteristicProperty.indicate());
          }
          if (characteristic.properties.broadcast) {
            properties.add(const CharacteristicProperty.broadcast());
          }
          if (characteristic.properties.extendedProperties) {
            properties.add(const CharacteristicProperty.extendedProperties());
          }

          final discoveredChar = DiscoveredCharacteristicEntity(
            uuid: charUuid,
            serviceUuid: serviceUuid,
            properties: properties,
          );

          discoveredCharacteristics.add(discoveredChar);
        }
      }

      return discoveredCharacteristics;
    } catch (e) {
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
      'write': characteristic.properties.write ||
          characteristic.properties.writeWithoutResponse,
      'notify': characteristic.properties.notify ||
          characteristic.properties.indicate,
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

  /// Re-attach to the device chosen last, once it is connected again. Never
  /// picks another Forma device: that would move a session to the wrong
  /// device.
  Future<void> reconnectToLastDevice() async {
    final deviceId = _deviceId;
    if (deviceId == null) {
      throw StateError('No device has been chosen for this session');
    }
    try {
      final device = _getConnectedBluetoothDevice(deviceId);
      if (device == null || !device.isConnected) return;
      _connectedDevice = device;
      await _discoverAllCharacteristics();
    } catch (e) {
      // Don't swallow: a service-discovery failure on a found device would
      // otherwise leave it "connected" with no characteristics, masking the
      // real cause as a later "characteristic not found". Propagate it.
      throw Exception('Failed to reconnect to Forma device: ${e.toString()}');
    }
  }

  /// Cleanup connection resources
  Future<void> cleanup() async {
    if (_connectedDevice == null || !_connectedDevice!.isConnected) {
      _characteristics.clear();
      _connectedDevice = null;
    }
  }

  /// Discover all available characteristics on the device
  Future<void> _discoverAllCharacteristics() async {
    if (_connectedDevice == null) return;

    final services = await _connectedDevice!.discoverServices();

    _characteristics.clear();

    for (final service in services) {
      for (final characteristic in service.characteristics) {
        final uuid = characteristic.characteristicUuid.toString().toUpperCase();
        _characteristics[uuid] = characteristic;
      }
    }
  }

  /// Get the actual connected BluetoothDevice from the system
  BluetoothDevice? _getConnectedBluetoothDevice(String deviceId) {
    try {
      final connectedDevices = FlutterBluePlus.connectedDevices;

      for (final device in connectedDevices) {
        final currentDeviceId = device.remoteId.toString();

        if (currentDeviceId == deviceId) {
          return device;
        }
      }

      final fallbackDevice = BluetoothDevice.fromId(deviceId);

      if (fallbackDevice.isConnected) {
        return fallbackDevice;
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
