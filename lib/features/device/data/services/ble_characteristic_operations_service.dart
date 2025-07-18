import 'dart:async';
import '../../../../core/services/logger_service.dart';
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
    final stopwatch = LoggerService.startPerformanceTracking('ble_read_characteristic', feature: 'device');
    
    LoggerService.logAction(
      action: 'ble_read_characteristic',
      feature: 'device',
      result: 'initiated',
      context: {
        'uuid': uuid,
        'device_connected': _connectionService.connectedDevice != null,
        'characteristics_available': _connectionService.characteristicsCount,
      },
    );
    
    if (!_connectionService.isConnected) {
      LoggerService.logError(
        action: 'ble_read_characteristic',
        feature: 'device',
        errorMessage: 'Device not connected',
        context: {
          'uuid': uuid,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      return BleOperationResult.error(
        uuid: uuid,
        message: 'Device is not connected',
      );
    }
    
    try {
      final characteristic = _connectionService.getCharacteristic(uuid);
      if (characteristic == null) {
        LoggerService.logError(
          action: 'ble_read_characteristic',
          feature: 'device',
          errorMessage: 'Characteristic not found',
          context: {
            'uuid': uuid,
            'performance_ms': stopwatch.elapsedMilliseconds,
          },
        );
        throw Exception('Characteristic $uuid not found on device');
      }
      
      if (!characteristic.properties.read) {
        LoggerService.logError(
          action: 'ble_read_characteristic',
          feature: 'device',
          errorMessage: 'Characteristic does not support reading',
          context: {
            'uuid': uuid,
            'properties': {
              'read': characteristic.properties.read,
              'write': characteristic.properties.write,
              'notify': characteristic.properties.notify,
            },
            'performance_ms': stopwatch.elapsedMilliseconds,
          },
        );
        throw Exception('Characteristic $uuid does not support reading');
      }
      
      final data = await characteristic.read();
      final displayValue = _dataFormatter.formatCharacteristicValue(uuid, data);
      
      LoggerService.logAction(
        action: 'ble_read_characteristic',
        feature: 'device',
        result: 'success',
        context: {
          'uuid': uuid,
          'value': displayValue,
          'data_length': data.length,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      return BleOperationResult.success(
        uuid: uuid,
        value: displayValue,
      );
      
    } catch (e) {
      LoggerService.logError(
        action: 'ble_read_characteristic',
        feature: 'device',
        errorMessage: 'Read operation failed',
        error: e,
        context: {
          'uuid': uuid,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      return BleOperationResult.error(
        uuid: uuid,
        message: e.toString(),
      );
    }
  }

  /// Write to a characteristic by UUID
  Future<BleOperationResult> writeCharacteristic(String uuid, String value) async {
    final stopwatch = LoggerService.startPerformanceTracking('ble_write_characteristic', feature: 'device');
    
    LoggerService.logAction(
      action: 'ble_write_characteristic',
      feature: 'device',
      result: 'initiated',
      context: {
        'uuid': uuid,
        'value': value,
        'device_connected': _connectionService.connectedDevice != null,
      },
    );
    
    if (!_connectionService.isConnected) {
      LoggerService.logError(
        action: 'ble_write_characteristic',
        feature: 'device',
        errorMessage: 'Device not connected',
        context: {
          'uuid': uuid,
          'value': value,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      return BleOperationResult.error(
        uuid: uuid,
        message: 'Device is not connected',
      );
    }
    
    try {
      final characteristic = _connectionService.getCharacteristic(uuid);
      if (characteristic == null) {
        LoggerService.logError(
          action: 'ble_write_characteristic',
          feature: 'device',
          errorMessage: 'Characteristic not found',
          context: {
            'uuid': uuid,
            'value': value,
            'performance_ms': stopwatch.elapsedMilliseconds,
          },
        );
        throw Exception('Characteristic $uuid not found on device');
      }
      
      if (!characteristic.properties.write && !characteristic.properties.writeWithoutResponse) {
        LoggerService.logError(
          action: 'ble_write_characteristic',
          feature: 'device',
          errorMessage: 'Characteristic does not support writing',
          context: {
            'uuid': uuid,
            'value': value,
            'properties': {
              'write': characteristic.properties.write,
              'writeWithoutResponse': characteristic.properties.writeWithoutResponse,
            },
            'performance_ms': stopwatch.elapsedMilliseconds,
          },
        );
        throw Exception('Characteristic $uuid does not support writing');
      }
      
      final data = _dataFormatter.parseWriteValue(uuid, value);
      await characteristic.write(data);
      
      LoggerService.logAction(
        action: 'ble_write_characteristic',
        feature: 'device',
        result: 'success',
        context: {
          'uuid': uuid,
          'value': value,
          'data_length': data.length,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      return BleOperationResult.success(uuid: uuid);
      
    } catch (e) {
      LoggerService.logError(
        action: 'ble_write_characteristic',
        feature: 'device',
        errorMessage: 'Write operation failed',
        error: e,
        context: {
          'uuid': uuid,
          'value': value,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      return BleOperationResult.error(
        uuid: uuid,
        message: e.toString(),
      );
    }
  }

  /// Get all known characteristics and their capabilities
  Future<Map<String, Map<String, dynamic>>> getAvailableCharacteristics() async {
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