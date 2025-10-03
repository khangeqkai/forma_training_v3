import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/training_display_constants.dart';
import '../../domain/entities/training_display_state_entity.dart';
import '../../domain/entities/training_display_config_entity.dart';
import '../services/training_display_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

/// Central widget for displaying training states with unified unit support
class TrainingDisplayWidget extends ConsumerWidget {
  final String trainingMode;
  final double? currentValue;
  final double? maxValue;
  final int? timeRemaining;
  final bool hasReachedThreshold;
  final TrainingDisplayState? forceState;
  final double? customFontSize;
  final VoidCallback? onTap;
  
  const TrainingDisplayWidget({
    super.key,
    required this.trainingMode,
    this.currentValue,
    this.maxValue,
    this.timeRemaining,
    this.hasReachedThreshold = false,
    this.forceState,
    this.customFontSize,
    this.onTap,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(trainingDisplayConfigProvider(trainingMode));
    final displayService = ref.watch(trainingDisplayServiceProvider);
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;
    
    // Get current display entity
    final displayEntity = displayService.getCurrentDisplayEntity(
      config: config,
      currentValue: currentValue,
      maxValue: maxValue,
      timeRemaining: timeRemaining,
      hasReachedThreshold: hasReachedThreshold,
      forceState: forceState,
    );
    
    return _buildDisplayForState(
      context: context,
      displayEntity: displayEntity,
      config: config,
      isMetric: isMetric,
      calculationService: displayService.calculationService,
    );
  }
  
  Widget _buildDisplayForState({
    required BuildContext context,
    required TrainingDisplayEntity displayEntity,
    required TrainingDisplayConfigEntity config,
    required bool isMetric,
    required dynamic calculationService,
  }) {
    final style = config.getStyleForState(displayEntity.state);
    
    return switch (displayEntity.state) {
      TrainingDisplayState.pull => _buildPullState(context, style),
      TrainingDisplayState.activeReading => _buildActiveReadingState(
        context, displayEntity, style, isMetric, calculationService,
      ),
      TrainingDisplayState.taring => _buildTaringState(context, style),
      TrainingDisplayState.hold => _buildTimerState(
        context, displayEntity, style, 'HOLD',
      ),
      TrainingDisplayState.restTimer => _buildTimerState(
        context, displayEntity, style, 'Rest',
      ),
      TrainingDisplayState.recovery => _buildTimerState(
        context, displayEntity, style, 'Recovery',
      ),
      TrainingDisplayState.maxAchieved => _buildActiveReadingState(
        context, displayEntity, style, isMetric, calculationService,
      ),
      TrainingDisplayState.completed => _buildCompletedState(context, style),
    };
  }
  
  Widget _buildPullState(BuildContext context, DisplayStyleEntity style) {
    return _buildContainer(
      context: context,
      style: style,
      child: Center(
        child: Text(
          'PULL',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: (customFontSize ?? TrainingDisplayConstants.baseFontSize) * ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
      ),
    );
  }

  Widget _buildTaringState(BuildContext context, DisplayStyleEntity style) {
    return _buildContainer(
      context: context,
      style: style,
      child: Center(
        child: Text(
          'TARING...',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: (customFontSize ?? TrainingDisplayConstants.baseFontSize) * ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
      ),
    );
  }
  
  Widget _buildActiveReadingState(
    BuildContext context,
    TrainingDisplayEntity displayEntity,
    DisplayStyleEntity style,
    bool isMetric,
    dynamic calculationService,
  ) {
    final value = displayEntity.displayValue ?? 0.0;
    final displayValue = calculationService.convertForDisplay(
      valueInKg: value,
      isMetric: isMetric,
    );
    final unitLabel = calculationService.getUnitLabel(
      isMetric: isMetric,
      state: displayEntity.state,
    );
    final valueString = displayValue.toStringAsFixed(1);
    
    // Calculate positioning for centered display
    final positioning = calculationService.calculateCenteredPositioning(
      context: context,
      valueText: valueString,
      unitText: unitLabel,
      isMetric: isMetric,
      baseFontSize: customFontSize ?? TrainingDisplayConstants.baseFontSize,
      spacing: ResponsiveUtils.responsiveSpacing(context, 16.0),
    );
    
    final stackChild = Stack(
      alignment: Alignment.center,
      children: [
        // Number part
        Transform.translate(
          offset: Offset(positioning.numberOffset, 0),
          child: Text(
            valueString,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              fontSize: positioning.fontSize * ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
        ),
        // Unit part
        if (displayEntity.shouldShowUnits)
          Transform.translate(
            offset: Offset(positioning.unitOffset, 0),
            child: Text(
              unitLabel,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: positioning.fontSize * ResponsiveUtils.responsiveFontScale(context),
              ),
            ),
          ),
      ],
    );

    // Make tappable only for max_pull, sustainable_force, and playground training modes when onTap is provided
    final shouldEnableTap = (trainingMode == 'max_pull' || trainingMode == 'sustainable_force' || trainingMode == 'playground') && onTap != null;
    
    return _buildContainer(
      context: context,
      style: style,
      child: shouldEnableTap 
        ? GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onTap?.call();
            },
            child: stackChild,
          )
        : stackChild,
    );
  }
  
  Widget _buildTimerState(
    BuildContext context,
    TrainingDisplayEntity displayEntity,
    DisplayStyleEntity style,
    String label,
  ) {
    final timeValue = displayEntity.timeValue ?? 0;
    
    // Special formatting for HOLD state in structured training - show "HOLD XXX"
    final displayText = label == 'HOLD' 
        ? 'HOLD $timeValue' 
        : '$label: ${timeValue}s';
    
    return _buildContainer(
      context: context,
      style: style,
      child: Center(
        child: Text(
          displayText,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: style.backgroundColor == null 
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
            fontSize: (customFontSize ?? TrainingDisplayConstants.baseFontSize) * ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
      ),
    );
  }
  
  Widget _buildCompletedState(BuildContext context, DisplayStyleEntity style) {
    return _buildContainer(
      context: context,
      style: style,
      child: Center(
        child: Text(
          'Complete',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: (customFontSize ?? TrainingDisplayConstants.baseFontSize) * ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
      ),
    );
  }
  
  Widget _buildContainer({
    required BuildContext context,
    required DisplayStyleEntity style,
    required Widget child,
  }) {
    return Positioned(
      top: _getTopPosition(context),
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: Offset(0, -35 * ResponsiveUtils.responsiveFontScale(context)),
        child: AnimatedOpacity(
          duration: style.animationDuration,
          curve: style.animationCurve,
          opacity: 1.0,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, 24.0),
              vertical: ResponsiveUtils.responsiveSpacing(context, 16.0),
            ),
            decoration: BoxDecoration(
              color: style.backgroundColor,
              borderRadius: AppBorderRadii.card,
              border: _getBorder(context, style),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
  
  double _getTopPosition(BuildContext context) {
    final availableHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    return availableHeight / 3;
  }
  
  dynamic _getBorder(BuildContext context, DisplayStyleEntity style) {
    if (style.borderGradient?.isNotEmpty == true) {
      return GradientBoxBorder(
        gradient: LinearGradient(
          colors: style.borderGradient!,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        width: 2,
      );
    }
    
    // Default gradient border
    return GradientBoxBorder(
      gradient: LinearGradient(
        colors: [
          Theme.of(context).colorScheme.primary.withValues(alpha: 0.33),
          Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.33),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      width: 2,
    );
  }
}