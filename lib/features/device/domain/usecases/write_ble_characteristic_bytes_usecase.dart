import 'dart:typed_data';
import '../entities/ble_testing_state.dart';
import '../repositories/ble_testing_repository.dart';

/// Use case for writing byte arrays to BLE characteristics
class WriteBleCharacteristicBytesUseCase {
  final BleTestingRepository _repository;
  
  const WriteBleCharacteristicBytesUseCase(this._repository);
  
  /// Write a byte array to a characteristic by UUID and return the result
  Future<BleOperationResult> call(String uuid, Uint8List bytes) async {
    final result = await _repository.writeCharacteristicBytes(uuid, bytes);
    
    return result;
  }
}