import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/training_display_constants.dart';
import '../../domain/entities/training_display_state_entity.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../services/training_display_service.dart';
import '../utils/endurance_widget_utils.dart';
import '../../../device/domain/entities/training_session_entity.dart';

/// Custom pull state widget for endurance training
class EndurancePullStateWidget extends ConsumerWidget {
  final String pullMessage;
  
  const EndurancePullStateWidget({
    super.key,
    required this.pullMessage,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(trainingDisplayConfigProvider('endurance'));
    final style = config.getStyleForState(TrainingDisplayState.pull);
    
    return Positioned(
      top: EnduranceWidgetUtils.getTopPosition(context),
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: EnduranceWidgetUtils.getVerticalOffset(context),
        child: EnduranceWidgetUtils.createAnimatedWrapper(
          style: style,
          child: Container(
            width: double.infinity,
            padding: EnduranceWidgetUtils.getStandardPadding(context),
            decoration: EnduranceWidgetUtils.getStandardContainerDecoration(context, style),
            child: Center(
              child: Text(
                pullMessage,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EnduranceWidgetUtils.getStandardTextStyle(context, customFontSize: TrainingDisplayConstants.enduranceFontSize),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Down state widget - always green as it's an action instruction
class EnduranceDownStateWidget extends ConsumerWidget {
  const EnduranceDownStateWidget({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(trainingDisplayConfigProvider('endurance'));
    final style = config.getStyleForState(TrainingDisplayState.hold);
    
    // Always use green - DOWN is an instruction to release, not a status
    const backgroundColor = AppColors.enduranceSuccess;
    
    return Positioned(
      top: EnduranceWidgetUtils.getTopPosition(context),
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: EnduranceWidgetUtils.getVerticalOffset(context),
        child: EnduranceWidgetUtils.createAnimatedWrapper(
          style: style,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: AppBorderRadii.card,
              border: EnduranceWidgetUtils.getBorder(context, style),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppBorderRadius.card - TrainingDisplayConstants.borderRadiusOffset),
              child: Container(
                width: double.infinity,
                padding: EnduranceWidgetUtils.getStandardPadding(context),
                decoration: const BoxDecoration(
                  color: backgroundColor,
                ),
                child: Center(
                  child: Text(
                    'DOWN',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: TrainingDisplayConstants.enduranceFontSize * ResponsiveUtils.responsiveFontScale(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rest state widget with countdown and next hand indication
class EnduranceRestStateWidget extends ConsumerWidget {
  final int remainingRestTime;
  final TargetHands targetHands;
  final HandSelection? currentHand; // Add current hand for both mode
  final Animation<double>? depletionAnimation;
  final bool isRestBetweenSets;
  
  const EnduranceRestStateWidget({
    super.key,
    required this.remainingRestTime,
    required this.targetHands,
    this.currentHand,
    this.depletionAnimation,
    this.isRestBetweenSets = false,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(trainingDisplayConfigProvider('endurance'));
    final style = config.getStyleForState(TrainingDisplayState.hold);
    
    // Use blue color for rest between sets, orange for rest between reps
    final barColor = isRestBetweenSets 
        ? AppColors.enduranceRestBlue  // Blue for rest between sets
        : AppColors.enduranceWarning;  // Orange for rest between reps
    
    return Positioned(
      top: EnduranceWidgetUtils.getTopPosition(context),
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: EnduranceWidgetUtils.getVerticalOffset(context),
        child: AnimatedOpacity(
          duration: style.animationDuration,
          curve: style.animationCurve,
          opacity: 1.0,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: style.backgroundColor,
              borderRadius: AppBorderRadii.card,
              border: EnduranceWidgetUtils.getBorder(context, style),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppBorderRadius.card - TrainingDisplayConstants.borderRadiusOffset),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Depleting animation bar with dynamic color
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: depletionAnimation ?? const AlwaysStoppedAnimation(0.0),
                      builder: (context, child) {
                        final progress = depletionAnimation?.value ?? 0.0;
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress,
                            child: Container(
                              decoration: BoxDecoration(
                                color: barColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Text with proper padding
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.responsiveSpacing(context, 24.0),
                      vertical: ResponsiveUtils.responsiveSpacing(context, 16.0),
                    ),
                    child: Center(
                      child: Text(
                        _getRestMessage(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: TrainingDisplayConstants.enduranceFontSize * ResponsiveUtils.responsiveFontScale(context),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  String _getRestMessage() {
    // For rest between sets, always show "Rest X" regardless of hand mode
    if (isRestBetweenSets) {
      return 'Rest $remainingRestTime';
    }
    
    // For rest between reps, show hand-specific message
    switch (targetHands) {
      case TargetHands.left:
        return 'LH IN $remainingRestTime';
      case TargetHands.right:
        return 'RH IN $remainingRestTime';
      case TargetHands.both:
        // For both hands mode, use the current hand
        if (currentHand == HandSelection.left) {
          return 'LH IN $remainingRestTime';
        } else {
          return 'RH IN $remainingRestTime';
        }
    }
  }
}

/// Hold state widget with animation and pulsing effect
class EnduranceHoldStateWidget extends ConsumerWidget {
  final int remainingHoldTime;
  final bool isAnimationPaused;
  final bool isInGracePeriod;
  final Animation<double>? depletionAnimation;
  final Animation<double>? pulseAnimation;
  
  const EnduranceHoldStateWidget({
    super.key,
    required this.remainingHoldTime,
    required this.isAnimationPaused,
    required this.isInGracePeriod,
    this.depletionAnimation,
    this.pulseAnimation,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(trainingDisplayConfigProvider('endurance'));
    final style = config.getStyleForState(TrainingDisplayState.hold);
    
    return Positioned(
      top: EnduranceWidgetUtils.getTopPosition(context),
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: EnduranceWidgetUtils.getVerticalOffset(context),
        child: AnimatedOpacity(
          duration: style.animationDuration,
          curve: style.animationCurve,
          opacity: 1.0,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: style.backgroundColor,
              borderRadius: AppBorderRadii.card,
              border: EnduranceWidgetUtils.getBorder(context, style),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppBorderRadius.card - TrainingDisplayConstants.borderRadiusOffset),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Depleting animation bar
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: depletionAnimation ?? const AlwaysStoppedAnimation(0.0),
                      builder: (context, child) {
                        final progress = depletionAnimation?.value ?? 0.0;
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress,
                            child: Container(
                              decoration: const BoxDecoration(
                                color: AppColors.enduranceWarning,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Text with proper padding and pulsing effect when paused
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.responsiveSpacing(context, 24.0),
                      vertical: ResponsiveUtils.responsiveSpacing(context, 16.0),
                    ),
                    child: (isAnimationPaused || isInGracePeriod)
                        ? AnimatedBuilder(
                            animation: pulseAnimation ?? const AlwaysStoppedAnimation(1.0),
                            builder: (context, child) {
                              final opacity = pulseAnimation?.value ?? 1.0;
                              return Text(
                                'HOLD $remainingHoldTime',
                                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  color: Color.lerp(
                                    AppColors.enduranceWarning,
                                    Theme.of(context).colorScheme.onSurface,
                                    opacity,
                                  ),
                                  fontWeight: FontWeight.bold,
                                  fontSize: TrainingDisplayConstants.enduranceFontSize * ResponsiveUtils.responsiveFontScale(context),
                                ),
                              );
                            },
                          )
                        : Text(
                            'HOLD $remainingHoldTime',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: TrainingDisplayConstants.enduranceFontSize * ResponsiveUtils.responsiveFontScale(context),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}