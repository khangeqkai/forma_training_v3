import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/endurance_session_repository.dart';
import '../../domain/repositories/endurance_rep_breakdown_repository.dart';
import '../../domain/services/endurance_session_save_service.dart';
import '../../domain/services/enhanced_endurance_session_save_service.dart';
import '../../data/repositories/endurance_session_repository_impl.dart';
import '../../data/repositories/endurance_rep_breakdown_repository_impl.dart';
import '../../data/datasources/endurance_session_local_datasource.dart';
import '../../data/datasources/endurance_session_remote_datasource.dart';
import '../../data/datasources/endurance_rep_breakdown_local_datasource.dart';
import '../../data/datasources/endurance_rep_breakdown_remote_datasource.dart';

part 'endurance_session_providers.g.dart';

// Simple notifier to track when we're in "LH IN X" / "RH IN X" countdown
@riverpod
class EnduranceCountdownVisibility extends _$EnduranceCountdownVisibility {
  @override
  bool build() {
    return false; // false = show chart, true = hide chart during countdown
  }
  
  void showCountdown() {
    state = true; // Hide chart during "LH IN X" / "RH IN X" 
  }
  
  void hideCountdown() {
    state = false; // Show chart normally
  }
}

// Data sources
@riverpod
EnduranceSessionLocalDataSource enduranceSessionLocalDataSource(Ref ref) {
  return EnduranceSessionLocalDataSourceImpl();
}

@riverpod
EnduranceSessionRemoteDataSource enduranceSessionRemoteDataSource(Ref ref) {
  return EnduranceSessionRemoteDataSourceImpl();
}

// Repository
@riverpod
EnduranceSessionRepository enduranceSessionRepository(Ref ref) {
  return EnduranceSessionRepositoryImpl(
    localDataSource: ref.read(enduranceSessionLocalDataSourceProvider),
    remoteDataSource: ref.read(enduranceSessionRemoteDataSourceProvider),
  );
}

// Services
@riverpod
EnduranceSessionSaveService enduranceSessionSaveService(Ref ref) {
  return EnduranceSessionSaveService(
    ref.read(enduranceSessionRepositoryProvider),
  );
}

// Rep breakdown data sources  
@riverpod
EnduranceRepBreakdownLocalDataSource enduranceRepBreakdownLocalDataSource(Ref ref) {
  return EnduranceRepBreakdownLocalDataSourceImpl();
}

@riverpod
EnduranceRepBreakdownRemoteDataSource enduranceRepBreakdownRemoteDataSource(Ref ref) {
  return EnduranceRepBreakdownRemoteDataSourceImpl();
}

// Rep breakdown repository
@riverpod
EnduranceRepBreakdownRepository enduranceRepBreakdownRepository(Ref ref) {
  return EnduranceRepBreakdownRepositoryImpl(
    localDataSource: ref.read(enduranceRepBreakdownLocalDataSourceProvider),
    remoteDataSource: ref.read(enduranceRepBreakdownRemoteDataSourceProvider),
  );
}

// Enhanced save service with rep breakdown
@riverpod
EnhancedEnduranceSessionSaveService enhancedEnduranceSessionSaveService(Ref ref) {
  return EnhancedEnduranceSessionSaveService(
    sessionRepository: ref.read(enduranceSessionRepositoryProvider),
    breakdownRepository: ref.read(enduranceRepBreakdownRepositoryProvider),
  );
}