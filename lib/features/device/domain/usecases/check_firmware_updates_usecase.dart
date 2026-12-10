import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/firmware_entity.dart';
import '../repositories/firmware_repository.dart';

class CheckFirmwareUpdatesUseCase {
  final FirmwareRepository repository;

  CheckFirmwareUpdatesUseCase(this.repository);

  Future<Either<Failure, List<FirmwareEntity>>> call({
    required String currentVersion,
    String? hardwareVersion,
    bool stableOnly = true,
  }) async {
    return await repository.checkFirmwareUpdates(
      currentVersion: currentVersion,
      hardwareVersion: hardwareVersion,
      stableOnly: stableOnly,
    );
  }
}