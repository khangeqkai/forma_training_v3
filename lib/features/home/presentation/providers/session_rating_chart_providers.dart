import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/datasources/session_rating_chart_remote_datasource.dart';
import '../../data/repositories/session_rating_chart_repository_impl.dart';
import '../../domain/repositories/session_rating_chart_repository.dart';
import '../../domain/usecases/get_session_rating_distribution_usecase.dart';

part 'session_rating_chart_providers.g.dart';

/// Provides Supabase client
@riverpod
SupabaseClient supabaseClient(Ref ref) {
  return Supabase.instance.client;
}

/// Provides session rating chart remote data source
@riverpod
SessionRatingChartRemoteDataSource sessionRatingChartRemoteDataSource(
    Ref ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  return SessionRatingChartRemoteDataSourceImpl(supabaseClient);
}

/// Provides session rating chart repository
@riverpod
SessionRatingChartRepository sessionRatingChartRepository(Ref ref) {
  final remoteDataSource =
      ref.watch(sessionRatingChartRemoteDataSourceProvider);
  return SessionRatingChartRepositoryImpl(
    remoteDataSource: remoteDataSource,
  );
}

/// Provides get session rating distribution use case
@riverpod
GetSessionRatingDistributionUseCase getSessionRatingDistributionUseCase(
    Ref ref) {
  final repository = ref.watch(sessionRatingChartRepositoryProvider);
  return GetSessionRatingDistributionUseCase(repository);
}
