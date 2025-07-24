import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/climbing_metrics_entity.dart';
import '../repositories/climbing_metrics_repository.dart';

class CreateClimbingMetricsUsecase {
  final ClimbingMetricsRepository repository;

  CreateClimbingMetricsUsecase(this.repository);

  Future<Either<Failure, ClimbingMetricsEntity>> call(
      ClimbingMetricsEntity metrics) async {
    final result = await repository.createClimbingMetrics(metrics);

    return result.fold(
      (failure) {
        return Left(failure);
      },
      (createdMetrics) {
        return Right(createdMetrics);
      },
    );
  }
}
