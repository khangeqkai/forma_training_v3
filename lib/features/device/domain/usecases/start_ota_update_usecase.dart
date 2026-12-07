import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../core/web_bluetooth_failure_codes.dart';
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
    // Browsers cannot negotiate or report the BLE packet size (MTU) the
    // transfer is chunked by, so a firmware update there cannot be sized
    // correctly. Refuse instead of guessing a chunk size.
    if (kIsWeb) {
      return const Left(DeviceFailure(
        'Firmware updates are not available in the browser. '
            'Install the Forma Android app to update your device.',
        WebBluetoothFailureCodes.otaUnsupported,
      ));
    }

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