import 'dart:typed_data';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/firmware_entity.dart';
import '../repositories/firmware_repository.dart';

class DownloadFirmwareUseCase {
  final FirmwareRepository repository;

  DownloadFirmwareUseCase(this.repository);

  Future<Either<Failure, Uint8List>> call(FirmwareEntity firmware) async {
    // Validate firmware before downloading
    if (!firmware.isValidSize) {
      return Left(ValidationFailure(
        'Firmware size ${firmware.fileSizeFormatted} is invalid for OTA update',
        'invalid_firmware_size',
      ));
    }

    return await repository.downloadFirmware(firmware);
  }
}