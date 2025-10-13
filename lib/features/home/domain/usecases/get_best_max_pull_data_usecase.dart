import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/best_max_pull_stats_entity.dart';
import '../services/max_pull_stats_calculation_service.dart';
import '../../../train/domain/repositories/max_pull_session_repository.dart';

class GetBestMaxPullDataUseCase {
  final MaxPullSessionRepository _sessionRepository;
  final MaxPullStatsCalculationService _calculationService;

  GetBestMaxPullDataUseCase(
    this._sessionRepository,
    this._calculationService,
  );

  /// Get best max pull data up to a specific date
  Future<Either<Failure, BestMaxPullStatsEntity>> call({
    required String userId,
    DateTime? upToDate,
    String? deviceId,
    String? deviceName,
  }) async {
    try {
      final DateTime filterDate = upToDate ?? DateTime.now();

      // Ensure we include the entire selected day by setting time to end of day
      final DateTime endOfDay = DateTime(
        filterDate.year,
        filterDate.month,
        filterDate.day,
        23,
        59,
        59,
        999,
      );

      // Get sessions up to the specified date (end of day)
      final sessionsResult = await _sessionRepository.getMaxPullSessionsByDateRange(
        userId,
        DateTime(2020, 1, 1), // Start from beginning of time
        endOfDay,
      );

      return sessionsResult.fold(
        (failure) => Left(failure),
        (sessions) {
          // The sessions are already filtered by the repository, so no need to filter again
          final stats = _calculationService.calculateBestStats(
            sessions,
            upToDate: endOfDay,
            deviceId: deviceId,
            deviceName: deviceName,
          );
          return Right(stats);
        },
      );
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to calculate best max pull data',
        'calculation_error',
      ));
    }
  }

  /// Get best max pull data for a specific date range
  Future<Either<Failure, BestMaxPullStatsEntity>> callForDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final sessionsResult = await _sessionRepository.getMaxPullSessionsByDateRange(
        userId,
        startDate,
        endDate,
      );

      return sessionsResult.fold(
        (failure) => Left(failure),
        (sessions) {
          final stats = _calculationService.calculateBestStatsInRange(
            sessions,
            startDate,
            endDate,
          );
          return Right(stats);
        },
      );
    } catch (e) {
      return const Left(DatabaseFailure(
        'Failed to calculate best max pull data for date range',
        'calculation_error',
      ));
    }
  }
}