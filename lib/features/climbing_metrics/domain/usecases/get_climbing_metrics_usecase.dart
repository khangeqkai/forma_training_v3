import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/climbing_metrics_entity.dart';
import '../repositories/climbing_metrics_repository.dart';

class GetClimbingMetricsUsecase {
  final ClimbingMetricsRepository repository;

  GetClimbingMetricsUsecase(this.repository);

  Future<Either<Failure, ClimbingMetricsEntity>> call(String userId) async {
    final result = await repository.getClimbingMetrics(userId);
    
    return result.fold(
      (failure) {
        return Left(failure);
      },
      (metrics) {
        return Right(metrics);
      },
    );
  }
}