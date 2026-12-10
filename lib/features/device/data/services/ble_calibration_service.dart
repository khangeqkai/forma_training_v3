import 'dart:async';
import 'dart:typed_data';
import '../../core/ble_constants.dart';
import '../../domain/entities/calibration_entity.dart';
import 'ble_connection_service.dart';

/// Service for managing BLE calibration operations
class BleCalibrationService {
  final BleConnectionService _connectionService;

  BleCalibrationService(this._connectionService);

  /// Start tare calibration phase (remove all weight)
  Future<void> startTareCalibration() async {
    if (!_connectionService.isConnected) {
      throw Exception('Device not connected for calibration');
    }

    final characteristic = _connectionService
        .getCharacteristic(BleConstants.calibrationCommandUuid);
    if (characteristic == null) {
      throw Exception('Calibration command characteristic not found');
    }

    if (!characteristic.properties.write) {
      throw Exception(
          'Calibration command characteristic does not support writing');
    }

    try {
      // Send tare command [0x01]
      await characteristic.write([BleConstants.calibrationStartTare]);
    } catch (e) {
      rethrow;
    }
  }

  /// Start calibration phase with known weight
  Future<void> startWeightCalibration(double weightKg) async {
    if (!_connectionService.isConnected) {
      throw Exception('Device not connected for calibration');
    }

    // Validate weight range
    if (weightKg < BleConstants.calibrationMinWeight ||
        weightKg > BleConstants.calibrationMaxWeight) {
      throw Exception(
          'Weight ${weightKg}kg is outside valid range (${BleConstants.calibrationMinWeight}-${BleConstants.calibrationMaxWeight}kg)');
    }

    final characteristic = _connectionService
        .getCharacteristic(BleConstants.calibrationCommandUuid);
    if (characteristic == null) {
      throw Exception('Calibration command characteristic not found');
    }

    if (!characteristic.properties.write) {
      throw Exception(
          'Calibration command characteristic does not support writing');
    }

    try {
      // Convert weight to IEEE 754 float bytes (little-endian)
      final buffer = ByteData(4);
      buffer.setFloat32(0, weightKg, Endian.little);
      final weightBytes = buffer.buffer.asUint8List();

      // Create calibration command [0x02, weight_byte1, weight_byte2, weight_byte3, weight_byte4]
      final command = [
        BleConstants.calibrationStartCalibration,
        ...weightBytes
      ];

      await characteristic.write(command);
    } catch (e) {
      rethrow;
    }
  }

  /// Subscribe to calibration status notifications
  Future<StreamSubscription<List<int>>> subscribeToCalibrationStatus(
      Function(CalibrationStatus) onStatusChanged,
      {void Function(Object error)? onError}) async {
    if (!_connectionService.isConnected) {
      throw Exception('Device not connected for calibration status');
    }

    final characteristic = _connectionService
        .getCharacteristic(BleConstants.calibrationStatusUuid);
    if (characteristic == null) {
      throw Exception('Calibration status characteristic not found');
    }

    if (!characteristic.properties.notify) {
      throw Exception(
          'Calibration status characteristic does not support notifications');
    }

    try {
      // Enable notifications
      await characteristic.setNotifyValue(true);

      // Listen for status updates
      final subscription = characteristic.onValueReceived.listen(
        (data) {
          if (data.isNotEmpty) {
            final statusCode = data[0];
            final status = CalibrationStatus.fromCode(statusCode);
            onStatusChanged(status);
          }
        },
        onError: (error) => onError?.call(error),
      );

      return subscription;
    } catch (e) {
      rethrow;
    }
  }

  /// Read calibration data (16-byte packet)
  Future<CalibrationData> readCalibrationData() async {
    if (!_connectionService.isConnected) {
      throw Exception('Device not connected for calibration data');
    }

    final characteristic =
        _connectionService.getCharacteristic(BleConstants.calibrationDataUuid);
    if (characteristic == null) {
      throw Exception('Calibration data characteristic not found');
    }

    if (!characteristic.properties.read) {
      throw Exception(
          'Calibration data characteristic does not support reading');
    }

    try {
      final data = await characteristic.read();

      if (data.length != BleConstants.calibrationDataLength) {
        throw Exception(
            'Invalid calibration data length: expected ${BleConstants.calibrationDataLength}, got ${data.length}');
      }

      // Parse 16-byte calibration data packet
      final buffer = ByteData.sublistView(Uint8List.fromList(data));

      // Bytes 0-3: Zero offset (int32)
      final zeroOffset = buffer.getInt32(0, Endian.little);

      // Bytes 4-7: Calibrated weight (float)
      final calibratedWeight = buffer.getFloat32(4, Endian.little);

      // Bytes 8-11: Raw reading (int32)
      final rawReading = buffer.getInt32(8, Endian.little);

      // Bytes 12-15: Calibration factor (float)
      final calibrationFactor = buffer.getFloat32(12, Endian.little);

      final calibrationData = CalibrationData(
        zeroOffset: zeroOffset,
        calibratedWeight: calibratedWeight,
        rawReading: rawReading,
        calibrationFactor: calibrationFactor,
      );

      return calibrationData;
    } catch (e) {
      rethrow;
    }
  }

  /// Check if device has calibration characteristics
  bool hasCalibrationCharacteristics() {
    final commandUuid = BleConstants.calibrationCommandUuid.toUpperCase();
    final statusUuid = BleConstants.calibrationStatusUuid.toUpperCase();
    final dataUuid = BleConstants.calibrationDataUuid.toUpperCase();

    final hasCommand =
        _connectionService.isCharacteristicAvailable(commandUuid);
    final hasStatus = _connectionService.isCharacteristicAvailable(statusUuid);
    final hasData = _connectionService.isCharacteristicAvailable(dataUuid);

    return hasCommand && hasStatus && hasData;
  }
}
