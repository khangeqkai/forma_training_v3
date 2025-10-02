import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/training_display_constants.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/usecases/process_chart_data_usecase.dart';
import '../../domain/services/endurance_target_calculation_service.dart';
import '../../domain/services/structured_training_target_service.dart';
import '../../domain/services/max_pull_data_service.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import '../controllers/endurance_profile_controller.dart';
import '../controllers/training_session_controller.dart';
import '../providers/max_pull_data_provider.dart';
import '../providers/success_gradient_provider.dart';
import '../providers/rest_gradient_provider.dart';
import 'training_display_widget.dart';
import '../../domain/entities/training_display_state_entity.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../../device/domain/entities/training_session_entity.dart';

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
  final EnduranceTargetCalculationService _enduranceTargetService =
      EnduranceTargetCalculationService();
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

    // Calculate chart positioning to stay underneath KG display
    // The TrainingDisplayWidget positions itself at availableHeight / 3
    final availableHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    final kgDisplayTop = availableHeight / 3;
    
    // Account for TrainingDisplayWidget's transform offset
    final kgDisplayTransformOffset = TrainingDisplayConstants.displayVerticalOffset * ResponsiveUtils.responsiveFontScale(context);
    final actualKgDisplayTop = kgDisplayTop + kgDisplayTransformOffset;
    
    // Account for container padding and font size
    final kgDisplayVerticalPadding = ResponsiveUtils.responsiveSpacing(context, TrainingDisplayConstants.verticalPadding) * 2;
    final kgDisplayFontSize = TrainingDisplayConstants.baseFontSize * ResponsiveUtils.responsiveFontScale(context);
    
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
                      'Start training to see live data',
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
                : null, // No max value for endurance mode
            hasReachedThreshold: _hasReachedThreshold,
            onTap: widget.onTap,
            forceState: trainingState.currentSession?.isTareInProgress == true 
                ? TrainingDisplayState.taring 
                : null,
          ),

        // Add value label next to the dot for endurance mode - hide when BLE data is frozen
        if (trainingState.trainingType == 'endurance' && 
            trainingState.isTrainingActive && 
            trainingState.currentSession?.currentValue != null &&
            !widget.freezeBleData)
          _buildDotValueLabel(context, trainingState, chartTopPadding),
      ],
    );
  }

  LineChartData _createChartData() {
    final trainingState = ref.read(trainingModeControllerProvider);
    
    // Check if we're in endurance or structured_training mode and calculate target zones
    EnduranceChartScale? enduranceScale;
    if (trainingState.trainingType == 'endurance') {
      enduranceScale = _calculateEnduranceChartScale();
    } else if (trainingState.trainingType == 'structured_training') {
      enduranceScale = _calculateStructuredTrainingChartScale();
    }
    
    double chartMinY = 0.0;
    double chartMaxY = 20.0;
    
    if (enduranceScale != null) {
      // Use endurance-specific scaling
      chartMinY = enduranceScale.minY;
      chartMaxY = enduranceScale.maxY;
    } else {
      // Original scaling logic for non-endurance modes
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
        // Add current value dot for endurance mode - hide when BLE data is frozen
        if (trainingState.trainingType == 'endurance' && 
            trainingState.isTrainingActive && 
            trainingState.currentSession?.currentValue != null &&
            !widget.freezeBleData)
          LineChartBarData(
            spots: [
              FlSpot(59.0, trainingState.currentSession?.currentValue ?? 0.0), // Far right position
            ],
            isCurved: false,
            color: Colors.transparent, // Hide the line
            barWidth: 0.0,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 8.0, // Slightly larger for visibility
                color: Theme.of(context).colorScheme.primary,
                strokeWidth: 3.0,
                strokeColor: Theme.of(context).colorScheme.surface,
              ),
            ),
          ),
        // Add target zone lines for endurance or structured training modes
        if (enduranceScale != null) ..._createTargetZoneLines(enduranceScale),
      ],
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

  /// Calculate endurance chart scale and target zones
  EnduranceChartScale? _calculateEnduranceChartScale() {
    final trainingState = ref.read(trainingModeControllerProvider);
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    if (selectedProfile == null || trainingState.currentSession == null) {
      return null;
    }
    
    // Get current set for target calculation based on target hands configuration
    int currentSet;
    switch (selectedProfile.targetHands) {
      case TargetHands.left:
        currentSet = trainingState.currentSession!.leftCurrentSet;
        break;
      case TargetHands.right:
        currentSet = trainingState.currentSession!.rightCurrentSet;
        break;
      case TargetHands.both:
        // For both hands mode, use the currently selected hand's set
        final selectedHand = trainingState.selectedHand;
        currentSet = selectedHand == HandSelection.left 
            ? trainingState.currentSession!.leftCurrentSet 
            : trainingState.currentSession!.rightCurrentSet;
        break;
    }
    
    // Watch max pull statistics - use device-specific stats if preferred device is set
    final maxPullStatsAsync = selectedProfile.preferredDeviceId != null
        ? ref.watch(maxPullStatisticsByDeviceProvider(selectedProfile.preferredDeviceId!))
        : ref.watch(maxPullStatisticsProvider());
    
    // Use default statistics if async data is not available yet
    final maxPullStats = maxPullStatsAsync.when(
      data: (stats) => stats,
      loading: () => MaxPullDataService.getDefaultStatistics(),
      error: (_, __) => MaxPullDataService.getDefaultStatistics(),
    );
    
    // For both-hand mode, use the currently selected hand for zone calculation
    TargetHands specificHandForZone;
    switch (selectedProfile.targetHands) {
      case TargetHands.left:
      case TargetHands.right:
        specificHandForZone = selectedProfile.targetHands;
        break;
      case TargetHands.both:
        // Use currently selected hand to get hand-specific zone
        final selectedHand = trainingState.selectedHand;
        specificHandForZone = selectedHand == HandSelection.left 
            ? TargetHands.left 
            : TargetHands.right;
        break;
    }
    
    final targetZone = _enduranceTargetService.calculateTargetZone(
      profile: selectedProfile,
      currentSet: currentSet,
      maxPullStats: maxPullStats,
      specificHand: specificHandForZone, // Use hand-specific calculation
    );
    
    if (targetZone == null) {
      return null;
    }
    
    // debugPrint('🎯 [EnduranceChart] Target zone calculated: ${targetZone.toString()}');
    final scale = _enduranceTargetService.calculateOptimalChartScale(targetZone);
    // debugPrint('🎯 [EnduranceChart] Chart scale: minY=${scale.minY.toStringAsFixed(1)}kg, maxY=${scale.maxY.toStringAsFixed(1)}kg');
    return scale;
  }

  /// Calculate structured training chart scale and target zones
  EnduranceChartScale? _calculateStructuredTrainingChartScale() {
    final trainingState = ref.read(trainingModeControllerProvider);
    final profileId = widget.structuredTrainingProfileId;
    final profile = widget.structuredTrainingProfile;

    if (trainingState.currentSession == null || profileId == null || profile == null) {
      return null;
    }

    // Get the training session state for this profile
    final sessionState = ref.read(trainingSessionControllerProvider(profileId));
    final currentRep = sessionState.currentRepetition;

    if (currentRep == null || currentRep.type == RepetitionType.rest) {
      return null; // No target zone for rest reps
    }

    // Get max pull statistics if needed for percentage-based modes
    MaxPullStatistics? maxPullStats;
    if (profile.targetPowerMode == TargetPowerMode.percentMaxPull ||
        profile.targetPowerMode == TargetPowerMode.percentTodaysMaxPull) {
      // Use device-specific stats from the profile's selected device
      final maxPullStatsAsync = ref.watch(maxPullStatisticsByDeviceProvider(profile.deviceId));

      maxPullStats = maxPullStatsAsync.when(
        data: (stats) => stats,
        loading: () => MaxPullDataService.getDefaultStatistics(),
        error: (_, __) => MaxPullDataService.getDefaultStatistics(),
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

    // Convert StructuredTrainingChartScale to EnduranceChartScale (they have same structure)
    return EnduranceChartScale(
      minY: structuredScale.minY,
      maxY: structuredScale.maxY,
      targetZone: EnduranceTargetZone(
        targetValue: structuredScale.targetZone.targetValue,
        upperBound: structuredScale.targetZone.upperBound,
        lowerBound: structuredScale.targetZone.lowerBound,
        zonePercentage: structuredScale.targetZone.zonePercentage,
      ),
    );
  }

  /// Create horizontal target lines for endurance and structured training modes
  List<LineChartBarData> _createTargetZoneLines(EnduranceChartScale scale) {
    final targetZone = scale.targetZone;
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;
    
    // Clamp target lines within chart bounds to prevent drawing outside
    final clampedUpperBound = targetZone.upperBound.clamp(scale.minY, scale.maxY);
    final clampedLowerBound = targetZone.lowerBound.clamp(scale.minY, scale.maxY);

    // Determine if current value is within target zone (between lower and upper bounds)
    final isInTargetZone = currentValue >= targetZone.lowerBound &&
                           currentValue <= targetZone.upperBound;
    
    // Check if we're in special gradient states
    final showSuccessGradient = ref.watch(successGradientNotifierProvider);
    final showRestGradient = ref.watch(restGradientNotifierProvider);
    
    // CRITICAL: During rest, force zone to appear neutral (ignore actual target zone status)
    final isInTargetZoneForDisplay = showRestGradient ? false : isInTargetZone;
    
    // Use specific colors for target zone feedback
    Color zoneColor;
    if (showSuccessGradient) {
      // Force green during DOWN state
      zoneColor = AppColors.enduranceTargetZoneInRange;
    } else if (showRestGradient) {
      // Force blue during rest between sets (same as gradient color)
      zoneColor = AppColors.enduranceRestBlueAlpha; // Same blue as rest gradient with alpha
    } else {
      // Normal logic based on whether user is in target zone (but use neutral detection during rest)
      zoneColor = isInTargetZoneForDisplay 
          ? AppColors.enduranceTargetZoneInRange    // Green when in zone
          : AppColors.enduranceTargetZoneOutOfRange; // Red when out of zone
    }
    
    return [
      // Create target zone background - visual reference showing target range
      if (clampedLowerBound > scale.minY && clampedUpperBound < scale.maxY)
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
          color: Theme.of(context).colorScheme.onInverseSurface,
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
          color: Theme.of(context).colorScheme.onInverseSurface,
          barWidth: 2.0,
          dotData: const FlDotData(show: false),
          // No dashArray = solid line
        ),
    ];
  }

  /// Build value label positioned next to the current value dot
  Widget _buildDotValueLabel(BuildContext context, dynamic trainingState, double chartTopPadding) {
    final profileState = ref.read(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;
    
    // Convert value for display
    final displayValue = isMetric ? currentValue : UnitConversionService.kgToLbs(currentValue);
    final unitLabel = isMetric ? 'kg' : 'lbs';
    final valueText = '${displayValue.toStringAsFixed(1)}$unitLabel';
    
    // Calculate chart dimensions
    final chartPadding = MobileAlignmentUtils.getChartPadding(context);
    final availableChartHeight = MediaQuery.of(context).size.height - 
        MediaQuery.of(context).padding.top - 
        MediaQuery.of(context).padding.bottom - 
        chartTopPadding;
    
    // Get current chart scale to position the label
    EnduranceChartScale? enduranceScale;
    if (trainingState.trainingType == 'endurance') {
      enduranceScale = _calculateEnduranceChartScale();
    }
    
    double chartMinY = 0.0;
    double chartMaxY = 20.0;
    
    if (enduranceScale != null) {
      chartMinY = enduranceScale.minY;
      chartMaxY = enduranceScale.maxY;
    } else {
      // Fallback scaling logic
      double maxDataValue = 20.0;
      if (_chartData.isNotEmpty) {
        for (final spot in _chartData) {
          if (spot.y > maxDataValue) {
            maxDataValue = spot.y;
          }
        }
      }
      final bufferedMaxValue = maxDataValue + 2.0;
      final scaledMaxY = ((bufferedMaxValue / 20.0).ceil() * 20.0).toDouble();
      chartMaxY = scaledMaxY < 20.0 ? 20.0 : scaledMaxY;
    }
    
    // Calculate the relative position of the current value within the chart
    final valueRatio = (currentValue - chartMinY) / (chartMaxY - chartMinY);
    final dotYPosition = chartTopPadding + (availableChartHeight * (1.0 - valueRatio));
    
    return Positioned(
      top: dotYPosition - 15, // Position slightly above the dot
      right: chartPadding.right + 15, // Position to the right of the chart
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSpacing(context, 8.0),
          vertical: ResponsiveUtils.responsiveSpacing(context, 4.0),
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            width: 1.0,
          ),
        ),
        child: Text(
          valueText,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: 14 * ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
      ),
    );
  }
}