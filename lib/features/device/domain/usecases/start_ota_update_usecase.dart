import 'dart:typed_data';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/firmware_entity.dart';
import '../repositories/firmware_repository.dart';

class StartOtaUpdateUseCase {
  final FirmwareRepository repository;

  StartOtaUpdateUseCase(this.repository);

  Future<Either<Failure, void>> call({
    required BluetoothDevice device,
    required FirmwareEntity firmware,
    required Uint8List firmwareData,
  }) async {
    // Validate inputs
    if (!firmware.isValidSize) {
      return const Left(ValidationFailure(
        'Firmware size is invalid for OTA update',
        'invalid_firmware_size',
      ));
    }

    if (firmwareData.length != firmware.fileSize) {
      return const Left(ValidationFailure(
        'Firmware data size mismatch',
        'firmware_data_size_mismatch',
      ));
    }

    // Initialize OTA service for the device
    final initResult = await repository.initializeOtaForDevice(device);
    if (initResult.isLeft) {
      return initResult;
    }

    // Start the OTA update
    return await repository.startOtaUpdate(firmware, firmwareData);
  }
}