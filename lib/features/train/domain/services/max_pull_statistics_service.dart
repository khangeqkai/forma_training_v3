import '../entities/max_pull_session_entity.dart';

/// Service to calculate max pull statistics for endurance target calculations
class MaxPullStatisticsService {
  /// Calculate comprehensive max pull statistics from session history
  MaxPullStatistics calculateStatistics(List<MaxPullSessionEntity> sessions) {
    if (sessions.isEmpty) {
      return const MaxPullStatistics(
        allTimeMax: null,
        averageMax: null,
        todaysMax: null,
        leftHandMax: null,
        rightHandMax: null,
        combinedMax: null,
      );
    }
    
    // Get today's date for filtering
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    
    // Filter today's sessions
    final todaySessions = sessions.where((session) {
      return session.createdAt.isAfter(todayStart) && 
             session.createdAt.isBefore(todayEnd);
    }).toList();
    
    // Calculate all-time maximum (best of left and right)
    double? allTimeMax;
    double? leftHandMax;
    double? rightHandMax;
    
    for (final session in sessions) {
      final sessionMax = _getSessionMax(session);
      
      // Track overall max
      if (allTimeMax == null || sessionMax > allTimeMax) {
        allTimeMax = sessionMax;
      }
      
      // Track hand-specific maxes
      if (leftHandMax == null || session.maxPullLeft > leftHandMax) {
        leftHandMax = session.maxPullLeft;
      }
      
      if (rightHandMax == null || session.maxPullRight > rightHandMax) {
        rightHandMax = session.maxPullRight;
      }
    }
    
    // Calculate average of all session maxes
    double? averageMax;
    if (sessions.isNotEmpty) {
      final sessionMaxes = sessions.map(_getSessionMax).toList();
      final sum = sessionMaxes.reduce((a, b) => a + b);
      averageMax = sum / sessionMaxes.length;
    }
    
    // Calculate today's maximum
    double? todaysMax;
    if (todaySessions.isNotEmpty) {
      final todayMaxes = todaySessions.map(_getSessionMax).toList();
      todaysMax = todayMaxes.reduce((a, b) => a > b ? a : b);
    }
    
    // Combined max is the better of left/right all-time maxes
    double? combinedMax;
    if (leftHandMax != null && rightHandMax != null) {
      combinedMax = leftHandMax > rightHandMax ? leftHandMax : rightHandMax;
    }
    
    return MaxPullStatistics(
      allTimeMax: allTimeMax,
      averageMax: averageMax,
      todaysMax: todaysMax,
      leftHandMax: leftHandMax,
      rightHandMax: rightHandMax,
      combinedMax: combinedMax,
    );
  }
  
  /// Get the maximum value from a session (best of left and right)
  double _getSessionMax(MaxPullSessionEntity session) {
    return session.maxPullLeft > session.maxPullRight 
        ? session.maxPullLeft 
        : session.maxPullRight;
  }
  
  /// Calculate statistics for specific hand
  MaxPullStatistics calculateHandStatistics(
    List<MaxPullSessionEntity> sessions,
    HandType hand,
  ) {
    if (sessions.isEmpty) {
      return const MaxPullStatistics(
        allTimeMax: null,
        averageMax: null,
        todaysMax: null,
        leftHandMax: null,
        rightHandMax: null,
        combinedMax: null,
      );
    }
    
    const double minValidValue = 3.0; // 3kg minimum threshold for valid data
    
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    
    final todaySessions = sessions.where((session) {
      return session.createdAt.isAfter(todayStart) && 
             session.createdAt.isBefore(todayEnd);
    }).toList();
    
    // Extract hand-specific values and filter out invalid data (< 3kg)
    final handValues = sessions
        .map((session) => hand == HandType.left ? session.maxPullLeft : session.maxPullRight)
        .where((value) => value >= minValidValue)
        .toList();
    
    // If no valid hand data after filtering, return null statistics
    if (handValues.isEmpty) {
      return const MaxPullStatistics(
        allTimeMax: null,
        averageMax: null,
        todaysMax: null,
        leftHandMax: null,
        rightHandMax: null,
        combinedMax: null,
      );
    }
    
    final todayHandValues = todaySessions
        .map((session) => hand == HandType.left ? session.maxPullLeft : session.maxPullRight)
        .where((value) => value >= minValidValue)
        .toList();
    
    // Calculate statistics
    final allTimeMax = handValues.reduce((a, b) => a > b ? a : b);
    final averageMax = handValues.reduce((a, b) => a + b) / handValues.length;
    final todaysMax = todayHandValues.isNotEmpty 
        ? todayHandValues.reduce((a, b) => a > b ? a : b)
        : null;
    
    return MaxPullStatistics(
      allTimeMax: allTimeMax,
      averageMax: averageMax,
      todaysMax: todaysMax,
      leftHandMax: hand == HandType.left ? allTimeMax : null,
      rightHandMax: hand == HandType.right ? allTimeMax : null,
      combinedMax: allTimeMax,
    );
  }
  
  /// Get recent performance trend (last 7 days vs previous 7 days)
  PerformanceTrend calculateTrend(List<MaxPullSessionEntity> sessions) {
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));
    final fourteenDaysAgo = now.subtract(const Duration(days: 14));
    
    final recentSessions = sessions.where((session) {
      return session.createdAt.isAfter(sevenDaysAgo);
    }).toList();
    
    final previousSessions = sessions.where((session) {
      return session.createdAt.isAfter(fourteenDaysAgo) && 
             session.createdAt.isBefore(sevenDaysAgo);
    }).toList();
    
    if (recentSessions.isEmpty || previousSessions.isEmpty) {
      return const PerformanceTrend(
        recentAverage: null,
        previousAverage: null,
        trendPercentage: null,
        isImproving: null,
      );
    }
    
    final recentAvg = recentSessions
        .map(_getSessionMax)
        .reduce((a, b) => a + b) / recentSessions.length;
    
    final previousAvg = previousSessions
        .map(_getSessionMax)
        .reduce((a, b) => a + b) / previousSessions.length;
    
    final trendPercentage = ((recentAvg - previousAvg) / previousAvg) * 100;
    
    return PerformanceTrend(
      recentAverage: recentAvg,
      previousAverage: previousAvg,
      trendPercentage: trendPercentage,
      isImproving: trendPercentage > 0,
    );
  }
}

/// Data class for max pull statistics
class MaxPullStatistics {
  final double? allTimeMax;        // Best ever max pull
  final double? averageMax;        // Average of all session maxes
  final double? todaysMax;         // Best max pull today
  final double? leftHandMax;       // Best left hand max pull
  final double? rightHandMax;      // Best right hand max pull  
  final double? combinedMax;       // Best of left/right (same as allTimeMax)
  
  const MaxPullStatistics({
    this.allTimeMax,
    this.averageMax,
    this.todaysMax,
    this.leftHandMax,
    this.rightHandMax,
    this.combinedMax,
  });
  
  @override
  String toString() {
    return 'MaxPullStats(all: ${allTimeMax?.toStringAsFixed(1)}kg, avg: ${averageMax?.toStringAsFixed(1)}kg, today: ${todaysMax?.toStringAsFixed(1)}kg)';
  }
}

/// Data class for performance trends
class PerformanceTrend {
  final double? recentAverage;     // Last 7 days average
  final double? previousAverage;   // Previous 7 days average
  final double? trendPercentage;   // % change (positive = improving)
  final bool? isImproving;         // Whether performance is improving
  
  const PerformanceTrend({
    this.recentAverage,
    this.previousAverage,
    this.trendPercentage,
    this.isImproving,
  });
}

/// Enum for hand types
enum HandType {
  left,
  right,
}