import '../repositories/ble_testing_repository.dart';

/// Use case for initializing BLE testing session with a device
class InitializeBleTestingUseCase {
  final BleTestingRepository _repository;
  
  const InitializeBleTestingUseCase(this._repository);
  
  /// Initialize testing session with the given device ID
  Future<void> call(String deviceId) async {
    await _repository.initializeWithDevice(deviceId);
  }
}