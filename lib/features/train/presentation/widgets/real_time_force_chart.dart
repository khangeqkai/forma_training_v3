import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:gradient_borders/gradient_borders.dart';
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
    debugPrint('📊 [RealTimeChart] Disposing chart widget - Total updates: $_updateCount, Data changes: $_dataChangeCount, FlSpots: ${_chartData.length}');
    _updateTimer?.cancel();
    
    // Clear chart data to prevent memory leaks
    _chartData.clear();
    _lastChartData.clear();
    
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
      debugPrint('📊 [RealTimeChart] Update #$_updateCount - Avg interval: ${timeSinceLastUpdate}ms - FlSpots: ${_chartData.length}');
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
      debugPrint('📊 [RealTimeChart] Chart update #$_dataChangeCount - Buffer: ${recentData.length}, Skipped: $_updatesSkipped, Avg interval: ${timeSinceLastDataChange.toStringAsFixed(1)}ms - FlSpots: ${_chartData.length}');
      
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
      // Reuse existing FlSpot instances where possible to reduce object creation
      const targetLength = _maxDataPoints;
      
      // Resize _chartData list if needed
      if (_chartData.length > targetLength) {
        _chartData.removeRange(targetLength, _chartData.length);
      } else if (_chartData.length < targetLength) {
        // Add missing FlSpots
        while (_chartData.length < targetLength) {
          _chartData.add(const FlSpot(0.0, 0.0));
        }
      }
      
      // Update existing FlSpot instances instead of creating new ones
      final dataStartIndex = targetLength - newData.length;
      
      // Fill with zeros for padding
      for (int i = 0; i < dataStartIndex; i++) {
        final xValue = i.toDouble();
        if (i < _chartData.length) {
          // Reuse existing FlSpot by updating its values
          _chartData[i] = FlSpot(xValue, 0.0);
        }
      }
      
      // Fill with actual data
      for (int i = 0; i < newData.length; i++) {
        final chartIndex = dataStartIndex + i;
        final xValue = chartIndex.toDouble();
        if (chartIndex < _chartData.length) {
          // Reuse existing FlSpot by updating its values
          _chartData[chartIndex] = FlSpot(xValue, newData[i]);
        }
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
    
    return Stack(
      children: [
        // Chart positioned to fill the available space
        Positioned.fill(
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
        
        // Helper function to build reading display with dynamic KG positioning
        ...(_buildReadingDisplay(context, trainingState)),
      ],
    );
  }

  // Helper function to build reading displays with range-based centering
  List<Widget> _buildReadingDisplay(BuildContext context, dynamic trainingState) {
    if (trainingState.currentSession?.currentValue == null) return [];
    
    final currentValue = trainingState.currentSession!.currentValue;
    final valueString = currentValue.toStringAsFixed(1);
    
    // Determine the digit range and get the maximum width string for that range
    final integerPart = currentValue.floor();
    String maxWidthString;
    
    if (integerPart < 10) {
      // Range 0.0 - 9.9: Maximum width is "9.9 KG"
      maxWidthString = "9.9 KG";
    } else if (integerPart < 100) {
      // Range 10.0 - 99.9: Maximum width is "99.9 KG"
      maxWidthString = "99.9 KG";
    } else if (integerPart < 1000) {
      // Range 100.0 - 999.9: Maximum width is "999.9 KG"
      maxWidthString = "999.9 KG";
    } else {
      // Range 1000.0+: Maximum width is "9999.9 KG" (or extend as needed)
      maxWidthString = "9999.9 KG";
    }
    
    final availableHeight = MediaQuery.of(context).size.height - 
        MediaQuery.of(context).padding.top - 
        MediaQuery.of(context).padding.bottom;
    final topPosition = availableHeight / 3;
    
    // Calculate dimensions
    final totalBlockWidth = _calculateTextWidth(context, maxWidthString);
    final kgWidth = _calculateTextWidth(context, "KG");
    final spacingWidth = ResponsiveUtils.responsiveSpacing(context, 16.0);
    final numberWidth = _calculateTextWidth(context, valueString);
    
    // KG position: fixed at right edge of centered block
    final kgOffset = (totalBlockWidth / 2) - (kgWidth / 2);
    
    // Number position: positioned so there's spacing between number and KG
    final numberOffset = kgOffset - (kgWidth / 2) - spacingWidth - (numberWidth / 2);

    return [
      // Current value display with fixed KG positioning and gradient border
      Positioned(
        top: topPosition,
        left: 0,
        right: 0,
        child: Transform.translate(
          offset: Offset(0, -35 * ResponsiveUtils.responsiveFontScale(context)), // Vertical centering
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, 24.0),
              vertical: ResponsiveUtils.responsiveSpacing(context, 16.0),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.0),
              border: GradientBoxBorder(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.33),
                    Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.33),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 2,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Number part - positioned with proper spacing
                Transform.translate(
                  offset: Offset(numberOffset, 0),
                  child: Text(
                    valueString,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 70 * ResponsiveUtils.responsiveFontScale(context),
                    ),
                  ),
                ),
                // KG text - fixed position
                Transform.translate(
                  offset: Offset(kgOffset, 0),
                  child: Text(
                    'KG',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 70 * ResponsiveUtils.responsiveFontScale(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ];
  }
  
  // Helper to calculate exact text width
  double _calculateTextWidth(BuildContext context, String text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.bold,
          fontSize: 70 * ResponsiveUtils.responsiveFontScale(context),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    return textPainter.width;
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