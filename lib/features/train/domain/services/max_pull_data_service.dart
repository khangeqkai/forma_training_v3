import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/max_pull_session_repository.dart';
import 'max_pull_statistics_service.dart';

/// Service to fetch max pull data and provide statistics for endurance training
class MaxPullDataService {
  final MaxPullSessionRepository _repository;
  final MaxPullStatisticsService _statisticsService;
  
  MaxPullDataService(this._repository) 
      : _statisticsService = MaxPullStatisticsService();
  
  /// Get comprehensive max pull statistics for a user
  /// Used for structured training target calculations
  Future<Either<Failure, MaxPullStatistics>> getMaxPullStatistics(
    String userId, {
    int? lookbackDays, // Optional: limit to recent N days
  }) async {
    try {
      if (lookbackDays != null) {
        // Get sessions within specific date range
        final endDate = DateTime.now();
        final startDate = endDate.subtract(Duration(days: lookbackDays));
        
        final result = await _repository.getMaxPullSessionsByDateRange(
          userId,
          startDate,
          endDate,
        );
        
        return result.fold(
          (failure) => Left(failure),
          (sessionsList) => Right(_statisticsService.calculateStatistics(sessionsList)),
        );
      } else {
        // Get all sessions for comprehensive statistics
        final result = await _repository.getMaxPullSessions(userId);
        
        return result.fold(
          (failure) => Left(failure),
          (sessionsList) => Right(_statisticsService.calculateStatistics(sessionsList)),
        );
      }
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to calculate max pull statistics: $e',
        'max_pull_statistics_error',
      ));
    }
  }
  
  /// Get statistics for a specific hand
  Future<Either<Failure, MaxPullStatistics>> getHandStatistics(
    String userId,
    HandType hand, {
    int? lookbackDays,
  }) async {
    try {
      final result = lookbackDays != null
          ? await _repository.getMaxPullSessionsByDateRange(
              userId,
              DateTime.now().subtract(Duration(days: lookbackDays)),
              DateTime.now(),
            )
          : await _repository.getMaxPullSessions(userId);
      
      return result.fold(
        (failure) => Left(failure),
        (sessions) => Right(_statisticsService.calculateHandStatistics(sessions, hand)),
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to calculate hand statistics: $e',
        'hand_statistics_error',
      ));
    }
  }
  
  /// Get performance trend analysis
  Future<Either<Failure, PerformanceTrend>> getPerformanceTrend(
    String userId,
  ) async {
    try {
      // Get last 14 days of data for trend analysis
      final endDate = DateTime.now();
      final startDate = endDate.subtract(const Duration(days: 14));
      
      final result = await _repository.getMaxPullSessionsByDateRange(
        userId,
        startDate,
        endDate,
      );
      
      return result.fold(
        (failure) => Left(failure),
        (sessions) => Right(_statisticsService.calculateTrend(sessions)),
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to calculate performance trend: $e',
        'performance_trend_error',
      ));
    }
  }
  
  /// Get today's best max pull (for "% Today's Max Pull" mode)
  Future<Either<Failure, double?>> getTodaysMaxPull(String userId) async {
    try {
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final todayEnd = todayStart.add(const Duration(days: 1));
      
      final result = await _repository.getMaxPullSessionsByDateRange(
        userId,
        todayStart,
        todayEnd,
      );
      
      return result.fold(
        (failure) => Left(failure),
        (sessions) {
          if (sessions.isEmpty) {
            return const Right(null);
          }
          
          final statistics = _statisticsService.calculateStatistics(sessions);
          return Right(statistics.todaysMax);
        },
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to get today\'s max pull: $e',
        'todays_max_pull_error',
      ));
    }
  }
  
  /// Get recent max pull (best of last N sessions)
  Future<Either<Failure, double?>> getRecentMaxPull(
    String userId, {
    int sessionCount = 5,
  }) async {
    try {
      final result = await _repository.getRecentMaxPullSessions(
        userId,
        limit: sessionCount,
      );
      
      return result.fold(
        (failure) => Left(failure),
        (sessions) {
          if (sessions.isEmpty) {
            return const Right(null);
          }
          
          final statistics = _statisticsService.calculateStatistics(sessions);
          return Right(statistics.allTimeMax);
        },
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to get recent max pull: $e',
        'recent_max_pull_error',
      ));
    }
  }
  
  /// Check if user has any max pull data
  Future<Either<Failure, bool>> hasMaxPullData(String userId) async {
    try {
      final result = await _repository.getRecentMaxPullSessions(
        userId,
        limit: 1,
      );
      
      return result.fold(
        (failure) => Left(failure),
        (sessions) => Right(sessions.isNotEmpty),
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to check max pull data: $e',
        'check_max_pull_data_error',
      ));
    }
  }
  
  /// Get comprehensive max pull statistics for a user with a specific device
  /// Used for device-specific endurance target calculations
  Future<Either<Failure, MaxPullStatistics>> getMaxPullStatisticsByDevice(
    String userId,
    String deviceId, {
    int? lookbackDays, // Optional: limit to recent N days
  }) async {
    try {
      if (lookbackDays != null) {
        // Get sessions within specific date range for the device
        final endDate = DateTime.now();
        final startDate = endDate.subtract(Duration(days: lookbackDays));
        
        final result = await _repository.getMaxPullSessionsByDeviceAndDateRange(
          userId,
          deviceId,
          startDate,
          endDate,
        );
        
        return result.fold(
          (failure) => Left(failure),
          (sessionsList) => Right(_statisticsService.calculateStatistics(sessionsList)),
        );
      } else {
        // Get all sessions for the device for comprehensive statistics
        final result = await _repository.getMaxPullSessionsByDevice(userId, deviceId);
        
        return result.fold(
          (failure) => Left(failure),
          (sessionsList) => Right(_statisticsService.calculateStatistics(sessionsList)),
        );
      }
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to calculate device-specific max pull statistics: $e',
        'device_max_pull_statistics_error',
      ));
    }
  }
  
  /// Get statistics for a specific hand with a specific device
  Future<Either<Failure, MaxPullStatistics>> getHandStatisticsByDevice(
    String userId,
    String deviceId,
    HandType hand, {
    int? lookbackDays,
  }) async {
    try {
      final result = lookbackDays != null
          ? await _repository.getMaxPullSessionsByDeviceAndDateRange(
              userId,
              deviceId,
              DateTime.now().subtract(Duration(days: lookbackDays)),
              DateTime.now(),
            )
          : await _repository.getMaxPullSessionsByDevice(userId, deviceId);
      
      return result.fold(
        (failure) => Left(failure),
        (sessions) => Right(_statisticsService.calculateHandStatistics(sessions, hand)),
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to calculate device-specific hand statistics: $e',
        'device_hand_statistics_error',
      ));
    }
  }
  
  /// Get performance trend analysis for a specific device
  Future<Either<Failure, PerformanceTrend>> getPerformanceTrendByDevice(
    String userId,
    String deviceId,
  ) async {
    try {
      // Get last 14 days of data for trend analysis
      final endDate = DateTime.now();
      final startDate = endDate.subtract(const Duration(days: 14));
      
      final result = await _repository.getMaxPullSessionsByDeviceAndDateRange(
        userId,
        deviceId,
        startDate,
        endDate,
      );
      
      return result.fold(
        (failure) => Left(failure),
        (sessions) => Right(_statisticsService.calculateTrend(sessions)),
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to calculate device-specific performance trend: $e',
        'device_performance_trend_error',
      ));
    }
  }
  
  /// Get today's best max pull for a specific device (for "% Today's Max Pull" mode)
  Future<Either<Failure, double?>> getTodaysMaxPullByDevice(String userId, String deviceId) async {
    try {
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final todayEnd = todayStart.add(const Duration(days: 1));
      
      final result = await _repository.getMaxPullSessionsByDeviceAndDateRange(
        userId,
        deviceId,
        todayStart,
        todayEnd,
      );
      
      return result.fold(
        (failure) => Left(failure),
        (sessions) {
          if (sessions.isEmpty) {
            return const Right(null);
          }
          
          final statistics = _statisticsService.calculateStatistics(sessions);
          return Right(statistics.todaysMax);
        },
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to get today\'s max pull for device: $e',
        'device_todays_max_pull_error',
      ));
    }
  }
  
  /// Get recent max pull for a specific device (best of last N sessions)
  Future<Either<Failure, double?>> getRecentMaxPullByDevice(
    String userId,
    String deviceId, {
    int sessionCount = 5,
  }) async {
    try {
      // Get device-specific sessions and limit by sessionCount
      final result = await _repository.getMaxPullSessionsByDevice(userId, deviceId);
      
      return result.fold(
        (failure) => Left(failure),
        (allSessions) {
          if (allSessions.isEmpty) {
            return const Right(null);
          }
          
          // Take only the most recent sessions (they're already ordered by created_at DESC)
          final recentSessions = allSessions.take(sessionCount).toList();
          final statistics = _statisticsService.calculateStatistics(recentSessions);
          return Right(statistics.allTimeMax);
        },
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to get recent max pull for device: $e',
        'device_recent_max_pull_error',
      ));
    }
  }
  
  /// Check if user has any max pull data for a specific device
  Future<Either<Failure, bool>> hasMaxPullDataForDevice(String userId, String deviceId) async {
    try {
      final result = await _repository.getMaxPullSessionsByDevice(userId, deviceId);
      
      return result.fold(
        (failure) => Left(failure),
        (sessions) => Right(sessions.isNotEmpty),
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to check max pull data for device: $e',
        'check_device_max_pull_data_error',
      ));
    }
  }

  /// Get fallback values when no data is available
  static MaxPullStatistics getDefaultStatistics() {
    // Reasonable fallback values for users with no max pull history
    return const MaxPullStatistics(
      allTimeMax: 40.0,        // Default 40kg max pull
      averageMax: 35.0,        // Default 35kg average
      todaysMax: null,         // No today's data
      leftHandMax: 40.0,       
      rightHandMax: 40.0,
      combinedMax: 40.0,
    );
  }
}