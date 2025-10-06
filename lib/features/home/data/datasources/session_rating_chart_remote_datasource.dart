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
      // Calculate date range
      final endDate = DateTime.now();
      final DateTime startDate;

      if (dateRange.days != null) {
        startDate = endDate.subtract(Duration(days: dateRange.days!));
      } else {
        // For "all time", use a very old date
        startDate = DateTime(2020, 1, 1);
      }

      // Query max pull sessions
      var maxPullQuery = _supabaseClient
          .from('maxpull_sessions')
          .select('session_rating')
          .eq('user_id', userId)
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String());

      // Query sustainable force sessions
      var sustainableForceQuery = _supabaseClient
          .from('sustainableforce_sessions')
          .select('session_rating')
          .eq('user_id', userId)
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String());

      // Execute queries in parallel
      final results = await Future.wait([
        maxPullQuery,
        sustainableForceQuery,
      ]);

      final maxPullSessions = results[0] as List<dynamic>;
      final sustainableForceSessions = results[1] as List<dynamic>;

      // Combine all sessions
      final allSessions = [
        ...maxPullSessions,
        ...sustainableForceSessions,
      ];

      // Count distribution
      final Map<String, int> ratingCounts = {
        'very_easy': 0,
        'easy': 0,
        'moderate': 0,
        'hard': 0,
        'very_hard': 0,
      };

      for (final session in allSessions) {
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
        totalSessions: allSessions.length,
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
