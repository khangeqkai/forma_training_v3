import 'dart:async';
import 'dart:typed_data';
import '../../../../core/services/logger_service.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/calibration_entity.dart';
import 'ble_connection_service.dart';

/// Service for managing BLE calibration operations
class BleCalibrationService {
  final BleConnectionService _connectionService;

  BleCalibrationService(this._connectionService);

  /// Start tare calibration phase (remove all weight)
  Future<void> startTareCalibration() async {
    LoggerService.info('BleCalibrationService: Starting tare calibration');
    
    if (!_connectionService.isConnected) {
      throw Exception('Device not connected for calibration');
    }
    
    final characteristic = _connectionService.getCharacteristic(BleConstants.calibrationCommandUuid);
    if (characteristic == null) {
      throw Exception('Calibration command characteristic not found');
    }
    
    if (!characteristic.properties.write) {
      throw Exception('Calibration command characteristic does not support writing');
    }
    
    try {
      // Send tare command [0x01]
      await characteristic.write([BleConstants.calibrationStartTare]);
      LoggerService.info('BleCalibrationService: Tare calibration command sent successfully');
    } catch (e) {
      LoggerService.error('BleCalibrationService: Failed to start tare calibration - $e');
      rethrow;
    }
  }
  
  /// Start calibration phase with known weight
  Future<void> startWeightCalibration(double weightKg) async {
    LoggerService.info('BleCalibrationService: Starting weight calibration with ${weightKg}kg');
    
    if (!_connectionService.isConnected) {
      throw Exception('Device not connected for calibration');
    }
    
    // Validate weight range
    if (weightKg < BleConstants.calibrationMinWeight || weightKg > BleConstants.calibrationMaxWeight) {
      throw Exception('Weight ${weightKg}kg is outside valid range (${BleConstants.calibrationMinWeight}-${BleConstants.calibrationMaxWeight}kg)');
    }
    
    final characteristic = _connectionService.getCharacteristic(BleConstants.calibrationCommandUuid);
    if (characteristic == null) {
      throw Exception('Calibration command characteristic not found');
    }
    
    if (!characteristic.properties.write) {
      throw Exception('Calibration command characteristic does not support writing');
    }
    
    try {
      // Convert weight to IEEE 754 float bytes (little-endian)
      final buffer = ByteData(4);
      buffer.setFloat32(0, weightKg, Endian.little);
      final weightBytes = buffer.buffer.asUint8List();
      
      // Create calibration command [0x02, weight_byte1, weight_byte2, weight_byte3, weight_byte4]
      final command = [BleConstants.calibrationStartCalibration, ...weightBytes];
      
      await characteristic.write(command);
      LoggerService.info('BleCalibrationService: Weight calibration command sent successfully');
    } catch (e) {
      LoggerService.error('BleCalibrationService: Failed to start weight calibration - $e');
      rethrow;
    }
  }
  
  /// Subscribe to calibration status notifications
  Future<StreamSubscription<List<int>>> subscribeToCalibrationStatus(
    Function(CalibrationStatus) onStatusChanged
  ) async {
    LoggerService.info('BleCalibrationService: Subscribing to calibration status');
    
    if (!_connectionService.isConnected) {
      throw Exception('Device not connected for calibration status');
    }
    
    final characteristic = _connectionService.getCharacteristic(BleConstants.calibrationStatusUuid);
    if (characteristic == null) {
      throw Exception('Calibration status characteristic not found');
    }
    
    if (!characteristic.properties.notify) {
      throw Exception('Calibration status characteristic does not support notifications');
    }
    
    try {
      // Enable notifications
      await characteristic.setNotifyValue(true);
      
      // Listen for status updates
      final subscription = characteristic.lastValueStream.listen((data) {
        if (data.isNotEmpty) {
          final statusCode = data[0];
          final status = CalibrationStatus.fromCode(statusCode);
          LoggerService.info('BleCalibrationService: Calibration status update: ${status.name} (0x${statusCode.toRadixString(16).padLeft(2, '0')})');
          onStatusChanged(status);
        }
      });
      
      LoggerService.info('BleCalibrationService: Calibration status notifications enabled');
      return subscription;
      
    } catch (e) {
      LoggerService.error('BleCalibrationService: Failed to subscribe to calibration status - $e');
      rethrow;
    }
  }
  
  /// Read calibration data (16-byte packet)
  Future<CalibrationData> readCalibrationData() async {
    LoggerService.info('BleCalibrationService: Reading calibration data');
    
    if (!_connectionService.isConnected) {
      throw Exception('Device not connected for calibration data');
    }
    
    final characteristic = _connectionService.getCharacteristic(BleConstants.calibrationDataUuid);
    if (characteristic == null) {
      throw Exception('Calibration data characteristic not found');
    }
    
    if (!characteristic.properties.read) {
      throw Exception('Calibration data characteristic does not support reading');
    }
    
    try {
      final data = await characteristic.read();
      
      if (data.length != BleConstants.calibrationDataLength) {
        throw Exception('Invalid calibration data length: expected ${BleConstants.calibrationDataLength}, got ${data.length}');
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
      
      LoggerService.info('BleCalibrationService: Calibration data read successfully: ${calibrationData.summary}');
      return calibrationData;
      
    } catch (e) {
      LoggerService.error('BleCalibrationService: Failed to read calibration data - $e');
      rethrow;
    }
  }
  
  /// Check if device has calibration characteristics
  bool hasCalibrationCharacteristics() {
    final commandUuid = BleConstants.calibrationCommandUuid.toUpperCase();
    final statusUuid = BleConstants.calibrationStatusUuid.toUpperCase();
    final dataUuid = BleConstants.calibrationDataUuid.toUpperCase();
    
    final hasCommand = _connectionService.isCharacteristicAvailable(commandUuid);
    final hasStatus = _connectionService.isCharacteristicAvailable(statusUuid);
    final hasData = _connectionService.isCharacteristicAvailable(dataUuid);
    
    LoggerService.info('BleCalibrationService: hasCalibrationCharacteristics check:');
    LoggerService.info('BleCalibrationService: - Command UUID ($commandUuid): $hasCommand');
    LoggerService.info('BleCalibrationService: - Status UUID ($statusUuid): $hasStatus');
    LoggerService.info('BleCalibrationService: - Data UUID ($dataUuid): $hasData');
    
    return hasCommand && hasStatus && hasData;
  }
}