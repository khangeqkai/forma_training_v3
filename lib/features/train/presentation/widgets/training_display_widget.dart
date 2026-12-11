import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/training_display_constants.dart';
import '../../domain/entities/training_display_state_entity.dart';
import '../../domain/entities/training_display_config_entity.dart';
import '../services/training_display_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../device/presentation/controllers/training_link_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../train_strings.dart';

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
    
    final display = _buildDisplayForState(
      context: context,
      displayEntity: displayEntity,
      config: config,
      isMetric: isMetric,
      calculationService: displayService.calculationService,
    );

    // A reading or hold time that is out of date is dimmed, so nobody reads
    // a frozen number as live. Rest countdowns keep running and stay bright.
    final readingsStale = ref.watch(
        trainingLinkControllerProvider.select((link) => link.hasProblem));
    final showsLiveData =
        displayEntity.state == TrainingDisplayState.activeReading ||
            displayEntity.state == TrainingDisplayState.hold;

    // The Positioned must be this widget's outermost child: it is placed
    // directly in the caller's Stack. Wrapped in anything else, a release
    // build throws while laying it out and shows Flutter's grey error box
    // over the whole screen (a debug build only logs it).
    return Positioned(
      top: _getTopPosition(context),
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: const Offset(0, -35),
        child: AnimatedOpacity(
          opacity: readingsStale && showsLiveData ? AppOpacity.x30 : 1,
          duration: const Duration(milliseconds: 200),
          child: display,
        ),
      ),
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
          TrainStrings.pull,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
            fontSize: customFontSize ?? TrainingDisplayConstants.baseFontSize,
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
      spacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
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
              fontWeight: FontWeight.w700,
              fontSize: positioning.fontSize,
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
                fontWeight: FontWeight.w700,
                fontSize: positioning.fontSize,
              ),
            ),
          ),
      ],
    );

    // Make tappable only for max_pull and playground training modes when onTap is provided
    final shouldEnableTap = (trainingMode == 'max_pull' || trainingMode == 'playground') && onTap != null;
    
    if (!shouldEnableTap) {
      return _buildContainer(context: context, style: style, child: stackChild);
    }

    // Until the first pull the number can be zeroed by tapping it; say so
    // under it, fading out with the red pull cue.
    return _buildContainer(
      context: context,
      style: style,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          onTap?.call();
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            stackChild,
            // Fades and then folds away, so after the first pull the
            // readout takes the same space as in the other modes
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 1000),
              sizeCurve: Curves.easeInOut,
              crossFadeState: hasReachedThreshold
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              secondChild: const SizedBox(width: double.infinity),
              firstChild: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.touch_app_outlined,
                    size: AppIconSizes.sm,
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: AppOpacity.x80),
                  ),
                  AppSizedBox.widthXs,
                  Text(
                    TrainStrings.tapToZero,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: AppOpacity.x80),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
            fontWeight: FontWeight.w700,
            fontSize: customFontSize ?? TrainingDisplayConstants.baseFontSize,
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
          TrainStrings.complete,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
            fontSize: customFontSize ?? TrainingDisplayConstants.baseFontSize,
          ),
        ),
      ),
    );
  }
  
  /// The readout's box; [build] places it on the screen.
  Widget _buildContainer({
    required BuildContext context,
    required DisplayStyleEntity style,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: AppBorderRadii.lg,
        border: _getBorder(context, style),
      ),
      child: child,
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
          Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x30),
          AppColors.accent.withValues(alpha: AppOpacity.x30),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      width: 2,
    );
  }
}