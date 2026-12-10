import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/datasources/session_rating_chart_local_datasource.dart';
import '../../data/repositories/session_rating_chart_repository_impl.dart';
import '../../domain/repositories/session_rating_chart_repository.dart';
import '../../domain/usecases/get_session_rating_distribution_usecase.dart';

part 'session_rating_chart_providers.g.dart';

/// Provides session rating chart repository
@riverpod
SessionRatingChartRepository sessionRatingChartRepository(Ref ref) {
  return const SessionRatingChartRepositoryImpl(
    localDataSource: SessionRatingChartLocalDataSourceImpl(),
  );
}

/// Provides get session rating distribution use case
@riverpod
GetSessionRatingDistributionUseCase getSessionRatingDistributionUseCase(
    Ref ref) {
  final repository = ref.watch(sessionRatingChartRepositoryProvider);
  return GetSessionRatingDistributionUseCase(repository);
}
