import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/services/realtime_rep_breakdown_service.dart';
import '../../data/repositories/endurance_rep_breakdown_repository_impl.dart';
import '../../data/datasources/endurance_rep_breakdown_remote_datasource.dart';
import '../../data/datasources/endurance_rep_breakdown_local_datasource.dart';

part 'realtime_rep_breakdown_providers.g.dart';

/// Provider for the remote data source
@riverpod
EnduranceRepBreakdownRemoteDataSource enduranceRepBreakdownRemoteDataSource(
  Ref ref,
) {
  return EnduranceRepBreakdownRemoteDataSourceImpl();
}

/// Provider for the local data source
@riverpod
EnduranceRepBreakdownLocalDataSource enduranceRepBreakdownLocalDataSource(
  Ref ref,
) {
  return EnduranceRepBreakdownLocalDataSourceImpl();
}

/// Provider for the rep breakdown repository
@riverpod
EnduranceRepBreakdownRepositoryImpl enduranceRepBreakdownRepository(
  Ref ref,
) {
  return EnduranceRepBreakdownRepositoryImpl(
    remoteDataSource: ref.watch(enduranceRepBreakdownRemoteDataSourceProvider),
    localDataSource: ref.watch(enduranceRepBreakdownLocalDataSourceProvider),
  );
}

/// Provider for the real-time rep breakdown service
@riverpod
RealTimeRepBreakdownService realTimeRepBreakdownService(
  Ref ref,
) {
  return RealTimeRepBreakdownService(
    breakdownRepository: ref.watch(enduranceRepBreakdownRepositoryProvider),
  );
}