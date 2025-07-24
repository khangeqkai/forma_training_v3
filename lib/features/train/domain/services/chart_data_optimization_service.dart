import 'package:fl_chart/fl_chart.dart';

/// Domain service that handles chart data processing and optimization algorithms.
/// Extracts complex data change detection, buffering, and performance optimization
/// logic from the presentation layer to maintain clean architecture.
class ChartDataOptimizationService {
  // Configuration constants (these could be moved to a config class later)
  static const double _significantValueThreshold = 0.05; // Match original for max responsiveness
  static const int _maxDataPoints = 60;
  static const Duration _minUpdateInterval = Duration(milliseconds: 16); // Match original 60Hz

  /// Determines if the current data represents a significant change from the last data
  /// that warrants a chart update. Implements sophisticated visual change detection
  /// to minimize unnecessary chart redraws while ensuring important changes are captured.
  bool hasSignificantDataChange({
    required List<double> currentData,
    required List<double> lastChartData,
    required double lastChartValue,
  }) {
    // Don't update for empty data
    if (currentData.isEmpty) {
      return false;
    }

    // First time initialization
    if (lastChartData.isEmpty) {
      return true; // First update
    }

    // Check if the current value has changed significantly
    final currentValue = currentData.isNotEmpty ? currentData.last : 0.0;
    final valueDifference = (currentValue - lastChartValue).abs();

    // Only update if the current value changed by the threshold amount
    if (valueDifference >= _significantValueThreshold) {
      return true;
    }

    // Check if the visible data window (last _maxDataPoints) has changed significantly
    final visibleData = currentData.length > _maxDataPoints
        ? currentData.sublist(currentData.length - _maxDataPoints)
        : currentData;

    final lastVisibleData = lastChartData.length > _maxDataPoints
        ? lastChartData.sublist(lastChartData.length - _maxDataPoints)
        : lastChartData;

    // If the visible window size changed significantly (more than 10 points)
    if ((visibleData.length - lastVisibleData.length).abs() > 10) {
      return true;
    }

    // Compare a few key points in the visible window to detect shape changes
    if (visibleData.length >= 10 && lastVisibleData.length >= 10) {
      final checkPoints = [
        0,
        visibleData.length ~/ 4,
        visibleData.length ~/ 2,
        (visibleData.length * 3) ~/ 4,
        visibleData.length - 1
      ];

      for (final point in checkPoints) {
        if (point < visibleData.length && point < lastVisibleData.length) {
          final diff = (visibleData[point] - lastVisibleData[point]).abs();
          if (diff >= _significantValueThreshold) {
            return true;
          }
        }
      }
    }

    return false; // No significant visual changes
  }

  /// Determines if enough time has passed since the last chart update to allow
  /// a new update. Implements time-based throttling to prevent excessive updates.
  bool hasEnoughTimePassed({required DateTime? lastChartUpdateTime}) {
    if (lastChartUpdateTime == null) {
      return true; // First update is always allowed
    }

    final timeSinceLastUpdate = DateTime.now().difference(lastChartUpdateTime);
    return timeSinceLastUpdate >= _minUpdateInterval;
  }

  /// Optimizes FlSpot list for efficient chart rendering by reusing existing instances
  /// and minimizing object creation. Critical for real-time performance.
  List<FlSpot> optimizeChartData({
    required List<double> newData,
    required List<FlSpot> existingChartData,
  }) {
    const targetLength = _maxDataPoints;
    List<FlSpot> chartData = List.from(existingChartData);

    // Resize chartData list if needed
    if (chartData.length > targetLength) {
      chartData.removeRange(targetLength, chartData.length);
    } else if (chartData.length < targetLength) {
      // Add missing FlSpots
      while (chartData.length < targetLength) {
        chartData.add(const FlSpot(0.0, 0.0));
      }
    }

    // Update existing FlSpot instances instead of creating new ones
    final dataStartIndex = targetLength - newData.length;

    // Fill with zeros for padding
    for (int i = 0; i < dataStartIndex; i++) {
      final xValue = i.toDouble();
      if (i < chartData.length) {
        // Reuse existing FlSpot by updating its values
        chartData[i] = FlSpot(xValue, 0.0);
      }
    }

    // Fill with actual data
    for (int i = 0; i < newData.length; i++) {
      final chartIndex = dataStartIndex + i;
      final xValue = chartIndex.toDouble();
      if (chartIndex < chartData.length) {
        // Reuse existing FlSpot by updating its values
        chartData[chartIndex] = FlSpot(xValue, newData[i]);
      }
    }

    return chartData;
  }

  /// Processes raw data buffer to determine the optimal subset for chart display.
  /// Implements windowing logic to show the most recent relevant data points.
  List<double> processDataBuffer({
    required List<double> recentDataBuffer,
  }) {
    if (recentDataBuffer.isEmpty) {
      return [];
    }

    // Take the latest values from the buffer
    final int startIndex = recentDataBuffer.length > _maxDataPoints
        ? recentDataBuffer.length - _maxDataPoints
        : 0;

    return recentDataBuffer.sublist(startIndex);
  }

  /// Creates a complete chart update result with all necessary data and metadata.
  /// Consolidates the optimization process into a single operation.
  ChartUpdateResult createOptimizedChartUpdate({
    required List<double> recentDataBuffer,
    required List<FlSpot> existingChartData,
    required List<double> lastChartData,
    required double lastChartValue,
    required DateTime? lastChartUpdateTime,
  }) {
    // Check if update should proceed
    final shouldUpdateForData = hasSignificantDataChange(
      currentData: recentDataBuffer,
      lastChartData: lastChartData,
      lastChartValue: lastChartValue,
    );

    final shouldUpdateForTime = hasEnoughTimePassed(
      lastChartUpdateTime: lastChartUpdateTime,
    );

    final shouldUpdate = shouldUpdateForData && shouldUpdateForTime;

    if (!shouldUpdate) {
      return ChartUpdateResult(
        shouldUpdate: false,
        optimizedChartData: existingChartData,
        processedData: [],
        newLastChartData: lastChartData,
        newLastChartValue: lastChartValue,
      );
    }

    // Process data and optimize chart
    final processedData = processDataBuffer(recentDataBuffer: recentDataBuffer);
    final optimizedChartData = optimizeChartData(
      newData: processedData,
      existingChartData: existingChartData,
    );

    final newLastChartValue = recentDataBuffer.isNotEmpty ? recentDataBuffer.last : lastChartValue;

    return ChartUpdateResult(
      shouldUpdate: true,
      optimizedChartData: optimizedChartData,
      processedData: processedData,
      newLastChartData: List.from(recentDataBuffer),
      newLastChartValue: newLastChartValue,
    );
  }

  /// Gets the maximum number of data points supported by the chart
  int get maxDataPoints => _maxDataPoints;

  /// Gets the significant value threshold for change detection
  double get significantValueThreshold => _significantValueThreshold;

  /// Gets the minimum update interval for time-based throttling
  Duration get minUpdateInterval => _minUpdateInterval;
}

/// Result data class for chart update operations
class ChartUpdateResult {
  final bool shouldUpdate;
  final List<FlSpot> optimizedChartData;
  final List<double> processedData;
  final List<double> newLastChartData;
  final double newLastChartValue;

  const ChartUpdateResult({
    required this.shouldUpdate,
    required this.optimizedChartData,
    required this.processedData,
    required this.newLastChartData,
    required this.newLastChartValue,
  });
}