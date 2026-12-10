import 'dart:typed_data';
import '../entities/ble_testing_state.dart';
import '../entities/discovered_characteristic_entity.dart';

/// Repository interface for BLE testing operations
/// Abstracts BLE characteristic operations for the domain layer
abstract class BleTestingRepository {
  /// Initialize testing session with a connected device
  Future<void> initializeWithDevice(String deviceId);

  /// Point the shared connection at [deviceId] unless it already is. Throws
  /// while a training session holds it on another device.
  Future<void> ensureDevice(String deviceId);

  /// Read a characteristic by UUID
  Future<BleOperationResult> readCharacteristic(String uuid);

  /// Write to a characteristic by UUID
  Future<BleOperationResult> writeCharacteristic(String uuid, String value);

  /// Write byte array to a characteristic by UUID
  Future<BleOperationResult> writeCharacteristicBytes(String uuid, Uint8List bytes);

  /// Get available characteristics for the connected device
  Future<Map<String, Map<String, dynamic>>> getAvailableCharacteristics();

  /// Check if a characteristic is available on the connected device
  Future<bool> isCharacteristicAvailable(String uuid);

  /// Get the actual capabilities of a characteristic from the device
  Future<Map<String, bool>> getCharacteristicCapabilities(String uuid);

  /// Discover all available characteristics on the connected device
  Future<List<DiscoveredCharacteristicEntity>> discoverCharacteristics(
      String deviceId);

  /// Cleanup testing session
  Future<void> cleanup();
}
