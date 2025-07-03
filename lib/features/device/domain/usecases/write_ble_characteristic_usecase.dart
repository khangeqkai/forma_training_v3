import '../../../../core/services/logger_service.dart';
import '../entities/ble_testing_state.dart';
import '../repositories/ble_testing_repository.dart';

/// Use case for writing to BLE characteristics
class WriteBleCharacteristicUseCase {
  final BleTestingRepository _repository;
  
  const WriteBleCharacteristicUseCase(this._repository);
  
  /// Write a value to a characteristic by UUID and return the result
  Future<BleOperationResult> call(String uuid, String value) async {
    final stopwatch = LoggerService.startPerformanceTracking('ble_characteristic_write', feature: 'device');
    
    LoggerService.logSystemAction(
      action: 'ble_characteristic_write',
      feature: 'device',
      context: {
        'characteristic_uuid': uuid,
        'value_length': value.length,
        'value_preview': value.length > 20 ? '${value.substring(0, 20)}...' : value,
      },
      result: 'initiated',
    );

    final result = await _repository.writeCharacteristic(uuid, value);
    
    result.when(
      success: (uuid, _) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'ble_characteristic_write',
          feature: 'device',
          result: 'success',
          context: {
            'characteristic_uuid': uuid,
            'operation_success': true,
            'value_length': value.length,
          },
        );
        
        LoggerService.logSystemAction(
          action: 'ble_characteristic_write',
          feature: 'device',
          result: 'success',
          context: {
            'characteristic_uuid': uuid,
            'value_length': value.length,
            'write_completed': true,
          },
        );
      },
      error: (uuid, message) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'ble_characteristic_write',
          feature: 'device',
          result: 'failed',
          context: {
            'characteristic_uuid': uuid,
            'operation_success': false,
            'value_length': value.length,
            'error_message': message,
          },
        );
        
        LoggerService.logError(
          action: 'ble_characteristic_write',
          feature: 'device',
          errorMessage: 'Failed to write BLE characteristic',
          context: {
            'characteristic_uuid': uuid,
            'value_length': value.length,
            'error_message': message,
          },
        );
      },
    );
    
    return result;
  }
}