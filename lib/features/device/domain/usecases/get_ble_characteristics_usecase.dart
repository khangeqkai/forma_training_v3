import '../repositories/ble_testing_repository.dart';

/// Use case for getting available BLE characteristics
class GetBleCharacteristicsUseCase {
  final BleTestingRepository _repository;
  
  const GetBleCharacteristicsUseCase(this._repository);
  
  /// Get all available characteristics for the connected device
  Future<Map<String, Map<String, dynamic>>> call() async {
    return await _repository.getAvailableCharacteristics();
  }
}