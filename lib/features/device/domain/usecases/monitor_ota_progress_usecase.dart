
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/ota_status_entity.dart';
import '../repositories/firmware_repository.dart';

class MonitorOtaProgressUseCase {
  final FirmwareRepository repository;

  MonitorOtaProgressUseCase(this.repository);

  /// Returns a stream of OTA status updates
  Stream<Either<Failure, OtaStatusEntity>> call() {
    return repository.monitorOtaProgress();
  }

  /// Get current OTA status (one-time read)
  Future<Either<Failure, OtaStatusEntity>> getCurrentStatus() {
    return repository.getCurrentOtaStatus();
  }
}