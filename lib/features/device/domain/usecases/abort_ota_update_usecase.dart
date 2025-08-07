import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/firmware_repository.dart';

class AbortOtaUpdateUseCase {
  final FirmwareRepository repository;

  AbortOtaUpdateUseCase(this.repository);

  Future<Either<Failure, void>> call() async {
    return await repository.abortOtaUpdate();
  }
}