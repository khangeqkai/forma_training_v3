import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/sustainable_force_session_repository.dart';

class DeleteSustainableForceSessionUseCase {
  final SustainableForceSessionRepository repository;

  DeleteSustainableForceSessionUseCase(this.repository);

  Future<Either<Failure, void>> call(String sessionId) async {
    return await repository.deleteSustainableForceSession(sessionId);
  }
}