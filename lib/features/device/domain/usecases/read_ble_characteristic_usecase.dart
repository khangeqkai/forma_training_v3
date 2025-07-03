import '../../../../core/services/logger_service.dart';
import '../entities/ble_testing_state.dart';
import '../repositories/ble_testing_repository.dart';

/// Use case for reading BLE characteristics
class ReadBleCharacteristicUseCase {
  final BleTestingRepository _repository;
  
  const ReadBleCharacteristicUseCase(this._repository);
  
  /// Read a characteristic by UUID and return the result
  Future<BleOperationResult> call(String uuid) async {
    final stopwatch = LoggerService.startPerformanceTracking('ble_characteristic_read', feature: 'device');
    
    LoggerService.logSystemAction(
      action: 'ble_characteristic_read',
      feature: 'device',
      context: {'characteristic_uuid': uuid},
      result: 'initiated',
    );

    final result = await _repository.readCharacteristic(uuid);
    
    result.when(
      success: (uuid, value) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'ble_characteristic_read',
          feature: 'device',
          result: 'success',
          context: {
            'characteristic_uuid': uuid,
            'operation_success': true,
            'value_length': value?.length,
          },
        );
        
        LoggerService.logSystemAction(
          action: 'ble_characteristic_read',
          feature: 'device',
          result: 'success',
          context: {
            'characteristic_uuid': uuid,
            'value_length': value?.length ?? 0,
            'value_preview': value != null && value.length > 8 
                ? value.substring(0, 8) 
                : value,
          },
        );
      },
      error: (uuid, message) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'ble_characteristic_read',
          feature: 'device',
          result: 'failed',
          context: {
            'characteristic_uuid': uuid,
            'operation_success': false,
            'error_message': message,
          },
        );
        
        LoggerService.logError(
          action: 'ble_characteristic_read',
          feature: 'device',
          errorMessage: 'Failed to read BLE characteristic',
          context: {
            'characteristic_uuid': uuid,
            'error_message': message,
          },
        );
      },
    );
    
    return result;
  }
}