import 'dart:typed_data';
import '../../domain/entities/ble_testing_state.dart';
import '../../domain/entities/discovered_characteristic_entity.dart';
import '../../domain/repositories/ble_testing_repository.dart';
import '../datasources/ble_testing_datasource.dart';

/// Implementation of BLE testing repository
/// Delegates to BLE testing data source for actual bluetooth operations
class BleTestingRepositoryImpl implements BleTestingRepository {
  final BleTestingDataSource _dataSource;

  const BleTestingRepositoryImpl(this._dataSource);

  @override
  Future<void> initializeWithDevice(String deviceId) async {
    await _dataSource.initializeWithDevice(deviceId);
  }

  @override
  Future<void> ensureDevice(String deviceId) async {
    await _dataSource.ensureDevice(deviceId);
  }

  @override
  Future<BleOperationResult> readCharacteristic(String uuid) async {
    return await _dataSource.readCharacteristic(uuid);
  }

  @override
  Future<BleOperationResult> writeCharacteristic(
      String uuid, String value) async {
    return await _dataSource.writeCharacteristic(uuid, value);
  }

  @override
  Future<BleOperationResult> writeCharacteristicBytes(
      String uuid, Uint8List bytes) async {
    return await _dataSource.writeCharacteristicBytes(uuid, bytes);
  }

  @override
  Future<Map<String, Map<String, dynamic>>>
      getAvailableCharacteristics() async {
    return await _dataSource.getAvailableCharacteristics();
  }

  @override
  Future<bool> isCharacteristicAvailable(String uuid) async {
    return await _dataSource.isCharacteristicAvailable(uuid);
  }

  @override
  Future<Map<String, bool>> getCharacteristicCapabilities(String uuid) async {
    return await _dataSource.getCharacteristicCapabilities(uuid);
  }

  @override
  Future<List<DiscoveredCharacteristicEntity>> discoverCharacteristics(
      String deviceId) async {
    return await _dataSource.discoverCharacteristics(deviceId);
  }

  @override
  Future<void> cleanup() async {
    await _dataSource.cleanup();
  }
}
