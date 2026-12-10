import '../../../../core/errors/failures.dart';
import '../../../../core/utils/stored_time.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../../domain/entities/session_rating_chart_data_entity.dart';

abstract class SessionRatingChartLocalDataSource {
  Future<SessionRatingChartDataEntity> getSessionRatingDistribution({
    required String userId,
    required SessionRatingDateRange dateRange,
  });
}

/// Counts session ratings from the local database, so the chart works
/// offline and includes sessions that have not uploaded yet.
class SessionRatingChartLocalDataSourceImpl
    implements SessionRatingChartLocalDataSource {
  const SessionRatingChartLocalDataSourceImpl();

  static const _ratings = ['very_easy', 'easy', 'moderate', 'hard', 'very_hard'];

  @override
  Future<SessionRatingChartDataEntity> getSessionRatingDistribution({
    required String userId,
    required SessionRatingDateRange dateRange,
  }) async {
    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: dateRange.days));

    try {
      // Only max pull sessions have a rating. Their times are UTC instants
      // stored in more than one text form, so compare with datetime().
      final rows = await db.getAll(
        'SELECT session_rating FROM $maxPullSessionsTable '
        'WHERE user_id = ? '
        'AND datetime(created_at) >= datetime(?) '
        'AND datetime(created_at) <= datetime(?)',
        [
          userId,
          StoredTime.formatUtcInstant(startDate),
          StoredTime.formatUtcInstant(endDate),
        ],
      );

      final counts = {for (final rating in _ratings) rating: 0};
      for (final row in rows) {
        final rating = row['session_rating'] as String?;
        if (rating != null && counts.containsKey(rating)) {
          counts[rating] = counts[rating]! + 1;
        }
      }

      return SessionRatingChartDataEntity(
        distribution: [
          for (final entry in counts.entries)
            RatingDistribution(rating: entry.key, count: entry.value),
        ],
        totalSessions: rows.length,
        startDate: startDate,
        endDate: endDate,
        dateRange: dateRange,
      );
    } catch (e) {
      throw DatabaseFailure(
        'Failed to get session rating distribution: $e',
        'session_rating_distribution_failed',
      );
    }
  }
}
