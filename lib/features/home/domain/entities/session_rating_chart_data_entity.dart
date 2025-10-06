import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_rating_chart_data_entity.freezed.dart';

/// Date range options for session rating chart
enum SessionRatingDateRange {
  sevenDays,
  thirtyDays,
  ninetyDays,
  allTime;

  String get displayName {
    switch (this) {
      case SessionRatingDateRange.sevenDays:
        return '7 Days';
      case SessionRatingDateRange.thirtyDays:
        return '30 Days';
      case SessionRatingDateRange.ninetyDays:
        return '90 Days';
      case SessionRatingDateRange.allTime:
        return 'All Time';
    }
  }

  int? get days {
    switch (this) {
      case SessionRatingDateRange.sevenDays:
        return 7;
      case SessionRatingDateRange.thirtyDays:
        return 30;
      case SessionRatingDateRange.ninetyDays:
        return 90;
      case SessionRatingDateRange.allTime:
        return null;
    }
  }
}

/// Distribution count for a specific rating
@freezed
class RatingDistribution with _$RatingDistribution {
  const factory RatingDistribution({
    required String rating, // 'very_easy', 'easy', 'moderate', 'hard', 'very_hard'
    required int count,
  }) = _RatingDistribution;
}

/// Chart data entity for session rating distribution
@freezed
class SessionRatingChartDataEntity with _$SessionRatingChartDataEntity {
  const factory SessionRatingChartDataEntity({
    required List<RatingDistribution> distribution,
    required int totalSessions,
    required DateTime startDate,
    required DateTime endDate,
    required SessionRatingDateRange dateRange,
  }) = _SessionRatingChartDataEntity;

  const SessionRatingChartDataEntity._();

  /// Get count for a specific rating
  int getCountForRating(String rating) {
    final dist = distribution.firstWhere(
      (d) => d.rating == rating,
      orElse: () => const RatingDistribution(rating: '', count: 0),
    );
    return dist.count;
  }

  /// Get the most common rating
  String? get mostCommonRating {
    if (distribution.isEmpty) return null;

    final sorted = List<RatingDistribution>.from(distribution)
      ..sort((a, b) => b.count.compareTo(a.count));

    return sorted.first.count > 0 ? sorted.first.rating : null;
  }

  /// Check if there's any data
  bool get hasData => totalSessions > 0;
}
