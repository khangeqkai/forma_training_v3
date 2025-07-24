import 'package:fl_chart/fl_chart.dart';
import '../services/chart_data_optimization_service.dart';
import '../services/chart_performance_monitor.dart';

/// Use case that orchestrates the complete chart data processing workflow.
/// Combines chart optimization and performance monitoring services to provide
/// a single entry point for chart update operations while maintaining clean architecture.
class ProcessChartDataUseCase {
  final ChartDataOptimizationService _optimizationService;
  final ChartPerformanceMonitor _performanceMonitor;

  ProcessChartDataUseCase({
    ChartDataOptimizationService? optimizationService,
    ChartPerformanceMonitor? performanceMonitor,
  })  : _optimizationService = optimizationService ?? ChartDataOptimizationService(),
        _performanceMonitor = performanceMonitor ?? ChartPerformanceMonitor();

  /// Alternative constructor that creates default service instances
  ProcessChartDataUseCase.withDefaults()
      : _optimizationService = ChartDataOptimizationService(),
        _performanceMonitor = ChartPerformanceMonitor();

  /// Processes chart data update request and returns comprehensive result.
  /// Handles the complete workflow from data validation to performance monitoring.
  Future<ChartProcessingResult> call(ChartProcessingParams params) async {
    return _processChartData(params);
  }

  /// Synchronous version for real-time performance-critical operations.
  /// Avoids async overhead that can cause jittery behavior in 60Hz updates.
  ChartProcessingResult callSync(ChartProcessingParams params) {
    return _processChartData(params);
  }

  /// Internal method that performs the actual chart processing logic
  ChartProcessingResult _processChartData(ChartProcessingParams params) {
    // Validate training state
    if (!params.isTrainingActive) {
      final metrics = _performanceMonitor.recordUpdate(
        isTrainingActive: false,
        hasDataInBuffer: params.recentDataBuffer.isNotEmpty,
        shouldUpdate: false,
        bufferLength: params.recentDataBuffer.length,
        lastValue: params.recentDataBuffer.isNotEmpty ? params.recentDataBuffer.last : null,
      );
      
      _performanceMonitor.logPerformanceMetrics(metrics);
      
      return ChartProcessingResult(
        shouldUpdate: false,
        chartData: params.currentChartData,
        lastChartData: params.lastChartData,
        lastChartValue: params.lastChartValue,
        performanceMetrics: metrics,
      );
    }

    // Validate data buffer
    if (params.recentDataBuffer.isEmpty) {
      final metrics = _performanceMonitor.recordUpdate(
        isTrainingActive: true,
        hasDataInBuffer: false,
        shouldUpdate: false,
        bufferLength: 0,
        lastValue: null,
      );
      
      _performanceMonitor.logPerformanceMetrics(metrics);
      
      return ChartProcessingResult(
        shouldUpdate: false,
        chartData: params.currentChartData,
        lastChartData: params.lastChartData,
        lastChartValue: params.lastChartValue,
        performanceMetrics: metrics,
      );
    }

    // Process chart data optimization
    final optimizationResult = _optimizationService.createOptimizedChartUpdate(
      recentDataBuffer: params.recentDataBuffer,
      existingChartData: params.currentChartData,
      lastChartData: params.lastChartData,
      lastChartValue: params.lastChartValue,
      lastChartUpdateTime: params.lastChartUpdateTime,
    );

    // Record performance metrics
    final metrics = _performanceMonitor.recordUpdate(
      isTrainingActive: true,
      hasDataInBuffer: true,
      shouldUpdate: optimizationResult.shouldUpdate,
      bufferLength: params.recentDataBuffer.length,
      lastValue: params.recentDataBuffer.isNotEmpty ? params.recentDataBuffer.last : null,
    );

    // Update metrics with chart data length
    final updatedMetrics = metrics.copyWith(
      chartDataLength: optimizationResult.optimizedChartData.length,
    );

    // Log performance information
    _performanceMonitor.logPerformanceMetrics(updatedMetrics);
    
    if (optimizationResult.shouldUpdate) {
      _performanceMonitor.logChartValues(params.recentDataBuffer);
    }

    return ChartProcessingResult(
      shouldUpdate: optimizationResult.shouldUpdate,
      chartData: optimizationResult.optimizedChartData,
      lastChartData: optimizationResult.newLastChartData,
      lastChartValue: optimizationResult.newLastChartValue,
      performanceMetrics: updatedMetrics,
      processedData: optimizationResult.processedData,
    );
  }

  /// Gets current performance statistics from the monitor
  ChartPerformanceStats getPerformanceStats() {
    return _performanceMonitor.getPerformanceStats();
  }

  /// Resets performance counters
  void resetPerformanceCounters() {
    _performanceMonitor.resetCounters();
  }

  /// Gets access to the optimization service for configuration
  ChartDataOptimizationService get optimizationService => _optimizationService;

  /// Gets access to the performance monitor for advanced monitoring
  ChartPerformanceMonitor get performanceMonitor => _performanceMonitor;
}

/// Parameters for chart processing operations
class ChartProcessingParams {
  final bool isTrainingActive;
  final List<double> recentDataBuffer;
  final List<FlSpot> currentChartData;
  final List<double> lastChartData;
  final double lastChartValue;
  final DateTime? lastChartUpdateTime;

  const ChartProcessingParams({
    required this.isTrainingActive,
    required this.recentDataBuffer,
    required this.currentChartData,
    required this.lastChartData,
    required this.lastChartValue,
    this.lastChartUpdateTime,
  });

  /// Creates a copy with updated parameters
  ChartProcessingParams copyWith({
    bool? isTrainingActive,
    List<double>? recentDataBuffer,
    List<FlSpot>? currentChartData,
    List<double>? lastChartData,
    double? lastChartValue,
    DateTime? lastChartUpdateTime,
  }) {
    return ChartProcessingParams(
      isTrainingActive: isTrainingActive ?? this.isTrainingActive,
      recentDataBuffer: recentDataBuffer ?? this.recentDataBuffer,
      currentChartData: currentChartData ?? this.currentChartData,
      lastChartData: lastChartData ?? this.lastChartData,
      lastChartValue: lastChartValue ?? this.lastChartValue,
      lastChartUpdateTime: lastChartUpdateTime ?? this.lastChartUpdateTime,
    );
  }
}

/// Result data class for chart processing operations
class ChartProcessingResult {
  final bool shouldUpdate;
  final List<FlSpot> chartData;
  final List<double> lastChartData;
  final double lastChartValue;
  final ChartPerformanceMetrics performanceMetrics;
  final List<double>? processedData;

  const ChartProcessingResult({
    required this.shouldUpdate,
    required this.chartData,
    required this.lastChartData,
    required this.lastChartValue,
    required this.performanceMetrics,
    this.processedData,
  });

  /// Creates a copy with updated parameters
  ChartProcessingResult copyWith({
    bool? shouldUpdate,
    List<FlSpot>? chartData,
    List<double>? lastChartData,
    double? lastChartValue,
    ChartPerformanceMetrics? performanceMetrics,
    List<double>? processedData,
  }) {
    return ChartProcessingResult(
      shouldUpdate: shouldUpdate ?? this.shouldUpdate,
      chartData: chartData ?? this.chartData,
      lastChartData: lastChartData ?? this.lastChartData,
      lastChartValue: lastChartValue ?? this.lastChartValue,
      performanceMetrics: performanceMetrics ?? this.performanceMetrics,
      processedData: processedData ?? this.processedData,
    );
  }
}