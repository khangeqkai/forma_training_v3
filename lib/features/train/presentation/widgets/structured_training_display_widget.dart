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
import '../providers/hold_zone_provider.dart';
import '../../domain/services/hold_zone_tracker.dart';
import '../../domain/services/rest_final_count.dart';
import '../../../../core/theme/training_display_constants.dart';
import '../utils/training_display_widget_utils.dart';
import '../utils/training_screen_layout.dart';
import 'training_display_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../train_strings.dart';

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

    // Rest phase has highest priority. DOWN comes before the pull prompt:
    // when the user lets go, the rep's threshold flag is reset before the rep
    // is saved, and DOWN must stay until the next rep or rest begins.
    if (sessionState.isInRestPhase) {
      return _buildRestState(sessionState);
    } else if (sessionState.isShowingDown) {
      return _buildDownState(failed: sessionState.isFailedDown);
    } else if (!widget.hasReachedThreshold) {
      // Show LEFT/RIGHT HAND message before 2kg threshold
      // Hide all gradients during this state
      Future(() {
        if (mounted) {
          ref
              .read(successGradientNotifierProvider.notifier)
              .hideSuccessGradient();
          ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
        }
      });
      return _buildPullState(sessionState);
    } else if ((sessionState.isInHoldPhase ||
            _animationService.isInGracePeriod) &&
        sessionState.remainingHoldTime > 0) {
      // Hide all gradients during hold state
      Future(() {
        if (mounted) {
          ref
              .read(successGradientNotifierProvider.notifier)
              .hideSuccessGradient();
          ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
        }
      });
      // Show ONLY hold countdown during hold phase (like structured training) - NO kg value
      return _buildHoldState(sessionState);
    } else {
      // Hide all gradients during normal force reading
      Future(() {
        if (mounted) {
          ref
              .read(successGradientNotifierProvider.notifier)
              .hideSuccessGradient();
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
    final config =
        ref.watch(trainingDisplayConfigProvider('structured_training'));
    final style = config.getStyleForState(TrainingDisplayState.pull);
    final pullMessage = _getPullMessage(sessionState.currentHandType);

    return Positioned(
      top: TrainingScreenLayout.of(context).readoutTop,
      left: 0,
      right: 0,
      child: TrainingDisplayWidgetUtils.createAnimatedWrapper(
        style: style,
        child: Container(
          width: double.infinity,
          padding: TrainingDisplayWidgetUtils.getStandardPadding(context),
          decoration: TrainingDisplayWidgetUtils.getStandardContainerDecoration(
              context, style),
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
    );
  }

  Widget _buildDownState({required bool failed}) {
    final config =
        ref.watch(trainingDisplayConfigProvider('structured_training'));
    final style = config.getStyleForState(TrainingDisplayState.hold);
    // Gold for a finished hold, red for a failed one (the screen matches).
    final backgroundColor = failed ? AppColors.danger : AppColors.gold600;

    if (!failed) {
      Future(() {
        if (mounted) {
          ref
              .read(successGradientNotifierProvider.notifier)
              .showSuccessGradient();
        }
      });
    }

    return Positioned(
      top: TrainingScreenLayout.of(context).readoutTop,
      left: 0,
      right: 0,
      child: TrainingDisplayWidgetUtils.createAnimatedWrapper(
        style: style,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: AppBorderRadii.lg,
            border: TrainingDisplayWidgetUtils.getBorder(context, style),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppBorderRadius.lg -
                TrainingDisplayConstants.borderRadiusOffset),
            child: Container(
              width: double.infinity,
              padding: TrainingDisplayWidgetUtils.getStandardPadding(context),
              decoration: BoxDecoration(
                color: backgroundColor,
              ),
              child: Center(
                child: Text(
                  TrainStrings.down,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: TrainingDisplayConstants.enduranceFontSize,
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
    final config =
        ref.watch(trainingDisplayConfigProvider('structured_training'));
    final style = config.getStyleForState(TrainingDisplayState.hold);
    final colorScheme = Theme.of(context).colorScheme;
    const barColor = AppColors.rest;
    // The last seconds of a rest turn the box white, so the user sees from
    // the corner of an eye that the next hold is coming.
    final finalCount = isRestFinalCount(
      restSeconds: sessionState.currentRepetition?.durationSeconds,
      remainingSeconds: sessionState.remainingRestTime,
    );
    final countSwitch = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppDurations.fast;

    // Show rest gradient background when in rest phase
    Future(() {
      if (mounted) {
        ref.read(restGradientNotifierProvider.notifier).showRestGradient();
        ref
            .read(successGradientNotifierProvider.notifier)
            .hideSuccessGradient();
      }
    });

    return Positioned(
      top: TrainingScreenLayout.of(context).readoutTop,
      left: 0,
      right: 0,
      child: AnimatedOpacity(
        duration: style.animationDuration,
        curve: style.animationCurve,
        opacity: 1.0,
        child: AnimatedContainer(
          duration: countSwitch,
          width: double.infinity,
          decoration: BoxDecoration(
            color: finalCount ? colorScheme.primary : style.backgroundColor,
            borderRadius: AppBorderRadii.lg,
            border: TrainingDisplayWidgetUtils.getBorder(context, style),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppBorderRadius.lg -
                TrainingDisplayConstants.borderRadiusOffset),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Depleting animation bar (gone once the box turns white)
                if (!finalCount)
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
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.lg),
                    vertical: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md),
                  ),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: countSwitch,
                      style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                            color: finalCount
                                ? colorScheme.onPrimary
                                : colorScheme.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: TrainingDisplayConstants.enduranceFontSize,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                      child: Text(
                        finalCount
                            ? TrainStrings.restFinalCount(
                                sessionState.remainingRestTime)
                            : TrainStrings.restCountdown(
                                sessionState.remainingRestTime),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHoldState(TrainingSessionStateEntity sessionState) {
    final config =
        ref.watch(trainingDisplayConfigProvider('structured_training'));
    final style = config.getStyleForState(TrainingDisplayState.hold);
    final onSurface = Theme.of(context).colorScheme.onSurface;
    // Out of the zone the box says what to do instead of the count.
    final label = switch (ref.watch(holdZoneNotifierProvider)) {
      HoldZone.under => TrainStrings.pullHarder,
      HoldZone.over => TrainStrings.easeOff,
      _ => TrainStrings.holdCount(sessionState.remainingHoldTime),
    };

    return Positioned(
      top: TrainingScreenLayout.of(context).readoutTop,
      left: 0,
      right: 0,
      child: AnimatedOpacity(
        duration: style.animationDuration,
        curve: style.animationCurve,
        opacity: 1.0,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: style.backgroundColor,
            borderRadius: AppBorderRadii.lg,
            border: TrainingDisplayWidgetUtils.getBorder(context, style),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppBorderRadius.lg -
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
                            decoration: BoxDecoration(
                              color:
                                  onSurface.withValues(alpha: AppOpacity.x20),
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
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.lg),
                    vertical: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md),
                  ),
                  child: (_animationService.isAnimationPaused ||
                          _animationService.isInGracePeriod)
                      ? AnimatedBuilder(
                          animation: _animationService.pulseAnimation ??
                              const AlwaysStoppedAnimation(1.0),
                          builder: (context, child) {
                            final opacity =
                                _animationService.pulseAnimation?.value ?? 1.0;
                            return Text(
                              label,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineLarge
                                  ?.copyWith(
                                    color: Color.lerp(
                                      onSurface.withValues(
                                          alpha: AppOpacity.x60),
                                      onSurface,
                                      opacity,
                                    ),
                                    fontWeight: FontWeight.w700,
                                    fontSize: TrainingDisplayConstants
                                        .enduranceFontSize,
                                  ),
                            );
                          },
                        )
                      : Center(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: Theme.of(context)
                                .textTheme
                                .headlineLarge
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: TrainingDisplayConstants
                                      .enduranceFontSize,
                                ),
                          ),
                        ),
                ),
              ],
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
