import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';

class RealTimeForceChart extends ConsumerStatefulWidget {
  const RealTimeForceChart({super.key});

  @override
  ConsumerState<RealTimeForceChart> createState() => _RealTimeForceChartState();
}

class _RealTimeForceChartState extends ConsumerState<RealTimeForceChart> {
  static const int _maxDataPoints = 60;
  static const Duration _updateInterval = Duration(milliseconds: 16); // 60Hz
  static const double _significantValueThreshold = 0.05; // 0.05kg threshold for max responsiveness
  static const Duration _minUpdateInterval = Duration(milliseconds: 16); // 60Hz minimum interval
  
  final List<FlSpot> _chartData = [];
  Timer? _updateTimer;
  
  // Value-based update tracking with time throttling
  DateTime? _lastUpdateTime;
  DateTime? _lastDataChangeTime;
  DateTime? _lastChartUpdateTime;
  int _updateCount = 0;
  int _dataChangeCount = 0;
  double _lastChartValue = 0.0;
  List<double> _lastChartData = [];
  int _updatesSkipped = 0;

  @override
  void initState() {
    super.initState();
    debugPrint('📊 [RealTimeChart] Initializing chart widget');
    _startUpdateTimer();
  }

  @override
  void dispose() {
    debugPrint('📊 [RealTimeChart] Disposing chart widget - Total updates: $_updateCount, Data changes: $_dataChangeCount');
    _updateTimer?.cancel();
    super.dispose();
  }

  void _startUpdateTimer() {
    debugPrint('📊 [RealTimeChart] Starting 60Hz update timer - 16ms intervals, 0.05kg threshold');
    _updateTimer = Timer.periodic(_updateInterval, (_) {
      _updateChartData();
    });
  }

  void _updateChartData() {
    final now = DateTime.now();
    final timeSinceLastUpdate = _lastUpdateTime != null 
        ? now.difference(_lastUpdateTime!).inMilliseconds 
        : 0;
    
    _updateCount++;
    _lastUpdateTime = now;
    
    // Log every 60 updates (~1 second at 60fps)
    if (_updateCount % 60 == 0) {
      debugPrint('📊 [RealTimeChart] Update #$_updateCount - Avg interval: ${timeSinceLastUpdate}ms');
    }
    
    final trainingState = ref.read(trainingModeControllerProvider);
    
    if (!trainingState.isTrainingActive) {
      if (_updateCount % 120 == 0) { // Log every 2 seconds when inactive
        debugPrint('📊 [RealTimeChart] Training inactive - skipping update');
      }
      return;
    }
    
    if (trainingState.recentDataBuffer.isEmpty) {
      if (_updateCount % 120 == 0) { // Log every 2 seconds when no data
        debugPrint('📊 [RealTimeChart] No data in buffer - skipping update');
      }
      return;
    }

    final recentData = trainingState.recentDataBuffer;
    
    // Value-based + time-throttled update logic
    final shouldUpdate = _hasSignificantDataChange(recentData) && _hasEnoughTimePassed();
    if (!shouldUpdate) {
      _updatesSkipped++;
      // Log occasionally when updates are skipped
      if (_updateCount % 50 == 0) { // Every ~5 seconds at 10fps
        final timeSinceLastChart = _lastChartUpdateTime != null 
            ? now.difference(_lastChartUpdateTime!).inMilliseconds 
            : 0;
        debugPrint('📊 [RealTimeChart] Update skipped #$_updatesSkipped - Buffer: ${recentData.length}, Last value: ${recentData.isNotEmpty ? recentData.last.toStringAsFixed(2) : "N/A"}, Time since last: ${timeSinceLastChart}ms');
      }
      return; // Skip this update cycle
    }
    
    _dataChangeCount++;
    _lastDataChangeTime = now;
    _lastChartUpdateTime = now; // Track when we actually updated the chart
    
    // Log meaningful updates (only when chart actually updates)
    if (_dataChangeCount % 5 == 0) { // Every 5 chart updates
      final timeSinceLastDataChange = _lastDataChangeTime != null && _dataChangeCount > 1
          ? now.difference(_lastDataChangeTime!).inMilliseconds / 5
          : 0;
      debugPrint('📊 [RealTimeChart] Chart update #$_dataChangeCount - Buffer: ${recentData.length}, Skipped: $_updatesSkipped, Avg interval: ${timeSinceLastDataChange.toStringAsFixed(1)}ms');
      
      if (recentData.length >= 5) {
        final last5 = recentData.sublist(recentData.length - 5);
        debugPrint('📊 [RealTimeChart] Chart values: ${last5.map((v) => v.toStringAsFixed(2)).join(', ')}');
      }
      _updatesSkipped = 0; // Reset skip counter
    }
    
    // Take the latest values from the buffer
    final int startIndex = recentData.length > _maxDataPoints 
        ? recentData.length - _maxDataPoints 
        : 0;
    
    final newData = recentData.sublist(startIndex);
    
    setState(() {
      _chartData.clear();
      
      // Create chart spots with proper x-axis indexing
      for (int i = 0; i < newData.length; i++) {
        final xValue = (_maxDataPoints - newData.length + i).toDouble();
        _chartData.add(FlSpot(xValue, newData[i]));
      }
      
      // Ensure we always have exactly _maxDataPoints for consistent display
      while (_chartData.length < _maxDataPoints) {
        final xValue = (_maxDataPoints - _chartData.length - 1).toDouble();
        _chartData.insert(0, FlSpot(xValue, 0.0));
      }
    });
  }
  
  bool _hasSignificantDataChange(List<double> currentData) {
    // Don't update for empty data
    if (currentData.isEmpty) {
      return false;
    }
    
    // First time initialization
    if (_lastChartData.isEmpty) {
      _lastChartData = List.from(currentData);
      _lastChartValue = currentData.isNotEmpty ? currentData.last : 0.0;
      return true; // First update
    }
    
    // Check if the current value has changed significantly
    final currentValue = currentData.isNotEmpty ? currentData.last : 0.0;
    final valueDifference = (currentValue - _lastChartValue).abs();
    
    // Only update if the current value changed by the threshold amount
    if (valueDifference >= _significantValueThreshold) {
      _lastChartValue = currentValue;
      _lastChartData = List.from(currentData);
      return true;
    }
    
    // Check if the visible data window (last 60 points) has changed significantly
    final visibleData = currentData.length > _maxDataPoints 
        ? currentData.sublist(currentData.length - _maxDataPoints)
        : currentData;
    
    final lastVisibleData = _lastChartData.length > _maxDataPoints
        ? _lastChartData.sublist(_lastChartData.length - _maxDataPoints)
        : _lastChartData;
    
    // If the visible window size changed significantly (more than 10 points)
    if ((visibleData.length - lastVisibleData.length).abs() > 10) {
      _lastChartData = List.from(currentData);
      return true;
    }
    
    // Compare a few key points in the visible window to detect shape changes
    if (visibleData.length >= 10 && lastVisibleData.length >= 10) {
      final checkPoints = [0, visibleData.length ~/ 4, visibleData.length ~/ 2, 
                          (visibleData.length * 3) ~/ 4, visibleData.length - 1];
      
      for (final point in checkPoints) {
        if (point < visibleData.length && point < lastVisibleData.length) {
          final diff = (visibleData[point] - lastVisibleData[point]).abs();
          if (diff >= _significantValueThreshold) {
            _lastChartData = List.from(currentData);
            return true;
          }
        }
      }
    }
    
    return false; // No significant visual changes
  }
  
  bool _hasEnoughTimePassed() {
    if (_lastChartUpdateTime == null) {
      return true; // First update is always allowed
    }
    
    final timeSinceLastUpdate = DateTime.now().difference(_lastChartUpdateTime!);
    return timeSinceLastUpdate >= _minUpdateInterval;
  }

  @override
  Widget build(BuildContext context) {
    final trainingState = ref.watch(trainingModeControllerProvider);
    
    return Column(
      children: [
        // Current value display
        if (trainingState.currentSession?.currentValue != null)
          Padding(
            padding: EdgeInsets.only(
              bottom: ResponsiveUtils.responsiveSpacing(context, 16.0),
            ),
            child: Text(
              '${trainingState.currentSession!.currentValue.toStringAsFixed(1)} kg',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: (Theme.of(context).textTheme.headlineLarge?.fontSize ?? 32) * 
                    ResponsiveUtils.responsiveFontScale(context),
              ),
            ),
          ),
        
        // Chart with mobile-responsive wrapper
        Expanded(
          child: Padding(
            padding: MobileAlignmentUtils.getChartPadding(context),
            child: AspectRatio(
              aspectRatio: MobileAlignmentUtils.getChartAspectRatio(context),
              child: trainingState.isTrainingActive
                  ? LineChart(
                      _createChartData(),
                      duration: const Duration(milliseconds: 100),
                    )
                  : Center(
                      child: Text(
                        'Start training to see live data',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                          fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) * 
                              ResponsiveUtils.responsiveFontScale(context),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  LineChartData _createChartData() {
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
          curveSmoothness: 0.4,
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
      minX: 0,
      maxX: _maxDataPoints.toDouble() - 1,
      minY: 0,
      maxY: 100,
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) => Theme.of(context).colorScheme.surface,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final secondsAgo = (_maxDataPoints - spot.x) / 60; // Assuming 60fps
              return LineTooltipItem(
                '${spot.y.toStringAsFixed(1)} kg\n${secondsAgo.toStringAsFixed(1)}s ago',
                Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: (Theme.of(context).textTheme.bodySmall?.fontSize ?? 12) * 
                      ResponsiveUtils.responsiveFontScale(context),
                ) ?? TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
                ),
              );
            }).toList();
          },
        ),
      ),
    );
  }
}