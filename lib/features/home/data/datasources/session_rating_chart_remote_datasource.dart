import '../../../../core/utils/stored_time.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/session_rating_chart_data_entity.dart';

abstract class SessionRatingChartRemoteDataSource {
  Future<SessionRatingChartDataEntity> getSessionRatingDistribution({
    required String userId,
    required SessionRatingDateRange dateRange,
  });
}

class SessionRatingChartRemoteDataSourceImpl
    implements SessionRatingChartRemoteDataSource {
  final SupabaseClient _supabaseClient;

  SessionRatingChartRemoteDataSourceImpl(this._supabaseClient);

  @override
  Future<SessionRatingChartDataEntity> getSessionRatingDistribution({
    required String userId,
    required SessionRatingDateRange dateRange,
  }) async {
    try {
      // Calculate date range (max 90 days)
      final endDate = DateTime.now();
      final startDate = endDate.subtract(Duration(days: dateRange.days));

      // Query max pull sessions ONLY (only table with session_rating)
      final maxPullSessions = await _supabaseClient
          .from('maxpull_sessions')
          .select('session_rating')
          .eq('user_id', userId)
          .gte('created_at', StoredTime.formatUtcInstant(startDate))
          .lte('created_at', StoredTime.formatUtcInstant(endDate)) as List<dynamic>;

      // Count distribution
      final Map<String, int> ratingCounts = {
        'very_easy': 0,
        'easy': 0,
        'moderate': 0,
        'hard': 0,
        'very_hard': 0,
      };

      for (final session in maxPullSessions) {
        final rating = session['session_rating'] as String?;
        if (rating != null && ratingCounts.containsKey(rating)) {
          ratingCounts[rating] = ratingCounts[rating]! + 1;
        }
      }

      // Build distribution list
      final distribution = ratingCounts.entries
          .map((entry) => RatingDistribution(
                rating: entry.key,
                count: entry.value,
              ))
          .toList();

      return SessionRatingChartDataEntity(
        distribution: distribution,
        totalSessions: maxPullSessions.length,
        startDate: startDate,
        endDate: endDate,
        dateRange: dateRange,
      );
    } on PostgrestException catch (e) {
      throw NetworkFailure(
        'Database error: ${e.message}',
        'session_rating_distribution_failed',
      );
    } catch (e) {
      throw NetworkFailure(
        'Failed to get session rating distribution: $e',
        'session_rating_distribution_failed',
      );
    }
  }
}
