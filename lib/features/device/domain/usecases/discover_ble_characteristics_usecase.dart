import '../entities/discovered_characteristic_entity.dart';
import '../repositories/ble_testing_repository.dart';

class DiscoverBleCharacteristicsUseCase {
  final BleTestingRepository _repository;

  DiscoverBleCharacteristicsUseCase(this._repository);

  Future<List<DiscoveredCharacteristicEntity>> call(String deviceId) async {
    return await _repository.discoverCharacteristics(deviceId);
  }
}