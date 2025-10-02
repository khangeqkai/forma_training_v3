import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/structured_training_target_service.dart';
import '../../domain/services/max_pull_data_service.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import '../controllers/training_session_controller.dart';
import '../providers/max_pull_data_provider.dart';
import '../providers/success_gradient_provider.dart';
import '../providers/rest_gradient_provider.dart';
import '../widgets/centralized_real_time_force_chart.dart';
import '../widgets/structured_training_display_widget.dart';
import '../widgets/structured_training_hand_indicators.dart';
import '../services/endurance_animation_service.dart';
import '../utils/training_session_utils.dart';
import 'training_session_save_page.dart';

/// Structured training session page for training profiles with repetition matrix
class StructuredTrainingSessionPage extends ConsumerStatefulWidget {
  final TrainingProfileEntity profile;

  const StructuredTrainingSessionPage({
    super.key,
    required this.profile,
  });

  @override
  ConsumerState<StructuredTrainingSessionPage> createState() =>
      _StructuredTrainingSessionPageState();
}

class _StructuredTrainingSessionPageState
    extends ConsumerState<StructuredTrainingSessionPage>
    with TickerProviderStateMixin {
  final StructuredTrainingTargetService _targetService =
      StructuredTrainingTargetService();
  final EnduranceAnimationService _animationService =
      EnduranceAnimationService();

  Timer? _holdTimer;
  Timer? _restTimer;
  Timer? _gracePeriodTimer;
  bool _isInGracePeriod = false;
  bool _hasReachedThreshold = false; // Tracks if force reached 2kg threshold

  @override
  void initState() {
    super.initState();
    // Training is already initialized from training_page
    // Just start the session
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startTrainingSession();
    });

    // Listen to training state changes to update logic
    ref.listenManual(trainingModeControllerProvider, (previous, next) {
      if (mounted) {
        _updateTrainingLogic();
      }
    });
  }

  void _startTrainingSession() {
    // Initialize session controller with profile data
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .initialize(widget.profile);

    // Start training session
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .startTraining();
  }

  @override
  void didUpdateWidget(StructuredTrainingSessionPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateTrainingLogic();
  }

  void _updateTrainingLogic() {
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;

    // Handle skip trigger
    if (sessionState.skipRepTriggered) {
      _handleSkip();
      return;
    }

    // Handle rest phase
    if (sessionState.isInRestPhase) {
      return; // Skip all other logic during rest
    }

    // Handle DOWN state - progress when user drops below 2kg
    if (sessionState.isShowingDown && currentValue < 2.0) {
      debugPrint('📉 [DOWN] User dropped below 2kg (${currentValue.toStringAsFixed(1)}kg) - progressing');
      _handleRepComplete(isFailed: sessionState.isFailedDown);
      return;
    }

    // Handle entering target zone during PULL state - reset flag and start hold timer
    final isInTargetZone = _isCurrentValueInTargetZone();
    if (currentValue >= 2.0 &&
        isInTargetZone &&
        sessionState.shouldShowInitialPull) {
      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .resetInitialPullFlag();
      _startHoldTimer();
    }
    // Start hold timer when entering target zone (normal case)
    else if (currentValue >= 2.0 &&
        isInTargetZone &&
        !sessionState.isInHoldPhase &&
        !sessionState.isShowingDown) {
      _startHoldTimer();
    }

    // Handle grace period during hold
    if (sessionState.isInHoldPhase && !sessionState.isShowingDown) {
      if (!isInTargetZone && !_isInGracePeriod) {
        _startGracePeriod();
      } else if (isInTargetZone && _isInGracePeriod) {
        _cancelGracePeriod();
      }
    }
  }

  bool _isCurrentValueInTargetZone() {
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;

    if (currentRep == null || currentRep.type == RepetitionType.rest) {
      return false;
    }

    // Get max pull statistics if needed for percentage-based modes (same as chart)
    MaxPullStatistics? maxPullStats;
    if (widget.profile.targetPowerMode == TargetPowerMode.percentMaxPull ||
        widget.profile.targetPowerMode == TargetPowerMode.percentTodaysMaxPull) {
      final maxPullStatsAsync = ref.read(maxPullStatisticsByDeviceProvider(widget.profile.deviceId));

      maxPullStats = maxPullStatsAsync.when(
        data: (stats) => stats,
        loading: () => MaxPullDataService.getDefaultStatistics(),
        error: (_, __) => MaxPullDataService.getDefaultStatistics(),
      );
    }

    final targetZone = _targetService.calculateTargetZone(
      repetition: currentRep,
      targetPowerMode: widget.profile.targetPowerMode,
      maxPullStats: maxPullStats,
      currentHandType: currentRep.type,
    );

    if (targetZone == null) {
      return false;
    }

    // Only check lower bound - user can pull harder than upper bound without penalty
    final isInZone = currentValue >= targetZone.lowerBound;

    return isInZone;
  }

  void _startHoldTimer() {
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;

    if (currentRep == null) return;

    final duration = currentRep.durationSeconds;

    debugPrint('⏱️ [HoldTimer] Starting - duration: ${duration}s');

    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .startHoldPhase(duration);

    _animationService.startHoldTimer(
      duration: duration,
      vsync: this,
      onTimerComplete: _showDownState,
      onTimerTick: (tick) {
        if (mounted) {
          final remainingTime = duration - tick;
          debugPrint('⏱️ Tick $tick/$duration (remaining: $remainingTime)');
          ref
              .read(
                  trainingSessionControllerProvider(widget.profile.id).notifier)
              .updateRemainingHoldTime(remainingTime);

          // Check if timer is complete
          if (remainingTime <= 0) {
            _showDownState();
          }
        }
      },
      isInTargetZone: _isCurrentValueInTargetZone,
    );
  }

  void _showDownState() {
    if (!mounted) return;

    debugPrint('✅ [HoldComplete] Timer finished - calling showDownState()');

    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .showDownState(isFailed: false);

    debugPrint('✅ [HoldComplete] DOWN state set - showing green gradient');

    // Show success gradient background (green)
    Future(() {
      if (mounted) {
        ref.read(successGradientNotifierProvider.notifier).showSuccessGradient();
      }
    });
  }

  void _startGracePeriod() {
    _isInGracePeriod = true;
    const gracePeriodSeconds = 3;

    _animationService.startGracePeriod(
      () {
        if (mounted) {
          _handleFailedRep();
        }
      },
      this,
      gracePeriodSeconds: gracePeriodSeconds,
    );
  }

  void _cancelGracePeriod() {
    _isInGracePeriod = false;
    _animationService.cancelGracePeriod();
    _animationService.resumeAnimation();
  }

  void _handleFailedRep() {
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;

    if (currentValue < 2.0) {
      // User already released - skip to next rep
      _moveToNextRep();
    } else {
      // Still pulling - show failed DOWN state
      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .showDownState(isFailed: true);
    }
  }

  void _handleRepComplete({required bool isFailed}) {
    debugPrint('✅ [RepComplete] User dropped below 2kg - ${isFailed ? "FAILED" : "SUCCESS"} - progressing to next rep');

    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .hideDownState();

    // Hide success gradient when progressing
    Future(() {
      if (mounted) {
        ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
      }
    });

    _moveToNextRep();
  }

  void _moveToNextRep() {
    // Reset threshold flag for next rep
    setState(() {
      _hasReachedThreshold = false;
    });

    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .completeCurrentRep();

    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));

    if (sessionState.isCompleted) {
      _handleTrainingComplete();
      return;
    }

    // Check if next rep is rest
    final nextRep = sessionState.currentRepetition;
    if (nextRep?.type == RepetitionType.rest) {
      _startRestPhase();
    }
  }

  void _startRestPhase() {
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;

    if (currentRep == null) return;

    final duration = currentRep.durationSeconds;

    if (duration == 0) {
      _moveToNextRep();
      return;
    }

    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .startRestPhase(duration);

    // Show rest gradient background (blue)
    Future(() {
      if (mounted) {
        ref.read(restGradientNotifierProvider.notifier).showRestGradient();
      }
    });

    _animationService.startRestTimer(
      duration: duration,
      vsync: this,
      onTimerComplete: _stopRestPhase,
      onTimerTick: (tick) {
        if (mounted) {
          ref
              .read(
                  trainingSessionControllerProvider(widget.profile.id).notifier)
              .updateRemainingRestTime(duration - tick);
        }
      },
    );
  }

  void _stopRestPhase() {
    if (!mounted) return;

    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .stopRestPhase();

    // Hide rest gradient when rest phase ends
    Future(() {
      if (mounted) {
        ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
      }
    });

    _moveToNextRep();
  }

  void _handleSkip() {
    // Cancel all timers
    _animationService.cancelAllTimers();
    _isInGracePeriod = false;

    // Reset skip flag
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .resetSkipFlag();

    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));

    if (sessionState.isInRestPhase) {
      // Skip rest
      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .stopRestPhase();
      _moveToNextRep();
    } else {
      // Skip active rep
      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .hideDownState();
      _moveToNextRep();
    }
  }

  void _handleTrainingComplete() {
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            TrainingSessionSavePage(profileId: widget.profile.id),
      ),
    );
  }

  Future<void> _handleBackPress() async {
    // TODO: Show confirmation dialog if training in progress
    Navigator.of(context).pop();
  }

  void _handleSkipPress() {
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .triggerSkipRep();
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _restTimer?.cancel();
    _gracePeriodTimer?.cancel();
    _animationService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _handleBackPress();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final currentValue = trainingState.currentSession?.currentValue;

            // Check if threshold reached and update state (2kg threshold)
            if (currentValue != null &&
                currentValue >= 2.0 &&
                !_hasReachedThreshold) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _hasReachedThreshold = true;
                  });
                }
              });
            }

            return AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              decoration: TrainingSessionUtils.getBackgroundDecoration(
                context,
                'structured_training',
                ref: ref,
              ),
              child: Stack(
                children: [
                  // Main content
                  SafeArea(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveUtils.responsiveSpacing(
                            context, 24.0),
                      ),
                      child: _buildStructuredTrainingContent(),
                    ),
                  ),
                  // Unified bottom bar with back and skip buttons
                  UnifiedBottomBar.backAndSkip(
                    onBack: _handleBackPress,
                    onSkip: _handleSkipPress,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStructuredTrainingContent() {
    // Use mobile alignment utility for consistent calculation (EXACT COPY FROM ENDURANCE)
    final backButtonVisualCenter =
        MobileAlignmentUtils.calculateBackButtonVisualCenter(context);

    // Account for full line thickness (3.0px barWidth) to align visual baseline
    const lineThickness = 3.0;
    final adjustedPadding = backButtonVisualCenter + lineThickness;

    return Stack(
      children: [
        // Chart takes full available space
        Padding(
          padding: EdgeInsets.only(bottom: adjustedPadding),
          child: CentralizedRealTimeForceChart(
            showTrainingDisplay: false, // Disable chart's PULL display
            structuredTrainingProfileId: widget.profile.id, // Pass profile ID for target zones
            structuredTrainingProfile: widget.profile, // Pass full profile for targetPowerMode
          ),
        ),
        // Title overlay (no icon - text only)
        Positioned(
          top: ResponsiveUtils.responsiveSpacing(context, 24.0),
          left: 0,
          right: 0,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, 24.0),
            ),
            child: Text(
              widget.profile.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onInverseSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: (ResponsiveUtils.isSmallMobile(context) ? 18.0 : 22.0) *
                        ResponsiveUtils.responsiveFontScale(context),
                    height: 1.0,
                  ),
            ),
          ),
        ),
        // Custom training display with PULL LH/RH message and kg values
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final currentValue = trainingState.currentSession?.currentValue;

            return StructuredTrainingDisplayWidget(
              profileId: widget.profile.id,
              currentValue: currentValue,
              hasReachedThreshold: _hasReachedThreshold,
              animationService: _animationService,
            );
          },
        ),
        // Hand indicators always visible
        StructuredTrainingHandIndicators(
          profileId: widget.profile.id,
        ),
      ],
    );
  }
}
