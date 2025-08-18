import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/services/max_pull_data_service.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import 'max_pull_session_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

part 'max_pull_data_provider.g.dart';

/// Provider for max pull data service
@riverpod
MaxPullDataService maxPullDataService(MaxPullDataServiceRef ref) {
  final repository = ref.watch(maxPullSessionRepositoryProvider);
  return MaxPullDataService(repository);
}

/// Provider for max pull statistics
@riverpod
Future<MaxPullStatistics> maxPullStatistics(
  MaxPullStatisticsRef ref, {
  int? lookbackDays,
}) async {
  final authState = ref.watch(authControllerProvider);
  final userId = authState.user?.id;
  
  if (userId == null) {
    // Return default statistics if no user
    return MaxPullDataService.getDefaultStatistics();
  }
  
  final dataService = ref.watch(maxPullDataServiceProvider);
  final result = await dataService.getMaxPullStatistics(
    userId,
    lookbackDays: lookbackDays,
  );
  
  return result.fold(
    (failure) {
      // Return default statistics on failure
      return MaxPullDataService.getDefaultStatistics();
    },
    (statistics) => statistics,
  );
}

/// Provider for today's max pull specifically
@riverpod  
Future<double?> todaysMaxPull(TodaysMaxPullRef ref) async {
  final authState = ref.watch(authControllerProvider);
  final userId = authState.user?.id;
  
  if (userId == null) return null;
  
  final dataService = ref.watch(maxPullDataServiceProvider);
  final result = await dataService.getTodaysMaxPull(userId);
  
  return result.fold(
    (failure) => null,
    (maxPull) => maxPull,
  );
}

/// Provider to check if user has max pull data
@riverpod
Future<bool> hasMaxPullData(HasMaxPullDataRef ref) async {
  final authState = ref.watch(authControllerProvider);
  final userId = authState.user?.id;
  
  if (userId == null) return false;
  
  final dataService = ref.watch(maxPullDataServiceProvider);
  final result = await dataService.hasMaxPullData(userId);
  
  return result.fold(
    (failure) => false,
    (hasData) => hasData,
  );
}