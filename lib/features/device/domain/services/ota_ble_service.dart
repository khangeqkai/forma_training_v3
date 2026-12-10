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
  
  // Cancellation flag for data transfer
  bool _isAborted = false;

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
    final services = await device.discoverServices();
    
    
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
    _statusSubscription = _statusCharacteristic!.onValueReceived.listen(
      (data) {
        if (data.length < 10) return; // ignore malformed/short notifications
        try {
          _statusController.add(OtaStatusEntity.fromBytes(data));
        } catch (e) {
          if (!_statusController.isClosed) {
            _statusController.addError(
              OtaBleException('Failed to parse OTA status packet: $e'),
            );
          }
        }
      },
      onError: (error) {
        if (!_statusController.isClosed) _statusController.addError(error);
      },
    );
  }

  /// The ATT minimum MTU, which every BLE device must accept.
  static const int attMinimumMtu = 23;

  /// How long iOS gets to report the MTU it negotiated.
  static const Duration iosMtuReportTimeout = Duration(seconds: 3);

  /// The MTU to size firmware chunks by.
  ///
  /// - Android asks for [preferredMtu]; a failure stops the update.
  /// - iOS negotiates by itself and reports the result; the update waits for
  ///   that report and fails if none comes (the plugin's 23 before a report
  ///   is a placeholder, not a measurement).
  /// - Web Bluetooth exposes no MTU at all, so chunks use the ATT minimum.
  Future<int> negotiateMtu() async {
    if (kIsWeb) return attMinimumMtu;
    if (defaultTargetPlatform == TargetPlatform.android) {
      return device.requestMtu(preferredMtu);
    }
    try {
      return await device.mtu
          .firstWhere((mtu) => mtu > attMinimumMtu)
          .timeout(iosMtuReportTimeout);
    } on TimeoutException {
      throw const OtaBleException(
          'The phone did not report its Bluetooth packet size. '
          'Reconnect the device and try the update again.');
    }
  }

  /// Start OTA update with firmware data
  Future<void> startOtaUpdate(
    Uint8List firmwareData, {
    bool enableCrc32 = true,
  }) async {
    // Reset abort flag at start of new OTA
    _isAborted = false;
    
    // Phase 1: Pre-Update Preparation
    await _validateFirmware(firmwareData);
    final mtu = await negotiateMtu();
    
    // Calculate CRC32 if enabled
    int? expectedCrc32;
    if (enableCrc32) {
      expectedCrc32 = Crc32Service.calculateCrc32(firmwareData);
    }

    // Phase 2: OTA Initiation
    await _sendBeginCommand(firmwareData.length, expectedCrc32);
    
    // Give device time to process BEGIN command
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Wait for device acknowledgment. BEGIN has been sent, so the device may
    // already be in an update session: a failure here must close it.
    try {
      await _waitForStatus(const OtaStatusCode.active(), timeout: beginTimeout);
    } catch (e) {
      try {
        final currentStatus = await getCurrentStatus();
        if (currentStatus.statusCode.byteValue != 0x01) {
          throw const OtaBleException('Device not in ACTIVE state after BEGIN command');
        }
      } catch (statusError) {
        await _abortAfterHostFailure();
        throw const OtaBleException('Failed to confirm device ACTIVE state after BEGIN command');
      }
    }
    
    // Start the actual data transfer asynchronously (fire-and-forget)
    _continueOtaTransferAsync(firmwareData, mtu);
  }
  
  /// Continue OTA transfer asynchronously after successful start
  void _continueOtaTransferAsync(Uint8List firmwareData, int mtu) async {
    try {
      await _executeWithTotalTimeout(() async {
        await _transferFirmwareData(firmwareData, mtu);
        await _sendEndCommand();
        
        try {
          await _waitForStatus(const OtaStatusCode.success(), timeout: completionTimeout);
        } catch (e) {
          try {
            final finalStatus = await getCurrentStatus();
            if (finalStatus.statusCode.isError) {
              throw OtaBleException(
                'OTA verification failed: ${finalStatus.statusCode.displayName} - ${finalStatus.statusCode.errorDescription}',
              );
            } else if (finalStatus.statusCode.byteValue != 0x02) {
              throw OtaBleException('Unexpected final status: ${finalStatus.statusCode.displayName}');
            }
          } catch (statusError) {
            throw const OtaBleException('Could not confirm OTA completion status');
          }
        }
      });
    } catch (e) {
      // Every host-side failure ends the device's session too; the error
      // reported stays the original one.
      await _abortAfterHostFailure();
      if (!_statusController.isClosed) {
        _statusController.addError(
          e is OtaBleException ? e : OtaBleException('OTA transfer failed: $e'),
        );
      }
    }
  }

  /// Tells the device to drop the update session after a failure on this
  /// side, so a retry can't meet a leftover ACTIVE session. Best effort: the
  /// link may be what failed, and the failure being reported is the original.
  /// Does nothing when an abort has already been sent.
  Future<void> _abortAfterHostFailure() async {
    if (_isAborted) return;
    try {
      await abortOtaUpdate();
    } catch (_) {
      // The original failure is the one reported
    }
  }

  /// Abort ongoing OTA update
  Future<void> abortOtaUpdate() async {
    _isAborted = true;
    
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

    await _controlCharacteristic!.write(command);
  }

  Future<void> _transferFirmwareData(Uint8List firmwareData, int mtu) async {
    final chunks = FirmwareChunkingService.chunkFirmware(firmwareData, mtu);
    
    for (int i = 0; i < chunks.length; i++) {
      if (_isAborted) {
        throw const OtaBleException(
          'Data transfer was aborted',
          'ota_aborted',
        );
      }
      
      try {
        await _dataCharacteristic!.write(chunks[i]).timeout(dataChunkTimeout);
      } on TimeoutException {
        throw OtaBleException(
          'Data chunk timeout: chunk ${i + 1}/${chunks.length} failed to send within ${dataChunkTimeout.inSeconds}s',
          'data_chunk_timeout',
        );
      }
    }
  }

  Future<void> _sendEndCommand() async {
    await _controlCharacteristic!.write([otaCommandEnd]);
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
      if (currentStatus.statusCode.byteValue == expectedStatus.byteValue) {
        return; // Already in expected state
      }
      if (currentStatus.isError) {
        throw OtaBleException(
          'OTA error: ${currentStatus.statusCode.displayName} - ${currentStatus.statusCode.errorDescription}',
        );
      }
    } on OtaBleException {
      rethrow; // a real device error status must fail fast
    } catch (e) {
      // Couldn't read current status — fall through and wait for notifications.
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
      if (status.statusCode.byteValue == expectedStatus.byteValue) {
        timer.cancel();
        subscription.cancel();
        if (!completer.isCompleted) {
          completer.complete();
        }
      } else if (status.isError) {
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