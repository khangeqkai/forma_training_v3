import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/max_pull_session_repository.dart';

class DeleteMaxPullSessionUseCase {
  final MaxPullSessionRepository repository;

  DeleteMaxPullSessionUseCase(this.repository);

  Future<Either<Failure, void>> call(DeleteMaxPullSessionParams params) async {
    return await repository.deleteMaxPullSession(params.sessionId);
  }
}

class DeleteMaxPullSessionParams {
  final String sessionId;

  DeleteMaxPullSessionParams({
    required this.sessionId,
  });
}