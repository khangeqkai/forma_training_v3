import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../domain/repositories/climbing_metrics_repository.dart';
import '../../domain/usecases/create_climbing_metrics_usecase.dart';
import '../../domain/usecases/get_climbing_metrics_usecase.dart';
import '../../data/repositories/climbing_metrics_repository_impl.dart';
import '../../data/datasources/climbing_metrics_local_datasource.dart';
import '../../data/datasources/climbing_metrics_remote_datasource.dart';
import '../../../train/domain/services/finger_strength_lookup_service.dart';

part 'climbing_metrics_providers.g.dart';

// Data sources
@riverpod
ClimbingMetricsLocalDataSource climbingMetricsLocalDataSource(Ref ref) {
  return ClimbingMetricsLocalDataSourceImpl();
}

@riverpod
ClimbingMetricsRemoteDataSource climbingMetricsRemoteDataSource(Ref ref) {
  return ClimbingMetricsRemoteDataSourceImpl(ref.read(supabaseClientProvider));
}

// Repository
@riverpod
ClimbingMetricsRepository climbingMetricsRepository(Ref ref) {
  return ClimbingMetricsRepositoryImpl(
    localDataSource: ref.read(climbingMetricsLocalDataSourceProvider),
    remoteDataSource: ref.read(climbingMetricsRemoteDataSourceProvider),
  );
}

// Use cases
@riverpod
CreateClimbingMetricsUsecase createClimbingMetricsUsecase(Ref ref) {
  return CreateClimbingMetricsUsecase(
      ref.read(climbingMetricsRepositoryProvider));
}

@riverpod
GetClimbingMetricsUsecase getClimbingMetricsUsecase(Ref ref) {
  return GetClimbingMetricsUsecase(ref.read(climbingMetricsRepositoryProvider));
}

// Services
@riverpod
FingerStrengthLookupService fingerStrengthLookupService(Ref ref) {
  return FingerStrengthLookupService();
}
