import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/climbing_metrics_entity.dart';

abstract class ClimbingMetricsRepository {
  Future<Either<Failure, ClimbingMetricsEntity>> createClimbingMetrics(
      ClimbingMetricsEntity metrics);
  Future<Either<Failure, ClimbingMetricsEntity>> getClimbingMetrics(
      String userId);
  Future<Either<Failure, ClimbingMetricsEntity>> updateClimbingMetrics(
      ClimbingMetricsEntity metrics);
  Future<Either<Failure, void>> deleteClimbingMetrics(String userId);
}
