import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/errors/failures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/max_pull_data_service.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import 'max_pull_session_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

part 'max_pull_data_provider.g.dart';

/// Provider for max pull data service
@riverpod
MaxPullDataService maxPullDataService(Ref ref) {
  final repository = ref.watch(maxPullSessionRepositoryProvider);
  return MaxPullDataService(repository);
}

/// Provider for max pull statistics
@riverpod
Future<MaxPullStatistics> maxPullStatistics(
  Ref ref, {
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
Future<double?> todaysMaxPull(Ref ref) async {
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
  final authState = ref.watch(authControllerProvider);
  final userId = authState.user?.id;
  
  if (userId == null) {
    // Return default statistics if no user
    return MaxPullDataService.getDefaultStatistics();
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
          'no_device_data_error',
        );
      }
      return statistics;
    },
  );
}

/// Provider for device-specific today's max pull
@riverpod  
Future<double?> todaysMaxPullByDevice(Ref ref, String deviceId) async {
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

/// Provider for device+hand specific max pull statistics (for precise endurance calculations)
@riverpod
Future<MaxPullStatistics> maxPullStatisticsByDeviceAndHand(
  Ref ref,
  String deviceId,
  HandType hand, {
  int? lookbackDays,
}) async {
  final authState = ref.watch(authControllerProvider);
  final userId = authState.user?.id;
  
  if (userId == null) {
    return MaxPullDataService.getDefaultStatistics();
  }
  
  final dataService = ref.watch(maxPullDataServiceProvider);
  final result = await dataService.getHandStatisticsByDevice(
    userId,
    deviceId,
    hand,
    lookbackDays: lookbackDays,
  );
  
  return result.fold(
    (failure) => throw failure,
    (statistics) {
      // Check if we got valid statistics for the specific hand
      final handMax = hand == HandType.left ? statistics.leftHandMax : statistics.rightHandMax;
      if (handMax == null) {
        final handName = hand == HandType.left ? 'left' : 'right';
        throw NetworkFailure(
          'No valid $handName-hand data found for this device. Please complete at least one $handName-hand max pull session.',
          'no_device_hand_data_error',
        );
      }
      return statistics;
    },
  );
}