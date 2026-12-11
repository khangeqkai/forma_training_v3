import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/theme/training_display_constants.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/usecases/process_chart_data_usecase.dart';
import '../../domain/services/structured_training_target_service.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import '../controllers/training_session_controller.dart';
import '../providers/max_pull_data_provider.dart';
import '../providers/success_gradient_provider.dart';
import '../providers/rest_gradient_provider.dart';
import '../providers/hold_zone_provider.dart';
import '../../domain/services/hold_zone_tracker.dart';
import 'training_display_widget.dart';
import '../utils/training_screen_layout.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/training_session_state_entity.dart';
import '../../../../core/theme/app_theme.dart';
import '../train_strings.dart';

/// Real-time force chart using the centralized training display system
class CentralizedRealTimeForceChart extends ConsumerStatefulWidget {
  final bool showTrainingDisplay;
  final bool freezeBleData; // Hide live BLE data updates but keep zones
  final VoidCallback? onTap; // Callback for tapping the training display
  final String? structuredTrainingProfileId; // Profile ID for structured training target zones
  final dynamic structuredTrainingProfile; // Full profile for targetPowerMode

  const CentralizedRealTimeForceChart({
    super.key,
    this.showTrainingDisplay = true,
    this.freezeBleData = false,
    this.onTap,
    this.structuredTrainingProfileId,
    this.structuredTrainingProfile,
  });

  @override
  ConsumerState<CentralizedRealTimeForceChart> createState() => _CentralizedRealTimeForceChartState();
}

class _CentralizedRealTimeForceChartState extends ConsumerState<CentralizedRealTimeForceChart> {
  static const Duration _updateInterval = TrainingDisplayConstants.chartUpdateInterval; // 60Hz - works well on 120Hz displays
  
  final List<FlSpot> _chartData = [];
  Timer? _updateTimer;

  // Chart processing service and state
  final ProcessChartDataUseCase _chartUseCase =
      ProcessChartDataUseCase.withDefaults();
  double _lastChartValue = 0.0;
  List<double> _lastChartData = [];
  DateTime? _lastChartUpdateTime;

  // Target calculation services
  final StructuredTrainingTargetService _structuredTargetService =
      StructuredTrainingTargetService();

  // State tracking for threshold effect
  bool _hasReachedThreshold = false;

  @override
  void initState() {
    super.initState();
    _startUpdateTimer();
  }

  @override
  void dispose() {
    _chartUseCase.getPerformanceStats();
    _updateTimer?.cancel();

    // Clear chart data to prevent memory leaks
    _chartData.clear();
    _lastChartData.clear();

    super.dispose();
  }

  void _startUpdateTimer() {
    _updateTimer = Timer.periodic(_updateInterval, (_) {
      _updateChartData();
    });
  }

  void _updateChartData() {
    final trainingState = ref.read(trainingModeControllerProvider);

    // Don't update chart data when BLE data is frozen (during RH/LH IN X periods)
    if (widget.freezeBleData) {
      return;
    }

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

    // The chart starts under the kg readout, wherever the layout puts it
    final actualKgDisplayTop = TrainingScreenLayout.of(context).readoutTop;
    
    // Account for container padding and font size
    final kgDisplayVerticalPadding = ResponsiveUtils.responsiveSpacing(context, TrainingDisplayConstants.verticalPadding) * 2;
    const kgDisplayFontSize = TrainingDisplayConstants.baseFontSize;
    
    // Calculate total height of KG display area
    final kgDisplayTotalHeight = kgDisplayVerticalPadding + kgDisplayFontSize;
    
    // Position chart below KG display with additional spacing
    final chartTopPadding = actualKgDisplayTop + kgDisplayTotalHeight + 
        ResponsiveUtils.responsiveSpacing(context, TrainingDisplayConstants.verticalPadding);

    return Stack(
      children: [
        // Chart positioned below the kg display area
        Positioned(
          top: chartTopPadding,
          left: 0,
          right: 0,
          bottom: 0,
          child: ClipRect( // Ensure chart doesn't draw outside its bounds
            child: Padding(
              padding: MobileAlignmentUtils.getChartPadding(context),
              child: trainingState.isTrainingActive
                  ? LineChart(
                      _createChartData(),
                      duration: TrainingDisplayConstants.chartTransitionDuration, // Smooth transition for scale changes
                    )
                : Center(
                    child: Text(
                      TrainStrings.startTrainingForLiveData,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: TrainingDisplayConstants.chartLineAlpha),
                          ),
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
                : null,
            hasReachedThreshold: _hasReachedThreshold,
            onTap: widget.onTap,
          ),

      ],
    );
  }

  LineChartData _createChartData() {
    final trainingState = ref.read(trainingModeControllerProvider);
    
    // Check if we're in structured_training mode and calculate target zones
    StructuredTrainingChartScale? enduranceScale;
    if (trainingState.trainingType == 'structured_training') {
      enduranceScale = _calculateStructuredTrainingChartScale();
    }

    double chartMinY = 0.0;
    double chartMaxY = 20.0;

    if (enduranceScale != null) {
      // Use structured training scaling
      chartMinY = enduranceScale.minY;
      chartMaxY = enduranceScale.maxY;
    } else {
      // Original scaling logic for other modes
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
      chartMaxY = scaledMaxY < 20.0 ? 20.0 : scaledMaxY;
    }
    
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
        // Main force line - hide when BLE data is frozen
        if (!widget.freezeBleData && _chartData.isNotEmpty)
          LineChartBarData(
            spots: _chartData,
            isCurved: true,
            curveSmoothness: 0.65, // Increased from 0.4 for smoother curves
            preventCurveOverShooting: true, // Prevent curve from going above/below actual data points
            color: Theme.of(context).colorScheme.primary,
            barWidth: TrainingDisplayConstants.chartLineWidth,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).colorScheme.primary.withValues(alpha: TrainingDisplayConstants.chartGradientStartAlpha),
                  Theme.of(context).colorScheme.primary.withValues(alpha: TrainingDisplayConstants.chartGradientEndAlpha),
                ],
              ),
            ),
          ),
        // Add target zone lines for structured training mode
        if (enduranceScale != null) ..._createTargetZoneLines(enduranceScale),
      ],
      // The target written on the band
      extraLinesData: enduranceScale != null
          ? _targetLabel(enduranceScale)
          : const ExtraLinesData(),
      // Dynamic Y-axis scaling
      minX: 0.0,
      maxX: 59.0, // Fixed window of 60 data points (0-59)
      minY: chartMinY,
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

  /// Calculate structured training chart scale and target zones
  StructuredTrainingChartScale? _calculateStructuredTrainingChartScale() {
    final trainingState = ref.read(trainingModeControllerProvider);
    final profileId = widget.structuredTrainingProfileId;
    final profile = widget.structuredTrainingProfile;

    if (trainingState.currentSession == null || profileId == null || profile == null) {
      return null;
    }

    // Get the training session state for this profile
    final sessionState = ref.read(trainingSessionControllerProvider(profileId));
    // During a rest the band shows the next hold, so the user knows where to
    // aim before gripping. No hold left: no band.
    final currentRep = _bandRepetition(sessionState);
    if (currentRep == null) {
      return null;
    }

    // Get max pull statistics if needed for percentage-based modes
    MaxPullStatistics? maxPullStats;
    if (profile.targetPowerMode == TargetPowerMode.percentMaxPull ||
        profile.targetPowerMode == TargetPowerMode.percentTodaysMaxPull) {
      // Use device-specific stats from the profile's selected device
      final maxPullStatsAsync = ref.watch(maxPullStatisticsByDeviceProvider(profile.deviceId));

      // NO-FALLBACK: never substitute a fabricated default max pull. On a
      // transient fetch error or while loading, leave stats null → no target
      // zone (handled below) instead of drawing a fake 40 kg zone.
      maxPullStats = maxPullStatsAsync.when(
        data: (stats) => stats,
        loading: () => null,
        error: (_, __) => null,
      );
    }

    // Calculate target zone for current repetition using profile's targetPowerMode
    final targetZone = _structuredTargetService.calculateTargetZone(
      repetition: currentRep,
      targetPowerMode: profile.targetPowerMode,
      maxPullStats: maxPullStats,
      currentHandType: currentRep.type,
    );

    if (targetZone == null) {
      debugPrint('⚠️ [StructuredTraining] Target zone is NULL - targetPowerMode: ${profile.targetPowerMode}, targetLoad: ${currentRep.targetLoad}, maxPullStats: $maxPullStats');
      return null;
    }

    // debugPrint('🎯 [StructuredTraining] Target zone calculated: ${targetZone.toString()}'); // Too verbose - commented out

    // Calculate optimal chart scale
    final structuredScale = _structuredTargetService.calculateOptimalChartScale(targetZone);

    // Convert StructuredTrainingChartScale to StructuredTrainingChartScale (they have same structure)
    return StructuredTrainingChartScale(
      minY: structuredScale.minY,
      maxY: structuredScale.maxY,
      targetZone: StructuredTrainingTargetZone(
        targetValue: structuredScale.targetZone.targetValue,
        upperBound: structuredScale.targetZone.upperBound,
        lowerBound: structuredScale.targetZone.lowerBound,
        zonePercentage: structuredScale.targetZone.zonePercentage,
      ),
    );
  }

  /// The hold the target band shows: the current rep, or during a rest the
  /// next hold after it.
  RepetitionEntity? _bandRepetition(TrainingSessionStateEntity sessionState) {
    final reps = sessionState.repetitions;
    for (var i = sessionState.currentRepIndex; i >= 0 && i < reps.length; i++) {
      if (reps[i].type != RepetitionType.rest) return reps[i];
    }
    return null;
  }

  /// The target, in the user's unit, written just above the band's right end
  /// so it can be read at arm's length.
  ExtraLinesData _targetLabel(StructuredTrainingChartScale scale) {
    final upper = scale.targetZone.upperBound;
    if (!_bandFillShown(scale)) {
      return const ExtraLinesData();
    }
    final isMetric = ref.watch(profileControllerProvider).isMetricUnits;
    final kg = scale.targetZone.targetValue;
    final value = isMetric ? kg : UnitConversionService.kgToLbs(kg);
    final unit = isMetric ? TrainStrings.unitKg : TrainStrings.unitLbs;
    final textTheme = Theme.of(context).textTheme;
    return ExtraLinesData(
      horizontalLines: [
        HorizontalLine(
          y: upper,
          color: Colors.transparent,
          strokeWidth: 0,
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topRight,
            padding: const EdgeInsets.only(
                right: AppSpacing.sm, bottom: AppSpacing.xs),
            style: textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            labelResolver: (_) => TrainStrings.bandTarget(value, unit),
          ),
        ),
      ],
    );
  }

  /// Whether the band's fill is drawn: the label shows only with it.
  bool _bandFillShown(StructuredTrainingChartScale scale) {
    final zone = scale.targetZone;
    return zone.lowerBound.clamp(scale.minY, scale.maxY) > scale.minY &&
        zone.upperBound.clamp(scale.minY, scale.maxY) < scale.maxY;
  }

  /// Create horizontal target lines for structured training mode
  List<LineChartBarData> _createTargetZoneLines(StructuredTrainingChartScale scale) {
    final targetZone = scale.targetZone;
    // Clamp target lines within chart bounds to prevent drawing outside
    final clampedUpperBound = targetZone.upperBound.clamp(scale.minY, scale.maxY);
    final clampedLowerBound = targetZone.lowerBound.clamp(scale.minY, scale.maxY);

    // The band takes the screen's colour: grey before the hold, then the
    // hold zone, gold when the rep is done, blue during rest.
    final showSuccessGradient = ref.watch(successGradientNotifierProvider);
    final showRestGradient = ref.watch(restGradientNotifierProvider);
    final Color zoneColor;
    if (showSuccessGradient) {
      zoneColor = AppColors.gold500.withValues(alpha: AppOpacity.x50);
    } else if (showRestGradient) {
      zoneColor = AppColors.rest.withValues(alpha: AppOpacity.x50);
    } else {
      zoneColor = switch (ref.watch(holdZoneNotifierProvider)) {
        HoldZone.none => Theme.of(context)
            .colorScheme
            .onSurface
            .withValues(alpha: AppOpacity.x15),
        HoldZone.inZone => AppColors.success.withValues(alpha: AppOpacity.x50),
        HoldZone.under => AppColors.danger.withValues(alpha: AppOpacity.x50),
        HoldZone.over => AppColors.warning.withValues(alpha: AppOpacity.x50),
      };
    }
    
    return [
      // Create target zone background - visual reference showing target range
      if (_bandFillShown(scale))
        LineChartBarData(
          spots: [
            FlSpot(0.0, clampedUpperBound),  // Line at upper bound
            FlSpot(59.0, clampedUpperBound), // Line at upper bound
          ],
          isCurved: false,
          color: Colors.transparent, // Hide the line itself
          barWidth: 0.0,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: zoneColor,
            cutOffY: clampedLowerBound,  // Stop filling at lower bound
            applyCutOffY: true,
          ),
        ),

      // Upper bound line (target + 10%) - visual reference only
      if (clampedUpperBound > scale.minY && clampedUpperBound < scale.maxY)
        LineChartBarData(
          spots: [
            FlSpot(0.0, clampedUpperBound),
            FlSpot(59.0, clampedUpperBound),
          ],
          isCurved: false,
          color: Theme.of(context).colorScheme.onSurface,
          barWidth: 2.0,
          dotData: const FlDotData(show: false),
          // No dashArray = solid line
        ),
      // Minimum threshold line (lower bound) - active training boundary
      if (clampedLowerBound > scale.minY && clampedLowerBound < scale.maxY)
        LineChartBarData(
          spots: [
            FlSpot(0.0, clampedLowerBound),
            FlSpot(59.0, clampedLowerBound),
          ],
          isCurved: false,
          color: Theme.of(context).colorScheme.onSurface,
          barWidth: 2.0,
          dotData: const FlDotData(show: false),
          // No dashArray = solid line
        ),
    ];
  }

}