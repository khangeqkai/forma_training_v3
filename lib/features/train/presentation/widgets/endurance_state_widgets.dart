import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/training_display_state_entity.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../services/training_display_service.dart';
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
            child: Center(
              child: Text(
                pullMessage,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 62 * ResponsiveUtils.responsiveFontScale(context),
                ),
              ),
            ),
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
  
  dynamic _getBorder(BuildContext context, dynamic style) {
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

/// Down state widget for successful hold completion
class EnduranceDownStateWidget extends ConsumerWidget {
  const EnduranceDownStateWidget({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(trainingDisplayConfigProvider('endurance'));
    final style = config.getStyleForState(TrainingDisplayState.hold);
    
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
            decoration: BoxDecoration(
              borderRadius: AppBorderRadii.card,
              border: _getBorder(context, style),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppBorderRadius.card - 2),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, 24.0),
                  vertical: ResponsiveUtils.responsiveSpacing(context, 16.0),
                ),
                decoration: const BoxDecoration(
                  color: AppColors.enduranceSuccess,
                ),
                child: Center(
                  child: Text(
                    'DOWN',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 62 * ResponsiveUtils.responsiveFontScale(context),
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
  
  double _getTopPosition(BuildContext context) {
    final availableHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    return availableHeight / 3;
  }
  
  dynamic _getBorder(BuildContext context, dynamic style) {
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

/// Rest state widget with countdown and next hand indication
class EnduranceRestStateWidget extends ConsumerWidget {
  final int remainingRestTime;
  final TargetHands targetHands;
  final HandSelection? currentHand; // Add current hand for both mode
  final Animation<double>? depletionAnimation;
  
  const EnduranceRestStateWidget({
    super.key,
    required this.remainingRestTime,
    required this.targetHands,
    this.currentHand,
    this.depletionAnimation,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(trainingDisplayConfigProvider('endurance'));
    final style = config.getStyleForState(TrainingDisplayState.hold);
    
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
            decoration: BoxDecoration(
              color: style.backgroundColor,
              borderRadius: AppBorderRadii.card,
              border: _getBorder(context, style),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppBorderRadius.card - 2),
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
                  // Text with proper padding
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.responsiveSpacing(context, 24.0),
                      vertical: ResponsiveUtils.responsiveSpacing(context, 16.0),
                    ),
                    child: Center(
                      child: Text(
                        _getNextHandMessage(targetHands, currentHand),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 62 * ResponsiveUtils.responsiveFontScale(context),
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
  
  String _getNextHandMessage(TargetHands targetHands, HandSelection? currentHand) {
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
  
  double _getTopPosition(BuildContext context) {
    final availableHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    return availableHeight / 3;
  }
  
  dynamic _getBorder(BuildContext context, dynamic style) {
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
            decoration: BoxDecoration(
              color: style.backgroundColor,
              borderRadius: AppBorderRadii.card,
              border: _getBorder(context, style),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppBorderRadius.card - 2),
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
                                    Colors.white,
                                    opacity,
                                  ),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 62 * ResponsiveUtils.responsiveFontScale(context),
                                ),
                              );
                            },
                          )
                        : Text(
                            'HOLD $remainingHoldTime',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 62 * ResponsiveUtils.responsiveFontScale(context),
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
  
  double _getTopPosition(BuildContext context) {
    final availableHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    return availableHeight / 3;
  }
  
  dynamic _getBorder(BuildContext context, dynamic style) {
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