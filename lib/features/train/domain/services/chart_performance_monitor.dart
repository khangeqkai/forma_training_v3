import 'package:flutter/foundation.dart';

/// Domain service that handles performance monitoring and logging for chart operations.
/// Extracts performance tracking, debugging output, and metrics collection
/// from the presentation layer to maintain clean architecture.
class ChartPerformanceMonitor {
  // Performance tracking state
  int _updateCount = 0;
  int _dataChangeCount = 0;
  int _updatesSkipped = 0;
  DateTime? _lastUpdateTime;
  DateTime? _lastDataChangeTime;
  DateTime? _lastChartUpdateTime;
  
  /// Default constructor
  ChartPerformanceMonitor();

  /// Records a chart update attempt and returns performance metrics
  ChartPerformanceMetrics recordUpdate({
    required bool isTrainingActive,
    required bool hasDataInBuffer,
    required bool shouldUpdate,
    required int bufferLength,
    required double? lastValue,
  }) {
    final now = DateTime.now();
    final timeSinceLastUpdate = _lastUpdateTime != null
        ? now.difference(_lastUpdateTime!).inMilliseconds
        : 0;

    _updateCount++;
    _lastUpdateTime = now;

    if (shouldUpdate) {
      _dataChangeCount++;
      _lastDataChangeTime = now;
      _lastChartUpdateTime = now;
    } else {
      _updatesSkipped++;
    }

    return ChartPerformanceMetrics(
      updateCount: _updateCount,
      dataChangeCount: _dataChangeCount,
      updatesSkipped: _updatesSkipped,
      timeSinceLastUpdate: timeSinceLastUpdate,
      isTrainingActive: isTrainingActive,
      hasDataInBuffer: hasDataInBuffer,
      shouldUpdate: shouldUpdate,
      bufferLength: bufferLength,
      lastValue: lastValue,
      chartDataLength: 0, // Will be set by caller
    );
  }

  /// Logs performance metrics based on configured intervals and conditions
  void logPerformanceMetrics(ChartPerformanceMetrics metrics) {
    if (!kDebugMode) return; // Only log in debug mode

    // Log every 60 updates (~1 second at 60fps)
    if (_updateCount % 60 == 0) {
      debugPrint('📊 [RealTimeChart] Update #${metrics.updateCount} - '
          'Avg interval: ${metrics.timeSinceLastUpdate}ms - '
          'FlSpots: ${metrics.chartDataLength}');
    }

    // Log every 120 updates when training is inactive
    if (!metrics.isTrainingActive && _updateCount % 120 == 0) {
      debugPrint('📊 [RealTimeChart] Training inactive - skipping update');
      return;
    }

    // Log every 120 updates when no data in buffer
    if (!metrics.hasDataInBuffer && _updateCount % 120 == 0) {
      debugPrint('📊 [RealTimeChart] No data in buffer - skipping update');
      return;
    }

    // Log occasionally when updates are skipped
    if (!metrics.shouldUpdate && _updateCount % 50 == 0) {
      final timeSinceLastChart = _lastChartUpdateTime != null
          ? DateTime.now().difference(_lastChartUpdateTime!).inMilliseconds
          : 0;
      debugPrint('📊 [RealTimeChart] Update skipped #${metrics.updatesSkipped} - '
          'Buffer: ${metrics.bufferLength}, '
          'Last value: ${metrics.lastValue?.toStringAsFixed(2) ?? "N/A"}, '
          'Time since last: ${timeSinceLastChart}ms');
    }

    // Log meaningful updates (only when chart actually updates)
    if (metrics.shouldUpdate && _dataChangeCount % 5 == 0) {
      final timeSinceLastDataChange = _lastDataChangeTime != null && _dataChangeCount > 1
          ? DateTime.now().difference(_lastDataChangeTime!).inMilliseconds / 5
          : 0;
      debugPrint('📊 [RealTimeChart] Chart update #${metrics.dataChangeCount} - '
          'Buffer: ${metrics.bufferLength}, '
          'Skipped: ${metrics.updatesSkipped}, '
          'Avg interval: ${timeSinceLastDataChange.toStringAsFixed(1)}ms - '
          'FlSpots: ${metrics.chartDataLength}');

      // Reset skip counter after logging
      _updatesSkipped = 0;
    }
  }

  /// Logs recent chart values for debugging purposes
  void logChartValues(List<double> recentData) {
    if (!kDebugMode) return;

    if (_dataChangeCount % 5 == 0 && recentData.length >= 5) {
      final last5 = recentData.sublist(recentData.length - 5);
      debugPrint('📊 [RealTimeChart] Chart values: '
          '${last5.map((v) => v.toStringAsFixed(2)).join(', ')}');
    }
  }

  /// Gets comprehensive performance statistics
  ChartPerformanceStats getPerformanceStats() {
    final now = DateTime.now();
    
    final totalRuntime = _lastUpdateTime != null && _updateCount > 0
        ? now.difference(_lastUpdateTime!)
        : Duration.zero;

    final averageUpdateInterval = _updateCount > 1 && _lastUpdateTime != null
        ? totalRuntime.inMilliseconds / _updateCount
        : 0.0;

    final updateEfficiency = _updateCount > 0
        ? (_dataChangeCount / _updateCount) * 100
        : 0.0;

    final skipRate = _updateCount > 0
        ? (_updatesSkipped / _updateCount) * 100
        : 0.0;

    return ChartPerformanceStats(
      totalUpdates: _updateCount,
      totalChartUpdates: _dataChangeCount,
      totalSkippedUpdates: _updatesSkipped,
      averageUpdateInterval: averageUpdateInterval,
      updateEfficiency: updateEfficiency,
      skipRate: skipRate,
      totalRuntime: totalRuntime,
    );
  }

  /// Resets all performance counters
  void resetCounters() {
    _updateCount = 0;
    _dataChangeCount = 0;
    _updatesSkipped = 0;
    _lastUpdateTime = null;
    _lastDataChangeTime = null;
    _lastChartUpdateTime = null;
  }

  /// Gets current update count
  int get updateCount => _updateCount;

  /// Gets current data change count
  int get dataChangeCount => _dataChangeCount;

  /// Gets current skipped updates count
  int get updatesSkipped => _updatesSkipped;

  /// Gets the last chart update time
  DateTime? get lastChartUpdateTime => _lastChartUpdateTime;
}

/// Data class for chart performance metrics
class ChartPerformanceMetrics {
  final int updateCount;
  final int dataChangeCount;
  final int updatesSkipped;
  final int timeSinceLastUpdate;
  final bool isTrainingActive;
  final bool hasDataInBuffer;
  final bool shouldUpdate;
  final int bufferLength;
  final double? lastValue;
  final int chartDataLength;

  const ChartPerformanceMetrics({
    required this.updateCount,
    required this.dataChangeCount,
    required this.updatesSkipped,
    required this.timeSinceLastUpdate,
    required this.isTrainingActive,
    required this.hasDataInBuffer,
    required this.shouldUpdate,
    required this.bufferLength,
    required this.lastValue,
    required this.chartDataLength,
  });

  /// Creates a copy with updated chart data length
  ChartPerformanceMetrics copyWith({int? chartDataLength}) {
    return ChartPerformanceMetrics(
      updateCount: updateCount,
      dataChangeCount: dataChangeCount,
      updatesSkipped: updatesSkipped,
      timeSinceLastUpdate: timeSinceLastUpdate,
      isTrainingActive: isTrainingActive,
      hasDataInBuffer: hasDataInBuffer,
      shouldUpdate: shouldUpdate,
      bufferLength: bufferLength,
      lastValue: lastValue,
      chartDataLength: chartDataLength ?? this.chartDataLength,
    );
  }
}

/// Data class for comprehensive performance statistics
class ChartPerformanceStats {
  final int totalUpdates;
  final int totalChartUpdates;
  final int totalSkippedUpdates;
  final double averageUpdateInterval;
  final double updateEfficiency;
  final double skipRate;
  final Duration totalRuntime;

  const ChartPerformanceStats({
    required this.totalUpdates,
    required this.totalChartUpdates,
    required this.totalSkippedUpdates,
    required this.averageUpdateInterval,
    required this.updateEfficiency,
    required this.skipRate,
    required this.totalRuntime,
  });

  @override
  String toString() {
    return 'ChartPerformanceStats(totalUpdates: $totalUpdates, '
        'totalChartUpdates: $totalChartUpdates, '
        'totalSkippedUpdates: $totalSkippedUpdates, '
        'averageUpdateInterval: ${averageUpdateInterval.toStringAsFixed(2)}ms, '
        'updateEfficiency: ${updateEfficiency.toStringAsFixed(1)}%, '
        'skipRate: ${skipRate.toStringAsFixed(1)}%, '
        'totalRuntime: ${totalRuntime.inSeconds}s)';
  }
}