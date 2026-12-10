import 'dart:async';
import 'dart:typed_data';
import '../../domain/entities/ble_testing_state.dart';
import '../../domain/entities/discovered_characteristic_entity.dart';
import '../../domain/entities/calibration_entity.dart';
import '../services/ble_connection_service.dart';
import '../services/ble_characteristic_operations_service.dart';
import '../services/ble_data_formatter.dart';
import '../services/ble_training_mode_service.dart';
import '../services/ble_calibration_service.dart';

/// Data source for BLE testing operations
/// Orchestrates BLE operations through specialized services
class BleTestingDataSource {
  late final BleConnectionService _connectionService;
  late final BleCharacteristicOperationsService _operationsService;
  late final BleTrainingModeService _trainingService;
  late final BleCalibrationService _calibrationService;

  BleTestingDataSource() {
    _connectionService = BleConnectionService();
    _operationsService = BleCharacteristicOperationsService(
      _connectionService,
      BleDataFormatter(),
    );
    _trainingService = BleTrainingModeService(_connectionService);
    _calibrationService = BleCalibrationService(_connectionService);
  }

  /// Initialize testing session with a connected device
  Future<void> initializeWithDevice(String deviceId) async {
    return _connectionService.initializeWithDevice(deviceId);
  }

  /// Point the shared connection at [deviceId] unless it already is
  Future<void> ensureDevice(String deviceId) =>
      _connectionService.ensureDevice(deviceId);

  /// Read a characteristic by UUID
  Future<BleOperationResult> readCharacteristic(String uuid) async {
    return _operationsService.readCharacteristic(uuid);
  }

  /// Write to a characteristic by UUID
  Future<BleOperationResult> writeCharacteristic(
      String uuid, String value) async {
    return _operationsService.writeCharacteristic(uuid, value);
  }

  /// Write byte array to a characteristic by UUID
  Future<BleOperationResult> writeCharacteristicBytes(
      String uuid, Uint8List bytes) async {
    return _operationsService.writeCharacteristicBytes(uuid, bytes);
  }

  /// Get all known characteristics and their capabilities
  Future<Map<String, Map<String, dynamic>>>
      getAvailableCharacteristics() async {
    return _operationsService.getAvailableCharacteristics();
  }

  /// Check if a characteristic is available on the connected device
  Future<bool> isCharacteristicAvailable(String uuid) async {
    return _connectionService.isCharacteristicAvailable(uuid);
  }

  /// Get the actual capabilities of a characteristic from the device
  Future<Map<String, bool>> getCharacteristicCapabilities(String uuid) async {
    return _connectionService.getCharacteristicCapabilities(uuid);
  }

  /// Discover all available characteristics on the connected device
  Future<List<DiscoveredCharacteristicEntity>> discoverCharacteristics(
      String deviceId) async {
    return _connectionService.discoverCharacteristics(deviceId);
  }

  /// Cleanup testing session
  Future<void> cleanup() async {
    await _connectionService.cleanup();
  }

  /// Enable notifications for training data stream
  Future<void> enableTrainingDataNotifications(
      Function(List<int>) onDataReceived) async {
    return _trainingService.enableTrainingDataNotifications(onDataReceived);
  }

  /// Disable notifications for training data stream
  Future<void> disableTrainingDataNotifications() async {
    return _trainingService.disableTrainingDataNotifications();
  }

  /// Check if training characteristics are available
  bool hasTrainingCharacteristics() {
    return _trainingService.hasTrainingCharacteristics();
  }

  // Calibration-specific methods

  /// Start tare calibration phase (remove all weight)
  Future<void> startTareCalibration() async {
    return _calibrationService.startTareCalibration();
  }

  /// Start calibration phase with known weight
  Future<void> startWeightCalibration(double weightKg) async {
    return _calibrationService.startWeightCalibration(weightKg);
  }

  /// Subscribe to calibration status notifications
  Future<StreamSubscription<List<int>>> subscribeToCalibrationStatus(
      Function(CalibrationStatus) onStatusChanged,
      {void Function(Object error)? onError}) async {
    return _calibrationService.subscribeToCalibrationStatus(onStatusChanged,
        onError: onError);
  }

  /// Read calibration data (16-byte packet)
  Future<CalibrationData> readCalibrationData() async {
    return _calibrationService.readCalibrationData();
  }

  /// Check if device has calibration characteristics
  bool hasCalibrationCharacteristics() {
    return _calibrationService.hasCalibrationCharacteristics();
  }
}
