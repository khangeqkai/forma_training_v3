import '../entities/ble_testing_state.dart';
import '../repositories/ble_testing_repository.dart';

/// Use case for writing to BLE characteristics
class WriteBleCharacteristicUseCase {
  final BleTestingRepository _repository;
  
  const WriteBleCharacteristicUseCase(this._repository);
  
  /// Write a value to a characteristic by UUID and return the result
  Future<BleOperationResult> call(String uuid, String value) async {
    final result = await _repository.writeCharacteristic(uuid, value);
    
    return result;
  }
}