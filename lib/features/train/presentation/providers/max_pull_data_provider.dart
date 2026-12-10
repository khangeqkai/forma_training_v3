import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/errors/failures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/max_pull_data_service.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import 'max_pull_session_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/providers/first_sync_provider.dart';

part 'max_pull_data_provider.g.dart';

/// Failure code of [maxPullStatisticsByDevice] when the device has no max
/// pull yet. Any other failure means the statistics could not be read.
const noMaxPullDataCode = 'no_device_data_error';

/// Provider for max pull data service
@riverpod
MaxPullDataService maxPullDataService(Ref ref) {
  final repository = ref.watch(maxPullSessionRepositoryProvider);
  return MaxPullDataService(repository);
}

/// Provider for today's max pull specifically
@riverpod  
Future<double?> todaysMaxPull(Ref ref) async {
  // Loads again once the first sync has brought the data
  ref.watch(firstSyncProvider);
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
Future<bool> hasMaxPullData(Ref ref) async {
  // Loads again once the first sync has brought the data
  ref.watch(firstSyncProvider);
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

/// Provider for device-specific max pull statistics (for structured training target calculations)
@riverpod
Future<MaxPullStatistics> maxPullStatisticsByDevice(
  Ref ref,
  String deviceId, {
  int? lookbackDays,
}) async {
  // Loads again once the first sync has brought the data
  ref.watch(firstSyncProvider);
  final authState = ref.watch(authControllerProvider);
  final userId = authState.user?.id;

  if (userId == null) {
    // NO-FALLBACK: never fabricate default statistics. Fail fast so callers
    // (which already guard via try/catch and .when(error)) block the action.
    throw const NetworkFailure(
      'No authenticated user. Please sign in to load max pull data.',
      'no_authenticated_user_error',
    );
  }

  final dataService = ref.watch(maxPullDataServiceProvider);
  final result = await dataService.getMaxPullStatisticsByDevice(
    userId,
    deviceId,
    lookbackDays: lookbackDays,
  );
  
  return result.fold(
    (failure) => throw failure, // Throw error instead of silent fallback
    (statistics) {
      // Check if we got valid statistics (not all null)
      if (statistics.allTimeMax == null && statistics.averageMax == null) {
        throw const NetworkFailure(
          'No valid max pull data found for this device. Please complete at least one max pull session with this device.',
          noMaxPullDataCode,
        );
      }
      return statistics;
    },
  );
}

/// Provider for device-specific today's max pull
@riverpod  
Future<double?> todaysMaxPullByDevice(Ref ref, String deviceId) async {
  // Loads again once the first sync has brought the data
  ref.watch(firstSyncProvider);
  final authState = ref.watch(authControllerProvider);
  final userId = authState.user?.id;
  
  if (userId == null) return null;
  
  final dataService = ref.watch(maxPullDataServiceProvider);
  final result = await dataService.getTodaysMaxPullByDevice(userId, deviceId);
  
  return result.fold(
    (failure) => null,
    (maxPull) => maxPull,
  );
}

/// Provider to check if user has max pull data for a specific device
@riverpod
Future<bool> hasMaxPullDataForDevice(Ref ref, String deviceId) async {
  // Loads again once the first sync has brought the data
  ref.watch(firstSyncProvider);
  final authState = ref.watch(authControllerProvider);
  final userId = authState.user?.id;
  
  if (userId == null) return false;
  
  final dataService = ref.watch(maxPullDataServiceProvider);
  final result = await dataService.hasMaxPullDataForDevice(userId, deviceId);
  
  return result.fold(
    (failure) => false,
    (hasData) => hasData,
  );
}