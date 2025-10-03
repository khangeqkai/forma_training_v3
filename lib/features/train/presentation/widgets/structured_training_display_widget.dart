import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/training_display_state_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/training_session_state_entity.dart';
import '../services/training_display_service.dart';
import '../controllers/training_session_controller.dart';
import '../services/training_animation_service.dart';
import '../providers/success_gradient_provider.dart';
import '../providers/rest_gradient_provider.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/training_display_constants.dart';
import '../utils/training_display_widget_utils.dart';
import 'training_display_widget.dart';

/// Display widget for structured training showing appropriate state
class StructuredTrainingDisplayWidget extends ConsumerStatefulWidget {
  final String profileId;
  final double? currentValue;
  final bool hasReachedThreshold;
  final TrainingAnimationService animationService;

  const StructuredTrainingDisplayWidget({
    super.key,
    required this.profileId,
    this.currentValue,
    required this.hasReachedThreshold,
    required this.animationService,
  });

  @override
  ConsumerState<StructuredTrainingDisplayWidget> createState() =>
      _StructuredTrainingDisplayWidgetState();
}

class _StructuredTrainingDisplayWidgetState
    extends ConsumerState<StructuredTrainingDisplayWidget>
    with TickerProviderStateMixin {
  // Use the animation service from the session page (passed as parameter)
  TrainingAnimationService get _animationService => widget.animationService;

  @override
  Widget build(BuildContext context) {
    final sessionState =
        ref.watch(trainingSessionControllerProvider(widget.profileId));

    if (!sessionState.isActive) {
      return const SizedBox.shrink();
    }

    // Rest phase has highest priority
    if (sessionState.isInRestPhase) {
      return _buildRestState(sessionState);
    } else if (!widget.hasReachedThreshold) {
      // Show LEFT/RIGHT HAND message before 2kg threshold
      // Hide all gradients during this state
      Future(() {
        if (mounted) {
          ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
          ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
        }
      });
      return _buildPullState(sessionState);
    } else if (sessionState.isShowingDown) {
      return _buildDownState();
    } else if ((sessionState.isInHoldPhase || _animationService.isInGracePeriod) &&
        sessionState.remainingHoldTime > 0) {
      // Hide all gradients during hold state
      Future(() {
        if (mounted) {
          ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
          ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
        }
      });
      // Show ONLY hold countdown during hold phase (like structured training) - NO kg value
      return _buildHoldState(sessionState);
    } else {
      // Hide all gradients during normal force reading
      Future(() {
        if (mounted) {
          ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
          ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
        }
      });
      // Show force reading
      return TrainingDisplayWidget(
        trainingMode: 'structured_training',
        currentValue: widget.currentValue,
        hasReachedThreshold: true,
        forceState: TrainingDisplayState.activeReading,
      );
    }
  }

  Widget _buildPullState(TrainingSessionStateEntity sessionState) {
    final config = ref.watch(trainingDisplayConfigProvider('structured_training'));
    final style = config.getStyleForState(TrainingDisplayState.pull);
    final pullMessage = _getPullMessage(sessionState.currentHandType);

    return Positioned(
      top: TrainingDisplayWidgetUtils.getTopPosition(context),
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: TrainingDisplayWidgetUtils.getVerticalOffset(context),
        child: TrainingDisplayWidgetUtils.createAnimatedWrapper(
          style: style,
          child: Container(
            width: double.infinity,
            padding: TrainingDisplayWidgetUtils.getStandardPadding(context),
            decoration:
                TrainingDisplayWidgetUtils.getStandardContainerDecoration(context, style),
            child: Center(
              child: Text(
                pullMessage,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TrainingDisplayWidgetUtils.getStandardTextStyle(context,
                    customFontSize: TrainingDisplayConstants.enduranceFontSize),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDownState() {
    final config = ref.watch(trainingDisplayConfigProvider('structured_training'));
    final style = config.getStyleForState(TrainingDisplayState.hold);
    const backgroundColor = AppColors.enduranceSuccess;

    // Show success gradient background when showing DOWN
    Future(() {
      if (mounted) {
        ref.read(successGradientNotifierProvider.notifier).showSuccessGradient();
      }
    });

    return Positioned(
      top: TrainingDisplayWidgetUtils.getTopPosition(context),
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: TrainingDisplayWidgetUtils.getVerticalOffset(context),
        child: TrainingDisplayWidgetUtils.createAnimatedWrapper(
          style: style,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: AppBorderRadii.card,
              border: TrainingDisplayWidgetUtils.getBorder(context, style),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppBorderRadius.card -
                  TrainingDisplayConstants.borderRadiusOffset),
              child: Container(
                width: double.infinity,
                padding: TrainingDisplayWidgetUtils.getStandardPadding(context),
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
                          fontSize: TrainingDisplayConstants.enduranceFontSize *
                              ResponsiveUtils.responsiveFontScale(context),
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

  Widget _buildRestState(TrainingSessionStateEntity sessionState) {
    final config = ref.watch(trainingDisplayConfigProvider('structured_training'));
    final style = config.getStyleForState(TrainingDisplayState.hold);
    const barColor = AppColors.enduranceRestBlue;

    // Show rest gradient background when in rest phase
    Future(() {
      if (mounted) {
        ref.read(restGradientNotifierProvider.notifier).showRestGradient();
        ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
      }
    });

    return Positioned(
      top: TrainingDisplayWidgetUtils.getTopPosition(context),
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: TrainingDisplayWidgetUtils.getVerticalOffset(context),
        child: AnimatedOpacity(
          duration: style.animationDuration,
          curve: style.animationCurve,
          opacity: 1.0,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: style.backgroundColor,
              borderRadius: AppBorderRadii.card,
              border: TrainingDisplayWidgetUtils.getBorder(context, style),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppBorderRadius.card -
                  TrainingDisplayConstants.borderRadiusOffset),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Depleting animation bar
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _animationService.depletionAnimation ??
                          const AlwaysStoppedAnimation(0.0),
                      builder: (context, child) {
                        final progress =
                            _animationService.depletionAnimation?.value ?? 0.0;
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress,
                            child: Container(
                              decoration: const BoxDecoration(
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
                      horizontal:
                          ResponsiveUtils.responsiveSpacing(context, 24.0),
                      vertical:
                          ResponsiveUtils.responsiveSpacing(context, 16.0),
                    ),
                    child: Center(
                      child: Text(
                        'Rest ${sessionState.remainingRestTime}',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: TrainingDisplayConstants
                                          .enduranceFontSize *
                                      ResponsiveUtils.responsiveFontScale(
                                          context),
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

  Widget _buildHoldState(TrainingSessionStateEntity sessionState) {
    final config = ref.watch(trainingDisplayConfigProvider('structured_training'));
    final style = config.getStyleForState(TrainingDisplayState.hold);

    return Positioned(
      top: TrainingDisplayWidgetUtils.getTopPosition(context),
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: TrainingDisplayWidgetUtils.getVerticalOffset(context),
        child: AnimatedOpacity(
          duration: style.animationDuration,
          curve: style.animationCurve,
          opacity: 1.0,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: style.backgroundColor,
              borderRadius: AppBorderRadii.card,
              border: TrainingDisplayWidgetUtils.getBorder(context, style),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppBorderRadius.card -
                  TrainingDisplayConstants.borderRadiusOffset),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Depleting animation bar
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _animationService.depletionAnimation ??
                          const AlwaysStoppedAnimation(0.0),
                      builder: (context, child) {
                        final progress =
                            _animationService.depletionAnimation?.value ?? 0.0;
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
                  // Text with proper padding and pulsing effect when out of zone
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          ResponsiveUtils.responsiveSpacing(context, 24.0),
                      vertical:
                          ResponsiveUtils.responsiveSpacing(context, 16.0),
                    ),
                    child: (_animationService.isAnimationPaused || _animationService.isInGracePeriod)
                        ? AnimatedBuilder(
                            animation: _animationService.pulseAnimation ??
                                const AlwaysStoppedAnimation(1.0),
                            builder: (context, child) {
                              final opacity = _animationService.pulseAnimation?.value ?? 1.0;
                              return Text(
                                'HOLD ${sessionState.remainingHoldTime}',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  color: Color.lerp(
                                    AppColors.enduranceWarning,
                                    Theme.of(context).colorScheme.onSurface,
                                    opacity,
                                  ),
                                  fontWeight: FontWeight.bold,
                                  fontSize: TrainingDisplayConstants.enduranceFontSize *
                                      ResponsiveUtils.responsiveFontScale(context),
                                ),
                              );
                            },
                          )
                        : Center(
                            child: Text(
                              'HOLD ${sessionState.remainingHoldTime}',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: TrainingDisplayConstants.enduranceFontSize *
                                    ResponsiveUtils.responsiveFontScale(context),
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

  String _getPullMessage(RepetitionType? handType) {
    if (handType == null || handType == RepetitionType.rest) {
      return 'PULL';
    }

    switch (handType) {
      case RepetitionType.left:
        return 'LEFT';
      case RepetitionType.right:
        return 'RIGHT';
      case RepetitionType.rest:
        return 'REST';
    }
  }
}
