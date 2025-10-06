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
    print('[SessionRatingDataSource] Getting distribution for user: $userId, range: $dateRange');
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

      print('[SessionRatingDataSource] Date range: $startDate to $endDate');

      // Query max pull sessions
      print('[SessionRatingDataSource] Querying maxpull_sessions...');
      var maxPullQuery = _supabaseClient
          .from('maxpull_sessions')
          .select('session_rating')
          .eq('user_id', userId)
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String());

      // Query sustainable force sessions
      print('[SessionRatingDataSource] Querying sustainableforce_sessions...');
      var sustainableForceQuery = _supabaseClient
          .from('sustainableforce_sessions')
          .select('session_rating')
          .eq('user_id', userId)
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String());

      // Execute queries in parallel
      print('[SessionRatingDataSource] Executing queries...');
      final results = await Future.wait([
        maxPullQuery,
        sustainableForceQuery,
      ]);

      print('[SessionRatingDataSource] Query results received');

      final maxPullSessions = results[0] as List<dynamic>;
      final sustainableForceSessions = results[1] as List<dynamic>;

      print('[SessionRatingDataSource] Max pull sessions: ${maxPullSessions.length}');
      print('[SessionRatingDataSource] Sustainable force sessions: ${sustainableForceSessions.length}');

      // Combine all sessions
      final allSessions = [
        ...maxPullSessions,
        ...sustainableForceSessions,
      ];

      print('[SessionRatingDataSource] Total sessions: ${allSessions.length}');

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

      print('[SessionRatingDataSource] Distribution built successfully');
      return SessionRatingChartDataEntity(
        distribution: distribution,
        totalSessions: allSessions.length,
        startDate: startDate,
        endDate: endDate,
        dateRange: dateRange,
      );
    } on PostgrestException catch (e) {
      print('[SessionRatingDataSource] PostgrestException: ${e.message}');
      print('[SessionRatingDataSource] Details: ${e.details}');
      print('[SessionRatingDataSource] Hint: ${e.hint}');
      throw NetworkFailure(
        'Database error: ${e.message}',
        'session_rating_distribution_failed',
      );
    } catch (e, stackTrace) {
      print('[SessionRatingDataSource] Exception: $e');
      print('[SessionRatingDataSource] Stack trace: $stackTrace');
      throw NetworkFailure(
        'Failed to get session rating distribution: $e',
        'session_rating_distribution_failed',
      );
    }
  }
}
