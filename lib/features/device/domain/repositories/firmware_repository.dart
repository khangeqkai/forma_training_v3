import 'dart:typed_data';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/firmware_entity.dart';
import '../entities/ota_status_entity.dart';

abstract class FirmwareRepository {
  /// Get list of available firmware versions from remote storage
  Future<Either<Failure, List<FirmwareEntity>>> getFirmwareList();
  
  /// Get specific firmware by ID
  Future<Either<Failure, FirmwareEntity>> getFirmwareById(String id);
  
  /// Download firmware file data
  Future<Either<Failure, Uint8List>> downloadFirmware(FirmwareEntity firmware);
  
  /// Check for firmware updates for a specific device
  Future<Either<Failure, List<FirmwareEntity>>> checkFirmwareUpdates({
    required String currentVersion,
    String? hardwareVersion,
    bool stableOnly = true,
  });
  
  /// Initialize OTA service for a specific device
  Future<Either<Failure, void>> initializeOtaForDevice(BluetoothDevice device);
  
  /// Start OTA firmware update
  Future<Either<Failure, void>> startOtaUpdate(
    FirmwareEntity firmware,
    Uint8List firmwareData,
  );
  
  /// Monitor OTA progress and status
  Stream<Either<Failure, OtaStatusEntity>> monitorOtaProgress();
  
  /// Get current OTA status
  Future<Either<Failure, OtaStatusEntity>> getCurrentOtaStatus();
  
  /// Abort ongoing OTA update
  Future<Either<Failure, void>> abortOtaUpdate();
  
  /// Clean up OTA resources
  void disposeOta();
}