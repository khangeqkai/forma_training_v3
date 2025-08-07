import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../entities/ota_status_entity.dart';
import 'crc32_service.dart';
import 'firmware_chunking_service.dart';

/// High-level BLE service for OTA firmware updates
/// Implements the 5-phase OTA protocol documented in OTA_API_Documentation.md
class OtaBleService {
  // OTA Service UUIDs from documentation
  static const String otaServiceUuid = '4a9ad582-1c69-4e64-8dd2-79ec46b85022';
  static const String otaControlCharacteristicUuid = '5cb3f143-0bd4-43c6-94ad-e5e9cb4876b7';
  static const String otaDataCharacteristicUuid = 'b2f8953f-3798-4ceb-93a9-d057dab4ce1a';
  static const String otaStatusCharacteristicUuid = 'c64f970a-61e6-41c6-8028-4810c5dba638';

  // OTA Commands
  static const int otaCommandBegin = 0x01;
  static const int otaCommandAbort = 0x02;
  static const int otaCommandEnd = 0x03;

  // OTA Configuration
  static const int minFirmwareSize = 100 * 1024; // 100KB
  static const int maxFirmwareSize = 2 * 1024 * 1024; // 2MB
  static const int preferredMtu = 512;
  static const int minBatteryLevel = 30; // 30%
  
  // Timeout Configuration (per documentation)
  static const Duration totalTimeout = Duration(minutes: 5); // 5 minutes maximum
  static const Duration dataChunkTimeout = Duration(seconds: 30); // 30 seconds per chunk
  static const Duration beginTimeout = Duration(seconds: 10); // BEGIN acknowledgment
  static const Duration completionTimeout = Duration(seconds: 30); // Final verification

  final BluetoothDevice device;
  BluetoothCharacteristic? _controlCharacteristic;
  BluetoothCharacteristic? _dataCharacteristic;
  BluetoothCharacteristic? _statusCharacteristic;
  
  StreamSubscription<List<int>>? _statusSubscription;
  final StreamController<OtaStatusEntity> _statusController = 
      StreamController<OtaStatusEntity>.broadcast();

  OtaBleService(this.device);

  /// Stream of OTA status updates
  Stream<OtaStatusEntity> get statusStream => _statusController.stream;

  /// Initialize OTA service - discover characteristics and subscribe to status
  Future<void> initialize() async {
    // Check if device is connected using connectionState
    final isConnected = await device.connectionState.first == BluetoothConnectionState.connected;
    if (!isConnected) {
      debugPrint('WARNING: Device ${device.platformName} is not connected. Attempting to connect...');
      await device.connect(timeout: const Duration(seconds: 10));
      // Wait for connection to be established
      await device.connectionState.firstWhere((state) => state == BluetoothConnectionState.connected);
    }
    
    // Force re-discovery of services to ensure we have the latest
    debugPrint('DEBUG: Discovering services on device ${device.platformName}...');
    final services = await device.discoverServices();
    
    // Debug: Print all discovered services
    debugPrint('DEBUG: Discovered ${services.length} services on device ${device.platformName}:');
    for (final service in services) {
      debugPrint('  Service UUID: ${service.uuid.toString()}');
      for (final char in service.characteristics) {
        debugPrint('    Characteristic UUID: ${char.uuid.toString()}');
      }
    }
    
    // Find OTA service - try both with and without hyphens
    final otaServiceUuidNormalized = otaServiceUuid.toLowerCase().replaceAll('-', '');
    
    final otaService = services.firstWhere(
      (service) {
        final serviceUuidNormalized = service.uuid.toString().toLowerCase().replaceAll('-', '');
        return serviceUuidNormalized == otaServiceUuidNormalized;
      },
      orElse: () {
        debugPrint('ERROR: OTA service not found. Looking for UUID: $otaServiceUuid');
        debugPrint('Available services: ${services.map((s) => s.uuid.toString()).join(', ')}');
        throw const OtaBleException('OTA service not found on device');
      },
    );

    // Find characteristics - use normalized comparison
    final controlUuidNormalized = otaControlCharacteristicUuid.toLowerCase().replaceAll('-', '');
    final dataUuidNormalized = otaDataCharacteristicUuid.toLowerCase().replaceAll('-', '');
    final statusUuidNormalized = otaStatusCharacteristicUuid.toLowerCase().replaceAll('-', '');
    
    _controlCharacteristic = otaService.characteristics.firstWhere(
      (char) {
        final charUuidNormalized = char.uuid.toString().toLowerCase().replaceAll('-', '');
        return charUuidNormalized == controlUuidNormalized;
      },
      orElse: () => throw const OtaBleException('OTA control characteristic not found'),
    );

    _dataCharacteristic = otaService.characteristics.firstWhere(
      (char) {
        final charUuidNormalized = char.uuid.toString().toLowerCase().replaceAll('-', '');
        return charUuidNormalized == dataUuidNormalized;
      },
      orElse: () => throw const OtaBleException('OTA data characteristic not found'),
    );

    _statusCharacteristic = otaService.characteristics.firstWhere(
      (char) {
        final charUuidNormalized = char.uuid.toString().toLowerCase().replaceAll('-', '');
        return charUuidNormalized == statusUuidNormalized;
      },
      orElse: () => throw const OtaBleException('OTA status characteristic not found'),
    );

    // Subscribe to status notifications
    await _statusCharacteristic!.setNotifyValue(true);
    _statusSubscription = _statusCharacteristic!.lastValueStream.listen(
      (data) {
        if (data.isNotEmpty) {
          debugPrint('DEBUG: Raw status bytes received: ${data.map((b) => '0x${b.toRadixString(16).padLeft(2, '0')}').join(' ')}');
          final status = OtaStatusEntity.fromBytes(data);
          debugPrint('DEBUG: Parsed status - Code: ${status.statusCode.displayName}, Progress: ${status.progressPercentage}%, Expected CRC32: ${status.expectedCrc32Hex}, Computed CRC32: ${status.computedCrc32Hex}');
          _statusController.add(status);
        }
      },
    );
  }

  /// Negotiate MTU for optimal transfer speed
  Future<int> negotiateMtu() async {
    try {
      final mtu = await device.requestMtu(preferredMtu);
      return mtu;
    } catch (e) {
      // Return default MTU if negotiation fails
      return 23;
    }
  }

  /// Start OTA update with firmware data
  Future<void> startOtaUpdate(
    Uint8List firmwareData, {
    bool enableCrc32 = true,
  }) async {
    // Implement 5-minute total timeout as per documentation
    return await _executeWithTotalTimeout(() async {
      // Phase 1: Pre-Update Preparation
      await _validateFirmware(firmwareData);
      final mtu = await negotiateMtu();
      
      // Calculate CRC32 if enabled
      int? expectedCrc32;
      if (enableCrc32) {
        expectedCrc32 = Crc32Service.calculateCrc32(firmwareData);
      }

      // Phase 2: OTA Initiation
      debugPrint('DEBUG: Phase 2 - Starting OTA initiation');
      await _sendBeginCommand(firmwareData.length, expectedCrc32);
      
      // Give device time to process BEGIN command
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Wait for device acknowledgment
      debugPrint('DEBUG: Waiting for ACTIVE status after BEGIN command');
      try {
        await _waitForStatus(const OtaStatusCode.active(), timeout: beginTimeout);
        debugPrint('DEBUG: Received ACTIVE status, proceeding to data transfer');
      } catch (e) {
        debugPrint('DEBUG: Failed to receive ACTIVE status: $e');
        debugPrint('DEBUG: Checking current status manually...');
        try {
          final currentStatus = await getCurrentStatus();
          debugPrint('DEBUG: Current status: ${currentStatus.statusCode.displayName}');
          if (currentStatus.statusCode.byteValue != 0x01) {
            throw const OtaBleException('Device not in ACTIVE state after BEGIN command');
          }
          debugPrint('DEBUG: Device is actually ACTIVE, continuing with data transfer');
        } catch (statusError) {
          debugPrint('DEBUG: Could not read status: $statusError');
          throw const OtaBleException('Failed to confirm device ACTIVE state after BEGIN command');
        }
      }

      // Phase 3: Data Transfer
      debugPrint('DEBUG: Phase 3 - Starting data transfer');
      await _transferFirmwareData(firmwareData, mtu);
      debugPrint('DEBUG: Data transfer completed successfully');

      // Phase 4: Verification and Completion
      debugPrint('DEBUG: Phase 4 - Sending END command');
      await _sendEndCommand();
      debugPrint('DEBUG: END command sent, waiting for completion status');
      
      // Wait for final status (success or error)
      debugPrint('DEBUG: Waiting for final status (SUCCESS or ERROR)');
      try {
        await _waitForStatus(const OtaStatusCode.success(), timeout: completionTimeout);
        debugPrint('DEBUG: OTA update completed successfully');
      } catch (e) {
        debugPrint('DEBUG: Final status wait failed: $e');
        debugPrint('DEBUG: Checking final status manually...');
        try {
          final finalStatus = await getCurrentStatus();
          debugPrint('DEBUG: Final status: ${finalStatus.statusCode.displayName}');
          if (finalStatus.statusCode.isError) {
            throw OtaBleException(
              'OTA verification failed: ${finalStatus.statusCode.displayName} - ${finalStatus.statusCode.errorDescription}',
            );
          } else if (finalStatus.statusCode.byteValue == 0x02) {
            debugPrint('DEBUG: OTA actually completed successfully (manual check)');
          } else {
            throw OtaBleException('Unexpected final status: ${finalStatus.statusCode.displayName}');
          }
        } catch (statusError) {
          debugPrint('DEBUG: Could not read final status: $statusError');
          throw const OtaBleException('Could not confirm OTA completion status');
        }
      }
    });
  }

  /// Abort ongoing OTA update
  Future<void> abortOtaUpdate() async {
    if (_controlCharacteristic != null) {
      await _controlCharacteristic!.write([otaCommandAbort]);
    }
  }

  /// Get current OTA status from device
  Future<OtaStatusEntity> getCurrentStatus() async {
    if (_statusCharacteristic == null) {
      throw const OtaBleException('Status characteristic not initialized');
    }

    final data = await _statusCharacteristic!.read();
    return OtaStatusEntity.fromBytes(data);
  }

  /// Dispose service and clean up resources
  void dispose() {
    _statusSubscription?.cancel();
    _statusController.close();
  }

  // Private helper methods

  /// Execute OTA operation with 5-minute total timeout
  Future<T> _executeWithTotalTimeout<T>(Future<T> Function() operation) async {
    try {
      return await operation().timeout(totalTimeout);
    } on TimeoutException {
      // Auto-abort on timeout as per documentation
      try {
        await abortOtaUpdate();
      } catch (_) {
        // Ignore abort errors since we're already in timeout state
      }
      
      throw OtaBleException(
        'OTA update timed out after ${totalTimeout.inMinutes} minutes. Device has been returned to IDLE state.',
        'ota_total_timeout',
      );
    }
  }

  Future<void> _validateFirmware(Uint8List firmwareData) async {
    if (firmwareData.length < minFirmwareSize) {
      throw OtaBleException(
        'Firmware too small: ${firmwareData.length} bytes (min: $minFirmwareSize)',
      );
    }

    if (firmwareData.length > maxFirmwareSize) {
      throw OtaBleException(
        'Firmware too large: ${firmwareData.length} bytes (max: $maxFirmwareSize)',
      );
    }
  }

  Future<void> _sendBeginCommand(int firmwareSize, int? expectedCrc32) async {
    final command = <int>[otaCommandBegin];
    
    // Add firmware size (4 bytes, little-endian)
    command.addAll([
      firmwareSize & 0xFF,
      (firmwareSize >> 8) & 0xFF,
      (firmwareSize >> 16) & 0xFF,
      (firmwareSize >> 24) & 0xFF,
    ]);

    // Add CRC32 if enabled (4 bytes, little-endian)
    if (expectedCrc32 != null) {
      command.addAll(Crc32Service.crc32ToLittleEndianBytes(expectedCrc32));
    }

    debugPrint('DEBUG: Sending BEGIN command - Size: $firmwareSize bytes, CRC32: ${expectedCrc32?.toRadixString(16).padLeft(8, '0').toUpperCase() ?? 'disabled'}');
    debugPrint('DEBUG: Command bytes: ${command.map((b) => '0x${b.toRadixString(16).padLeft(2, '0')}').join(' ')}');

    await _controlCharacteristic!.write(command);
    debugPrint('DEBUG: BEGIN command sent successfully');
  }

  Future<void> _transferFirmwareData(Uint8List firmwareData, int mtu) async {
    final chunks = FirmwareChunkingService.chunkFirmware(firmwareData, mtu);
    debugPrint('DEBUG: Starting data transfer - ${chunks.length} chunks');
    
    for (int i = 0; i < chunks.length; i++) {
      try {
        // Apply 30-second timeout per chunk as per documentation
        await _dataCharacteristic!.write(chunks[i]).timeout(dataChunkTimeout);
        
        debugPrint('DEBUG: Chunk ${i + 1}/${chunks.length} sent (${chunks[i].length} bytes)');
        
      } on TimeoutException {
        throw OtaBleException(
          'Data chunk timeout: chunk ${i + 1}/${chunks.length} failed to send within ${dataChunkTimeout.inSeconds}s',
          'data_chunk_timeout',
        );
      }
    }
    
    debugPrint('DEBUG: Data transfer completed - ${chunks.length} chunks sent');
  }

  Future<void> _sendEndCommand() async {
    debugPrint('DEBUG: Sending END command [0x${otaCommandEnd.toRadixString(16).padLeft(2, '0')}]');
    await _controlCharacteristic!.write([otaCommandEnd]);
    debugPrint('DEBUG: END command sent successfully');
  }

  Future<void> _waitForStatus(
    OtaStatusCode expectedStatus, {
    required Duration timeout,
  }) async {
    final completer = Completer<void>();
    late StreamSubscription subscription;

    // First, check current status in case device already responded
    try {
      final currentStatus = await getCurrentStatus();
      debugPrint('DEBUG: Current status: ${currentStatus.statusCode.displayName} (0x${currentStatus.statusCode.byteValue.toRadixString(16).padLeft(2, '0')})');
      debugPrint('DEBUG: Expected status: ${expectedStatus.displayName} (0x${expectedStatus.byteValue.toRadixString(16).padLeft(2, '0')})');
      
      if (currentStatus.statusCode.byteValue == expectedStatus.byteValue) {
        debugPrint('DEBUG: Status already matches, no need to wait');
        return; // Already in expected state
      }
      if (currentStatus.isError) {
        throw OtaBleException(
          'OTA error: ${currentStatus.statusCode.displayName} - ${currentStatus.statusCode.errorDescription}',
        );
      }
    } catch (e) {
      // If we can't read current status, continue waiting for notifications
      debugPrint('DEBUG: Could not read current status, waiting for notifications: $e');
    }

    final timer = Timer(timeout, () {
      subscription.cancel();
      if (!completer.isCompleted) {
        completer.completeError(
          OtaBleException('Timeout waiting for status: ${expectedStatus.displayName}'),
        );
      }
    });

    subscription = statusStream.listen((status) {
      debugPrint('DEBUG: Received status update: ${status.statusCode.displayName} (0x${status.statusCode.byteValue.toRadixString(16).padLeft(2, '0')}) - ${status.progressPercentage}%');
      
      if (status.statusCode.byteValue == expectedStatus.byteValue) {
        debugPrint('DEBUG: Status matches expected, completing wait');
        timer.cancel();
        subscription.cancel();
        if (!completer.isCompleted) {
          completer.complete();
        }
      } else if (status.isError) {
        debugPrint('DEBUG: Error status received, failing wait');
        timer.cancel();
        subscription.cancel();
        if (!completer.isCompleted) {
          completer.completeError(
            OtaBleException(
              'OTA error: ${status.statusCode.displayName} - ${status.statusCode.errorDescription}',
            ),
          );
        }
      }
    });

    return completer.future;
  }
}

/// Exception thrown by OTA BLE operations
class OtaBleException implements Exception {
  final String message;
  final String? errorCode;

  const OtaBleException(this.message, [this.errorCode]);

  @override
  String toString() => 'OtaBleException: $message';
}