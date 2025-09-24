import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/sustainable_force_session_repository.dart';
import 'max_pull_statistics_service.dart';

/// Service to fetch sustainable force data and provide statistics for endurance training
class SustainableForceDataService {
  final SustainableForceSessionRepository _repository;
  final MaxPullStatisticsService _statisticsService;

  SustainableForceDataService(this._repository)
      : _statisticsService = MaxPullStatisticsService();

  /// Get comprehensive sustainable force statistics for a user
  /// Used for endurance target calculations
  Future<Either<Failure, MaxPullStatistics>> getSustainableForceStatistics(
    String userId, {
    int? lookbackDays, // Optional: limit to recent N days
  }) async {
    try {
      if (lookbackDays != null) {
        // Get sessions within specific date range
        final endDate = DateTime.now();
        final startDate = endDate.subtract(Duration(days: lookbackDays));

        final result = await _repository.getSustainableForceSessionsByDateRange(
          userId,
          startDate,
          endDate,
        );

        return result.fold(
          (failure) => Left(failure),
          (sessionsList) {
            // For now, return empty statistics since we don't have a generic stats service
            // TODO: Create a generic force statistics service
            return const Right(MaxPullStatistics(
              allTimeMax: null,
              averageMax: null,
              todaysMax: null,
              leftHandMax: null,
              rightHandMax: null,
              combinedMax: null,
            ));
          },
        );
      } else {
        // Get all sessions for comprehensive statistics
        final result = await _repository.getSustainableForceSessions(userId);

        return result.fold(
          (failure) => Left(failure),
          (sessionsList) {
            // For now, return empty statistics since we don't have a generic stats service
            // TODO: Create a generic force statistics service
            return const Right(MaxPullStatistics(
              allTimeMax: null,
              averageMax: null,
              todaysMax: null,
              leftHandMax: null,
              rightHandMax: null,
              combinedMax: null,
            ));
          },
        );
      }
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to calculate sustainable force statistics: $e',
        'sustainable_force_statistics_error',
      ));
    }
  }

  /// Get the best sustainable force session for a user
  Future<Either<Failure, double?>> getBestSustainableForce(String userId) async {
    try {
      final result = await _repository.getSustainableForceSessions(userId);

      return result.fold(
        (failure) => Left(failure),
        (sessionsList) {
          if (sessionsList.isEmpty) {
            return const Right(null);
          }

          // Find the maximum force across all sessions
          double bestForce = 0.0;
          for (final session in sessionsList) {
            final sessionMax = session.maxPullLeft > session.maxPullRight ? session.maxPullLeft : session.maxPullRight;
            if (sessionMax > bestForce) {
              bestForce = sessionMax;
            }
          }

          return Right(bestForce > 0 ? bestForce : null);
        },
      );
    } catch (e) {
      return Left(NetworkFailure(
        'Failed to get best sustainable force: $e',
        'best_sustainable_force_error',
      ));
    }
  }

  /// Helper method to convert SustainableForceSessionEntity to MaxPullSessionEntity for statistics compatibility
  /// This allows reuse of existing statistics service without code duplication
  dynamic _createMaxPullSessionFromSustainableForce(dynamic sustainableForceSession) {
    // Create a map that matches MaxPullSessionEntity structure
    return {
      'id': sustainableForceSession.id,
      'userId': sustainableForceSession.userId,
      'sessionRating': sustainableForceSession.sessionRating,
      'deviceId': sustainableForceSession.deviceId,
      'deviceName': sustainableForceSession.deviceName,
      'deviceSizeMm': sustainableForceSession.deviceSizeMm,
      'deviceColorHex': sustainableForceSession.deviceColorHex,
      'notes': sustainableForceSession.notes,
      'currentWeight': sustainableForceSession.currentWeight,
      'boulderingScale': sustainableForceSession.boulderingScale,
      'boulderingGrade': sustainableForceSession.boulderingGrade,
      'sportClimbingScale': sustainableForceSession.sportClimbingScale,
      'sportClimbingGrade': sustainableForceSession.sportClimbingGrade,
      'maxPullLeft': sustainableForceSession.maxPullLeft,
      'maxPullRight': sustainableForceSession.maxPullRight,
      'workloadLeft': sustainableForceSession.workloadLeft,
      'workloadRight': sustainableForceSession.workloadRight,
      'temporalDataBlob': sustainableForceSession.temporalDataBlob,
      'createdAt': sustainableForceSession.createdAt,
      'updatedAt': sustainableForceSession.updatedAt,
    };
  }
}