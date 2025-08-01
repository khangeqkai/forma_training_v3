import 'dart:async';
import 'dart:typed_data';
import '../../domain/entities/ble_testing_state.dart';
import 'ble_connection_service.dart';
import 'ble_data_formatter.dart';

/// Service for handling BLE characteristic read/write operations
class BleCharacteristicOperationsService {
  final BleConnectionService _connectionService;
  final BleDataFormatter _dataFormatter;

  BleCharacteristicOperationsService(
    this._connectionService,
    this._dataFormatter,
  );

  /// Read a characteristic by UUID
  Future<BleOperationResult> readCharacteristic(String uuid) async {
    if (!_connectionService.isConnected) {
      return BleOperationResult.error(
        uuid: uuid,
        message: 'Device is not connected',
      );
    }

    try {
      final characteristic = _connectionService.getCharacteristic(uuid);
      if (characteristic == null) {
        throw Exception('Characteristic $uuid not found on device');
      }

      if (!characteristic.properties.read) {
        throw Exception('Characteristic $uuid does not support reading');
      }

      final data = await characteristic.read();
      final displayValue = _dataFormatter.formatCharacteristicValue(uuid, data);

      return BleOperationResult.success(
        uuid: uuid,
        value: displayValue,
      );
    } catch (e) {
      return BleOperationResult.error(
        uuid: uuid,
        message: e.toString(),
      );
    }
  }

  /// Write to a characteristic by UUID
  Future<BleOperationResult> writeCharacteristic(
      String uuid, String value) async {
    if (!_connectionService.isConnected) {
      return BleOperationResult.error(
        uuid: uuid,
        message: 'Device is not connected',
      );
    }

    try {
      final characteristic = _connectionService.getCharacteristic(uuid);
      if (characteristic == null) {
        throw Exception('Characteristic $uuid not found on device');
      }

      if (!characteristic.properties.write &&
          !characteristic.properties.writeWithoutResponse) {
        throw Exception('Characteristic $uuid does not support writing');
      }

      final data = _dataFormatter.parseWriteValue(uuid, value);
      await characteristic.write(data);

      return BleOperationResult.success(uuid: uuid);
    } catch (e) {
      return BleOperationResult.error(
        uuid: uuid,
        message: e.toString(),
      );
    }
  }

  /// Write byte array to a characteristic by UUID
  Future<BleOperationResult> writeCharacteristicBytes(
      String uuid, Uint8List bytes) async {
    if (!_connectionService.isConnected) {
      return BleOperationResult.error(
        uuid: uuid,
        message: 'Device is not connected',
      );
    }

    try {
      final characteristic = _connectionService.getCharacteristic(uuid);
      if (characteristic == null) {
        throw Exception('Characteristic $uuid not found on device');
      }

      if (!characteristic.properties.write &&
          !characteristic.properties.writeWithoutResponse) {
        throw Exception('Characteristic $uuid does not support writing');
      }

      await characteristic.write(bytes);

      return BleOperationResult.success(uuid: uuid);
    } catch (e) {
      return BleOperationResult.error(
        uuid: uuid,
        message: e.toString(),
      );
    }
  }

  /// Get all known characteristics and their capabilities
  Future<Map<String, Map<String, dynamic>>>
      getAvailableCharacteristics() async {
    return {
      // Standard BLE
      '2A19': {
        'name': 'Battery Level',
        'description': 'Device battery level percentage (0-100%)',
        'canRead': true,
        'canWrite': false,
        'service': 'Standard BLE',
      },
      '2A00': {
        'name': 'Device Name',
        'description': 'BLE device name identifier',
        'canRead': true,
        'canWrite': true,
        'service': 'Standard BLE',
      },

      // Custom Management
      'namechange': {
        'name': 'Name Change',
        'description': 'Change device display name',
        'canRead': true,
        'canWrite': true,
        'service': 'Custom Management',
      },
      'sleeptime': {
        'name': 'Sleep Time',
        'description': 'Configure device sleep/idle timeout',
        'canRead': true,
        'canWrite': true,
        'service': 'Custom Management',
      },
    };
  }
}
