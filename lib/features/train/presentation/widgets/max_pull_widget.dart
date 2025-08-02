import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/usecases/process_chart_data_usecase.dart';

class MaxPullWidget extends ConsumerStatefulWidget {
  const MaxPullWidget({super.key});

  @override
  ConsumerState<MaxPullWidget> createState() => _MaxPullWidgetState();
}

class _MaxPullWidgetState extends ConsumerState<MaxPullWidget> {
  static const Duration _updateInterval = Duration(milliseconds: 16); // 60Hz

  final List<FlSpot> _chartData = [];
  Timer? _updateTimer;

  // Chart processing service and state
  final ProcessChartDataUseCase _chartUseCase =
      ProcessChartDataUseCase.withDefaults();
  double _lastChartValue = 0.0;
  List<double> _lastChartData = [];
  DateTime? _lastChartUpdateTime;

  // State tracking for one-time PULL effect
  bool _hasReachedThreshold = false;

  @override
  void initState() {
    super.initState();
    debugPrint('📊 [MaxPullWidget] Initializing chart widget');
    _startUpdateTimer();
  }

  @override
  void dispose() {
    final stats = _chartUseCase.getPerformanceStats();
    debugPrint(
        '📊 [MaxPullWidget] Disposing chart widget - Total updates: ${stats.totalUpdates}, Data changes: ${stats.totalChartUpdates}, FlSpots: ${_chartData.length}');
    _updateTimer?.cancel();

    // Clear chart data to prevent memory leaks
    _chartData.clear();
    _lastChartData.clear();

    super.dispose();
  }

  void _startUpdateTimer() {
    debugPrint(
        '📊 [MaxPullWidget] Starting 60Hz update timer - 16ms intervals, 0.05kg threshold');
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
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.6),
                              fontSize: (Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.fontSize ??
                                      14) *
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
  List<Widget> _buildReadingDisplay(
      BuildContext context, dynamic trainingState) {
    final currentValue = trainingState.currentSession?.currentValue;
    
    // Check if threshold reached and update state
    if (currentValue != null && currentValue >= 0.5 && !_hasReachedThreshold) {
      _hasReachedThreshold = true;
    }
    
    final showKgReading = _hasReachedThreshold;

    // Always return the widget but control visibility with animations
    if (!showKgReading) {
      return [
        // "PULL" text display when value is below 0.5kg threshold
        Positioned(
          top: (MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom) /
              3,
          left: 0,
          right: 0,
          child: Transform.translate(
            offset:
                Offset(0, -35 * ResponsiveUtils.responsiveFontScale(context)),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeInOut,
              opacity: 1.0, // Visible when threshold not yet reached - show "PULL"
              child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal:
                        ResponsiveUtils.responsiveSpacing(context, 24.0),
                    vertical: ResponsiveUtils.responsiveSpacing(context, 16.0),
                  ),
                  decoration: BoxDecoration(
                    borderRadius: AppBorderRadii.card,
                    border: GradientBoxBorder(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.33),
                          Theme.of(context)
                              .colorScheme
                              .secondaryContainer
                              .withValues(alpha: 0.33),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'PULL',
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 70 *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                    ),
                  ),
                ),
              ),
          ),
        ),
      ];
    }

    // Add null safety check to prevent crash when exiting
    if (currentValue == null) {
      return const [];
    }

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
    final numberOffset =
        kgOffset - (kgWidth / 2) - spacingWidth - (numberWidth / 2);

    return [
      // Current value display with fixed KG positioning and gradient border - with animation
      Positioned(
          top: topPosition,
          left: 0,
          right: 0,
          child: Transform.translate(
            offset: Offset(
                0,
                -35 *
                    ResponsiveUtils.responsiveFontScale(
                        context)), // Vertical centering
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeInOut,
              opacity: 1.0, // Visible when threshold reached
              child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal:
                        ResponsiveUtils.responsiveSpacing(context, 24.0),
                    vertical: ResponsiveUtils.responsiveSpacing(context, 16.0),
                  ),
                  decoration: BoxDecoration(
                    borderRadius: AppBorderRadii.card,
                    border: GradientBoxBorder(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.33),
                          Theme.of(context)
                              .colorScheme
                              .secondaryContainer
                              .withValues(alpha: 0.33),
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
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 70 *
                                    ResponsiveUtils.responsiveFontScale(
                                        context),
                              ),
                        ),
                      ),
                      // KG text - fixed position
                      Transform.translate(
                        offset: Offset(kgOffset, 0),
                        child: Text(
                          'KG',
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 70 *
                                    ResponsiveUtils.responsiveFontScale(
                                        context),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ))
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
      maxX: _chartUseCase.optimizationService.maxDataPoints.toDouble() - 1,
      minY: 0,
      maxY: 100,
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) =>
              Theme.of(context).colorScheme.surface,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final secondsAgo =
                  (_chartUseCase.optimizationService.maxDataPoints - spot.x) /
                      60; // Assuming 60fps
              return LineTooltipItem(
                '${spot.y.toStringAsFixed(1)} kg\n${secondsAgo.toStringAsFixed(1)}s ago',
                Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: (Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.fontSize ??
                                  12) *
                              ResponsiveUtils.responsiveFontScale(context),
                        ) ??
                    TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize:
                          12 * ResponsiveUtils.responsiveFontScale(context),
                    ),
              );
            }).toList();
          },
        ),
      ),
    );
  }
}
