import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/seven_day_effort_stats_entity.dart';
import '../services/effort_stats_calculation_service.dart';
import '../../../train/domain/repositories/max_pull_session_repository.dart';
import '../../../train/domain/repositories/endurance_session_repository.dart';

class GetSevenDayEffortDataUseCase {
  final MaxPullSessionRepository _sessionRepository;
  final EnduranceSessionRepository _enduranceRepository;
  final EffortStatsCalculationService _calculationService;

  GetSevenDayEffortDataUseCase(
    this._sessionRepository,
    this._enduranceRepository,
    this._calculationService,
  );

  /// Get 7-day effort data ending on a specific date
  Future<Either<Failure, SevenDayEffortStatsEntity>> call({
    required String userId,
    DateTime? endDate,
  }) async {
    try {
      final DateTime filterEndDate = endDate ?? DateTime.now();
      
      // Calculate the 7-day window (6 days back + current day)
      final startDate = DateTime(
        filterEndDate.year,
        filterEndDate.month,
        filterEndDate.day,
      ).subtract(const Duration(days: 6));

      // Ensure we include the entire end day
      final endOfDay = DateTime(
        filterEndDate.year,
        filterEndDate.month,
        filterEndDate.day,
        23,
        59,
        59,
        999,
      );
      
      // Get both max pull and endurance sessions within the 7-day window
      final maxPullSessionsResult = await _sessionRepository.getMaxPullSessionsByDateRange(
        userId,
        startDate,
        endOfDay,
      );
      
      final enduranceSessionsResult = await _enduranceRepository.getEnduranceSessionsByDateRange(
        userId,
        startDate,
        endOfDay,
      );

      return maxPullSessionsResult.fold(
        (failure) => Left(failure),
        (maxPullSessions) {
          return enduranceSessionsResult.fold(
            (failure) => Left(failure),
            (enduranceSessions) {
              try {
                final stats = _calculationService.calculateSevenDayEffort(
                  maxPullSessions,
                  enduranceSessions,
                  filterEndDate,
                );
                return Right(stats);
              } catch (e) {
                return Left(DatabaseFailure(
                  'Failed to calculate 7-day effort statistics: ${e.toString()}',
                  'calculation_error',
                ));
              }
            },
          );
        },
      );
    } catch (e) {
      return Left(DatabaseFailure(
        'Failed to fetch 7-day effort data: ${e.toString()}',
        'usecase_error',
      ));
    }
  }

  /// Get current 7-day effort data (ending today)
  Future<Either<Failure, SevenDayEffortStatsEntity>> getCurrentSevenDayEffort({
    required String userId,
  }) async {
    return call(userId: userId, endDate: DateTime.now());
  }

  /// Get 7-day effort data for a specific week
  Future<Either<Failure, SevenDayEffortStatsEntity>> getWeekEffort({
    required String userId,
    required DateTime weekStartDate,
  }) async {
    final weekEndDate = weekStartDate.add(const Duration(days: 6));
    return call(userId: userId, endDate: weekEndDate);
  }
}