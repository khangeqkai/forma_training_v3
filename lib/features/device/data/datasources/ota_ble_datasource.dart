import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/firmware_entity.dart';
import '../../domain/entities/ota_status_entity.dart';
import '../../domain/services/ota_ble_service.dart';

abstract class OtaBleDataSource {
  Future<void> initializeOtaService(BluetoothDevice device);
  Future<void> startOtaUpdate(FirmwareEntity firmware, Uint8List firmwareData);
  Future<void> abortOtaUpdate();
  Stream<OtaStatusEntity> get otaStatusStream;
  Future<OtaStatusEntity> getCurrentOtaStatus();
  void dispose();
}

class OtaBleDataSourceImpl implements OtaBleDataSource {
  OtaBleService? _otaService;
  BluetoothDevice? _currentDevice;
  StreamController<OtaStatusEntity>? _statusController;

  @override
  Future<void> initializeOtaService(BluetoothDevice device) async {
    try {
      // Clean up any existing service
      _otaService?.dispose();
      
      // Create new OTA service for the device
      _otaService = OtaBleService(device);
      _currentDevice = device;
      
      // Initialize the service (discover characteristics, subscribe to status)
      await _otaService!.initialize();
      
      // Set up status stream forwarding
      _statusController?.close();
      _statusController = StreamController<OtaStatusEntity>.broadcast();
      
      _otaService!.statusStream.listen(
        (status) {
          debugPrint('DEBUG: DataSource forwarding status: ${status.statusCode.displayName} - ${status.progressPercentage}%');
          _statusController!.add(status);
        },
        onError: (error) {
          debugPrint('DEBUG: DataSource status stream error: $error');
          _statusController!.addError(error);
        },
      );
      
    } on OtaBleException catch (e) {
      throw DeviceFailure(e.message, e.errorCode ?? 'ota_init_failed');
    } catch (e) {
      throw DeviceFailure(
        'Failed to initialize OTA service: $e',
        'ota_init_failed',
      );
    }
  }

  @override
  Future<void> startOtaUpdate(FirmwareEntity firmware, Uint8List firmwareData) async {
    if (_otaService == null) {
      throw const DeviceFailure(
        'OTA service not initialized. Call initializeOtaService first.',
        'ota_service_not_initialized',
      );
    }

    try {
      // Validate firmware compatibility
      await _validateFirmwareCompatibility(firmware, firmwareData);
      
      // Start the OTA update using the BLE service
      await _otaService!.startOtaUpdate(
        firmwareData,
        enableCrc32: firmware.crc32Checksum != null,
      );
      
    } on OtaBleException catch (e) {
      throw _mapOtaBleException(e);
    } catch (e) {
      throw DeviceFailure(
        'Failed to start OTA update: $e',
        'ota_start_failed',
      );
    }
  }

  @override
  Future<void> abortOtaUpdate() async {
    if (_otaService == null) {
      throw const DeviceFailure(
        'OTA service not initialized',
        'ota_service_not_initialized',
      );
    }

    try {
      await _otaService!.abortOtaUpdate();
    } on OtaBleException catch (e) {
      throw _mapOtaBleException(e);
    } catch (e) {
      throw DeviceFailure(
        'Failed to abort OTA update: $e',
        'ota_abort_failed',
      );
    }
  }

  @override
  Stream<OtaStatusEntity> get otaStatusStream {
    if (_statusController == null) {
      throw const DeviceFailure(
        'OTA service not initialized',
        'ota_service_not_initialized',
      );
    }
    return _statusController!.stream;
  }

  @override
  Future<OtaStatusEntity> getCurrentOtaStatus() async {
    if (_otaService == null) {
      throw const DeviceFailure(
        'OTA service not initialized',
        'ota_service_not_initialized',
      );
    }

    try {
      return await _otaService!.getCurrentStatus();
    } on OtaBleException catch (e) {
      throw _mapOtaBleException(e);
    } catch (e) {
      throw DeviceFailure(
        'Failed to get OTA status: $e',
        'ota_status_failed',
      );
    }
  }

  @override
  void dispose() {
    _otaService?.dispose();
    _statusController?.close();
    _otaService = null;
    _currentDevice = null;
    _statusController = null;
  }

  // Private helper methods

  Future<void> _validateFirmwareCompatibility(
    FirmwareEntity firmware,
    Uint8List firmwareData,
  ) async {
    // Check firmware size matches expected size
    if (firmwareData.length != firmware.fileSize) {
      throw const DeviceFailure(
        'Firmware size mismatch. File may be corrupted.',
        'firmware_size_mismatch',
      );
    }

    // Check if firmware is within valid OTA size limits
    if (!firmware.isValidSize) {
      throw DeviceFailure(
        'Firmware size ${firmware.fileSizeFormatted} is outside valid range (100KB - 2MB)',
        'firmware_invalid_size',
      );
    }

    // Validate CRC32 if provided
    if (firmware.crc32Checksum != null) {
      try {
        // Import CRC32 service for validation
        final calculatedCrc32 = _calculateCrc32(firmwareData);
        final expectedCrc32 = int.parse(firmware.crc32Checksum!, radix: 16);
        
        if (calculatedCrc32 != expectedCrc32) {
          throw const DeviceFailure(
            'Firmware CRC32 checksum mismatch. File may be corrupted.',
            'firmware_checksum_mismatch',
          );
        }
      } catch (e) {
        throw const DeviceFailure(
          'Invalid CRC32 checksum format in firmware metadata.',
          'firmware_invalid_checksum',
        );
      }
    }

    // Check device compatibility if specified
    if (firmware.compatibleDevices != null && 
        firmware.compatibleDevices!.isNotEmpty &&
        _currentDevice != null) {
      
      final deviceId = _currentDevice!.platformName;
      if (!firmware.isCompatibleWith(deviceId)) {
        throw DeviceFailure(
          'Firmware is not compatible with device $deviceId',
          'firmware_incompatible_device',
        );
      }
    }
  }

  // Simple CRC32 calculation (basic implementation)
  int _calculateCrc32(Uint8List data) {
    int crc = 0xFFFFFFFF;
    
    for (int byte in data) {
      crc ^= byte;
      for (int i = 0; i < 8; i++) {
        if ((crc & 1) != 0) {
          crc = (crc >> 1) ^ 0xEDB88320;
        } else {
          crc = crc >> 1;
        }
      }
    }
    
    return crc ^ 0xFFFFFFFF;
  }

  DeviceFailure _mapOtaBleException(OtaBleException e) {
    // Map specific OTA error codes to appropriate device failures
    switch (e.errorCode) {
      case 'battery_low':
        return const DeviceFailure(
          'Device battery is too low for firmware update. Please charge the device.',
          'ota_battery_low',
        );
      case 'ota_already_active':
        return const DeviceFailure(
          'Another firmware update is already in progress.',
          'ota_already_active',
        );
      case 'connection_lost':
        return const DeviceFailure(
          'Lost connection to device during firmware update.',
          'ota_connection_lost',
        );
      case 'verification_failed':
        return const DeviceFailure(
          'Firmware verification failed. Update was not applied.',
          'ota_verification_failed',
        );
      case 'timeout':
        return const DeviceFailure(
          'Firmware update timed out. Please try again.',
          'ota_timeout',
        );
      case 'ota_total_timeout':
        return const DeviceFailure(
          'Firmware update exceeded 5-minute limit and was automatically aborted.',
          'ota_total_timeout',
        );
      case 'data_chunk_timeout':
        return const DeviceFailure(
          'Data transfer timed out. Device connection may be unstable.',
          'data_chunk_timeout',
        );
      default:
        return DeviceFailure(
          e.message,
          e.errorCode ?? 'ota_unknown_error',
        );
    }
  }
}