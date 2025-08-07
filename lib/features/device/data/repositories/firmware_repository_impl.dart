import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/firmware_entity.dart';
import '../../domain/entities/ota_status_entity.dart';
import '../../domain/repositories/firmware_repository.dart';
import '../datasources/firmware_remote_datasource.dart';
import '../datasources/ota_ble_datasource.dart';
import '../models/firmware_model.dart';

class FirmwareRepositoryImpl implements FirmwareRepository {
  final FirmwareRemoteDataSource remoteDataSource;
  final OtaBleDataSource otaBleDataSource;

  FirmwareRepositoryImpl({
    required this.remoteDataSource,
    required this.otaBleDataSource,
  });

  @override
  Future<Either<Failure, List<FirmwareEntity>>> getFirmwareList() async {
    try {
      final firmwareModels = await remoteDataSource.getFirmwareList();
      final firmwareEntities = firmwareModels
          .map((model) => model.toEntity())
          .toList();
      
      return Right(firmwareEntities);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to fetch firmware list: $e',
        'fetch_firmware_list_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, FirmwareEntity>> getFirmwareById(String id) async {
    try {
      final firmwareModel = await remoteDataSource.getFirmwareById(id);
      return Right(firmwareModel.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to fetch firmware: $e',
        'fetch_firmware_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, Uint8List>> downloadFirmware(FirmwareEntity firmware) async {
    try {
      final firmwareData = await remoteDataSource.downloadFirmware(firmware.downloadUrl);
      
      // Validate downloaded data
      if (firmwareData.length != firmware.fileSize) {
        return const Left(NetworkFailure(
          'Downloaded firmware size mismatch. File may be corrupted.',
          'firmware_download_size_mismatch',
        ));
      }
      
      return Right(firmwareData);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to download firmware: $e',
        'download_firmware_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, List<FirmwareEntity>>> checkFirmwareUpdates({
    String? currentVersion,
    String? hardwareVersion,
    bool stableOnly = true,
  }) async {
    try {
      final allFirmwareResult = await getFirmwareList();
      
      return allFirmwareResult.fold(
        (failure) => Left(failure),
        (allFirmware) {
          // Filter firmware based on criteria
          var availableUpdates = allFirmware.where((firmware) {
            // Filter by stability if requested
            if (stableOnly && !firmware.isStable) {
              return false;
            }
            
            // Filter by hardware compatibility
            if (hardwareVersion != null && 
                !firmware.hardwareVersion.contains(hardwareVersion)) {
              return false;
            }
            
            // Filter by version (only show newer versions if current version provided)
            if (currentVersion != null) {
              // Simple version comparison - in production, use proper semantic versioning
              return _isNewerVersion(firmware.version, currentVersion);
            }
            
            return true;
          }).toList();
          
          // Sort by release date (newest first)
          availableUpdates.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
          
          return Right(availableUpdates);
        },
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to check for firmware updates: $e',
        'check_updates_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> initializeOtaForDevice(BluetoothDevice device) async {
    try {
      await otaBleDataSource.initializeOtaService(device);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DeviceFailure(
        'Failed to initialize OTA for device: $e',
        'ota_init_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> startOtaUpdate(
    FirmwareEntity firmware,
    Uint8List firmwareData,
  ) async {
    try {
      await otaBleDataSource.startOtaUpdate(firmware, firmwareData);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DeviceFailure(
        'Failed to start OTA update: $e',
        'ota_start_failed',
      ));
    }
  }

  @override
  Stream<Either<Failure, OtaStatusEntity>> monitorOtaProgress() {
    try {
      return otaBleDataSource.otaStatusStream
          .map<Either<Failure, OtaStatusEntity>>((status) {
            debugPrint('DEBUG: Repository converting status to Either.Right - Code: ${status.statusCode.displayName}, Progress: ${status.progressPercentage}%');
            return Right(status);
          })
          .handleError((error) {
            debugPrint('DEBUG: Repository stream error: $error');
            // Handle errors that occur during streaming
            if (error is DeviceFailure) {
              return Left(error);
            }
            return Left(DeviceFailure(
              'Failed to monitor OTA progress: $error',
              'ota_monitor_failed',
            ));
          });
    } catch (e) {
      debugPrint('DEBUG: Repository immediate error: $e');
      // Handle immediate errors (like service not initialized)
      return Stream.fromIterable([
        const Left(DeviceFailure(
          'OTA service not initialized. Please ensure device is connected.',
          'ota_service_not_initialized',
        )),
      ]);
    }
  }

  @override
  Future<Either<Failure, OtaStatusEntity>> getCurrentOtaStatus() async {
    try {
      final status = await otaBleDataSource.getCurrentOtaStatus();
      return Right(status);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DeviceFailure(
        'Failed to get OTA status: $e',
        'ota_status_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> abortOtaUpdate() async {
    try {
      await otaBleDataSource.abortOtaUpdate();
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(DeviceFailure(
        'Failed to abort OTA update: $e',
        'ota_abort_failed',
      ));
    }
  }

  @override
  void disposeOta() {
    otaBleDataSource.dispose();
  }

  // Private helper methods

  /// Simple version comparison - returns true if newVersion is newer than currentVersion
  /// In production, consider using proper semantic versioning library
  bool _isNewerVersion(String newVersion, String currentVersion) {
    // Extract version numbers (e.g., "1.2.3" -> [1, 2, 3])
    final newParts = _parseVersion(newVersion);
    final currentParts = _parseVersion(currentVersion);
    
    // Pad shorter version with zeros
    final maxLength = [newParts.length, currentParts.length].reduce((a, b) => a > b ? a : b);
    while (newParts.length < maxLength) {
      newParts.add(0);
    }
    while (currentParts.length < maxLength) {
      currentParts.add(0);
    }
    
    // Compare each version component
    for (int i = 0; i < maxLength; i++) {
      if (newParts[i] > currentParts[i]) {
        return true;
      } else if (newParts[i] < currentParts[i]) {
        return false;
      }
    }
    
    return false; // Versions are equal
  }

  List<int> _parseVersion(String version) {
    return version
        .replaceAll(RegExp(r'[^\d\.]'), '') // Remove non-digit, non-dot characters
        .split('.')
        .where((part) => part.isNotEmpty)
        .map((part) => int.tryParse(part) ?? 0)
        .toList();
  }
}