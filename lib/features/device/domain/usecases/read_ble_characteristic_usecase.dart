import '../entities/ble_testing_state.dart';
import '../repositories/ble_testing_repository.dart';

/// Use case for reading BLE characteristics
class ReadBleCharacteristicUseCase {
  final BleTestingRepository _repository;
  
  const ReadBleCharacteristicUseCase(this._repository);
  
  /// Read a characteristic by UUID and return the result
  Future<BleOperationResult> call(String uuid) async {
    final result = await _repository.readCharacteristic(uuid);
    
    return result;
  }
}