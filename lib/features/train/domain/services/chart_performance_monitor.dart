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
  DateTime? _lastSummaryLogTime;
  
  // Summary tracking for 10-second intervals
  int _summaryUpdateCount = 0;
  int _summaryDataChangeCount = 0;
  int _summarySkippedCount = 0;
  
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

    // Track summary data
    _summaryUpdateCount++;
    if (metrics.shouldUpdate) {
      _summaryDataChangeCount++;
    } else {
      _summarySkippedCount++;
    }

    // Log summary every 10 seconds
    final now = DateTime.now();
    _lastSummaryLogTime ??= now;
    
    if (now.difference(_lastSummaryLogTime!).inSeconds >= 10) {
      final avgUpdateInterval = _summaryUpdateCount > 0 
          ? 10000 / _summaryUpdateCount 
          : 0.0;
      
      debugPrint('📊 [RealTimeChart] 10s Summary - '
          'Updates: $_summaryUpdateCount, '
          'Chart changes: $_summaryDataChangeCount, '
          'Skipped: $_summarySkippedCount, '
          'Avg interval: ${avgUpdateInterval.toStringAsFixed(1)}ms, '
          'Buffer: ${metrics.bufferLength}, '
          'Last value: ${metrics.lastValue?.toStringAsFixed(2) ?? "N/A"}');
      
      // Reset summary counters
      _summaryUpdateCount = 0;
      _summaryDataChangeCount = 0;
      _summarySkippedCount = 0;
      _lastSummaryLogTime = now;
    }
  }

  /// Logs recent chart values for debugging purposes
  void logChartValues(List<double> recentData) {
    if (!kDebugMode) return;

    // Chart values logging disabled - included in 10-second summary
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
    _lastSummaryLogTime = null;
    _summaryUpdateCount = 0;
    _summaryDataChangeCount = 0;
    _summarySkippedCount = 0;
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