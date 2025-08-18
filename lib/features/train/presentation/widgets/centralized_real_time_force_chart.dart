import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/usecases/process_chart_data_usecase.dart';
import 'training_display_widget.dart';

/// Real-time force chart using the centralized training display system
class CentralizedRealTimeForceChart extends ConsumerStatefulWidget {
  final bool showTrainingDisplay;
  
  const CentralizedRealTimeForceChart({
    super.key,
    this.showTrainingDisplay = true,
  });

  @override
  ConsumerState<CentralizedRealTimeForceChart> createState() => _CentralizedRealTimeForceChartState();
}

class _CentralizedRealTimeForceChartState extends ConsumerState<CentralizedRealTimeForceChart> {
  static const Duration _updateInterval = Duration(milliseconds: 16); // 60Hz - works well on 120Hz displays
  
  final List<FlSpot> _chartData = [];
  Timer? _updateTimer;

  // Chart processing service and state
  final ProcessChartDataUseCase _chartUseCase =
      ProcessChartDataUseCase.withDefaults();
  double _lastChartValue = 0.0;
  List<double> _lastChartData = [];
  DateTime? _lastChartUpdateTime;

  // State tracking for threshold effect
  bool _hasReachedThreshold = false;

  @override
  void initState() {
    super.initState();
    debugPrint('📊 [CentralizedRealTimeChart] Initializing chart widget');
    _startUpdateTimer();
  }

  @override
  void dispose() {
    final stats = _chartUseCase.getPerformanceStats();
    debugPrint(
        '📊 [CentralizedRealTimeChart] Disposing chart widget - Total updates: ${stats.totalUpdates}, Data changes: ${stats.totalChartUpdates}, FlSpots: ${_chartData.length}');
    _updateTimer?.cancel();

    // Clear chart data to prevent memory leaks
    _chartData.clear();
    _lastChartData.clear();

    super.dispose();
  }

  void _startUpdateTimer() {
    debugPrint(
        '📊 [CentralizedRealTimeChart] Starting 60Hz update timer - 16ms intervals, 0.05kg threshold');
    _updateTimer = Timer.periodic(_updateInterval, (_) {
      _updateChartData();
    });
  }

  void _updateChartData() {
    final trainingState = ref.read(trainingModeControllerProvider);

    // Create parameters for chart processing
    final params = ChartProcessingParams(
      isTrainingActive: trainingState.isTrainingActive,
      recentDataBuffer: trainingState.recentDataBuffer,
      currentChartData: _chartData,
      lastChartData: _lastChartData,
      lastChartValue: _lastChartValue,
      lastChartUpdateTime: _lastChartUpdateTime,
    );

    // Process chart data using the use case (synchronous for performance)
    final result = _chartUseCase.callSync(params);

    // Update state only if chart should be updated
    if (result.shouldUpdate) {
      setState(() {
        // Preserve original optimization: reuse existing FlSpots instead of clear+addAll
        _updateChartDataInPlace(result.chartData);
      });

      // Update tracking variables
      _lastChartData = result.lastChartData;
      _lastChartValue = result.lastChartValue;
      _lastChartUpdateTime = DateTime.now();
    }
  }

  /// Updates chart data in place to preserve performance optimization
  void _updateChartDataInPlace(List<FlSpot> newChartData) {
    // Ensure _chartData has the correct length
    if (_chartData.length > newChartData.length) {
      // Remove excess items
      _chartData.removeRange(newChartData.length, _chartData.length);
    } else if (_chartData.length < newChartData.length) {
      // Add missing items with placeholder values
      while (_chartData.length < newChartData.length) {
        _chartData.add(const FlSpot(0.0, 0.0));
      }
    }

    // Update existing FlSpots in place to minimize object creation
    for (int i = 0; i < newChartData.length; i++) {
      _chartData[i] = newChartData[i];
    }
  }

  @override
  Widget build(BuildContext context) {
    final trainingState = ref.watch(trainingModeControllerProvider);
    final currentValue = trainingState.currentSession?.currentValue;

    // Check if threshold reached and update state
    if (currentValue != null && currentValue >= 0.5 && !_hasReachedThreshold) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _hasReachedThreshold = true;
          });
        }
      });
    }

    // Calculate the space needed for the kg display
    final availableHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    final kgDisplayTop = availableHeight / 3;
    // Kg container is approximately 60-70px tall, add 16px spacing below it
    const kgContainerHeight = 70.0;
    final chartTopPadding = kgDisplayTop + kgContainerHeight + 16.0;

    return Stack(
      children: [
        // Chart positioned below the kg display area
        Positioned(
          top: chartTopPadding,
          left: 0,
          right: 0,
          bottom: 0,
          child: Padding(
            padding: MobileAlignmentUtils.getChartPadding(context),
            child: trainingState.isTrainingActive
                ? LineChart(
                    _createChartData(),
                    duration: const Duration(milliseconds: 100), // Smooth transition for scale changes
                  )
                : Center(
                    child: Text(
                      'Start training to see live data',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.6),
                          ),
                    ),
                  ),
          ),
        ),

        // ✨ THIS IS THE MAGIC - Replace all the complex display logic with one line!
        if (widget.showTrainingDisplay)
          TrainingDisplayWidget(
            trainingMode: trainingState.trainingType, // Use actual training mode
            currentValue: currentValue,
            maxValue: trainingState.trainingType == 'max_pull' 
                ? (trainingState.currentSession?.rightMaxValue ?? trainingState.currentSession?.leftMaxValue)
                : null, // Only show max value for max_pull mode
            hasReachedThreshold: _hasReachedThreshold,
          ),
      ],
    );
  }

  LineChartData _createChartData() {
    // Calculate dynamic max Y value based on actual data
    double maxDataValue = 20.0; // Start with minimum 20kg scale
    if (_chartData.isNotEmpty) {
      for (final spot in _chartData) {
        if (spot.y > maxDataValue) {
          maxDataValue = spot.y;
        }
      }
    }
    
    // Add small fixed buffer (2kg) to prevent line from touching the very top
    final bufferedMaxValue = maxDataValue + 2.0;
    
    // Round up to nearest 20kg increment
    // For example: 18kg -> 20kg, 22kg -> 40kg, 42kg -> 60kg
    final scaledMaxY = ((bufferedMaxValue / 20.0).ceil() * 20.0).toDouble();
    
    // Ensure minimum scale of 20kg
    final chartMaxY = scaledMaxY < 20.0 ? 20.0 : scaledMaxY;
    
    return LineChartData(
      gridData: const FlGridData(
        show: false, // Remove all grid lines
      ),
      titlesData: const FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: false), // Remove Y-axis labels
        ),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(
        show: false, // Remove chart border/outline
      ),
      lineBarsData: [
        LineChartBarData(
          spots: _chartData,
          isCurved: true,
          curveSmoothness: 0.65, // Increased from 0.4 for smoother curves
          preventCurveOverShooting: true, // Prevent curve from going above/below actual data points
          color: Theme.of(context).colorScheme.primary,
          barWidth: 3.0,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ],
      // Dynamic Y-axis scaling in 20kg increments
      minX: 0.0,
      maxX: 59.0, // Fixed window of 60 data points (0-59)
      minY: 0,
      maxY: chartMaxY,
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) =>
              Theme.of(context).colorScheme.surface,
          getTooltipItems: (touchedSpots) {
            final profileState = ref.watch(profileControllerProvider);
            final isMetric = profileState.isMetricUnits;
            return touchedSpots.map((spot) {
              final secondsAgo =
                  (_chartUseCase.optimizationService.maxDataPoints - spot.x) /
                      60; // Assuming 60fps
              final tooltipValue = isMetric ? spot.y : UnitConversionService.kgToLbs(spot.y);
              final tooltipUnit = isMetric ? 'kg' : 'lbs';
              return LineTooltipItem(
                '${tooltipValue.toStringAsFixed(1)} $tooltipUnit\n${secondsAgo.toStringAsFixed(1)}s ago',
                Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ) ??
                    TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              );
            }).toList();
          },
        ),
      ),
    );
  }
}