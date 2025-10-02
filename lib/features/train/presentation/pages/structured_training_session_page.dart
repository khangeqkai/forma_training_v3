import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../device/domain/entities/device_connection_state.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/structured_training_target_service.dart';
import '../../domain/services/max_pull_data_service.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import '../../domain/services/training_sound_service.dart';
import '../controllers/training_session_controller.dart';
import '../providers/max_pull_data_provider.dart';
import '../providers/success_gradient_provider.dart';
import '../providers/rest_gradient_provider.dart';
import '../widgets/centralized_real_time_force_chart.dart';
import '../widgets/structured_training_display_widget.dart';
import '../widgets/structured_training_hand_indicators.dart';
import '../widgets/resume_countdown_dialog.dart';
import '../services/endurance_animation_service.dart';
import '../utils/training_session_utils.dart';
import 'training_session_save_page.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../../../profile/presentation/widgets/glassmorphic_dialog_widget.dart';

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
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final StructuredTrainingTargetService _targetService =
      StructuredTrainingTargetService();
  final EnduranceAnimationService _animationService =
      EnduranceAnimationService();

  Timer? _backgroundTimer;
  bool _isInGracePeriod = false;
  bool _hasReachedThreshold = false; // Tracks if force reached 2kg threshold
  DateTime? _backgroundTimestamp;
  int? _pausedRestTime; // Store remaining rest time when backgrounded
  int? _pausedRepIndex; // Store which rep we were on when paused
  bool _isResuming = false; // Block training logic during resume
  bool _deviceDisconnectedDuringRest = false; // Track if device disconnected during rest

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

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

    // Listen for device disconnection during training
    ref.listenManual(deviceControllerProvider, (previous, next) {
      if (mounted) {
        _handleDeviceStateChange(previous, next);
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
    // Block training logic during resume to prevent race conditions
    if (_isResuming) {
      debugPrint('🚫 [StructuredTraining] Blocked training logic - currently resuming');
      return;
    }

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
      onTimerComplete: () {
        if (_pausedRepIndex == null) {
          _showDownState();
        } else {
          debugPrint('🚫 [HoldTimer] Complete callback blocked - session is paused');
        }
      },
      onTimerTick: (tick) {
        if (mounted && _pausedRepIndex == null) {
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
        if (mounted && _pausedRepIndex == null) {
          // Only handle failed rep if we're NOT paused/backgrounded
          _handleFailedRep();
        } else {
          debugPrint('🚫 [GracePeriod] Callback blocked - session is paused');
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
      onTimerComplete: () {
        if (_pausedRepIndex == null) {
          _stopRestPhase();
        } else {
          debugPrint('🚫 [RestTimer] Complete callback blocked - session is paused');
        }
      },
      onTimerTick: (tick) {
        if (mounted && _pausedRepIndex == null) {
          final remainingTime = duration - tick;
          ref
              .read(
                  trainingSessionControllerProvider(widget.profile.id).notifier)
              .updateRemainingRestTime(remainingTime);

          // Play sound 1 second before rest ends
          if (remainingTime == 1) {
            TrainingSoundService().playRestBetweenSetsCompleteSound();
          }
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

    // Check if device disconnected during rest - show reconnection dialog now
    if (_deviceDisconnectedDuringRest) {
      final deviceState = ref.read(deviceControllerProvider);
      final isStillDisconnected = deviceState.connectedDevices.isEmpty;

      if (isStillDisconnected) {
        debugPrint('🔌 [StructuredTraining] Rest ended with device disconnected - showing reconnection dialog');
        _handleDeviceDisconnection();
        setState(() {
          _deviceDisconnectedDuringRest = false;
        });
        return; // Don't progress to next rep until device reconnects
      } else {
        debugPrint('✅ [StructuredTraining] Device reconnected during rest - continuing to next rep');
        setState(() {
          _deviceDisconnectedDuringRest = false;
        });
      }
    }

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

  void _handleAppGoingToBackground() {
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));

    if (!sessionState.isActive) return;

    // CRITICAL: Cancel all timers IMMEDIATELY to prevent rep progression during pause
    if (_pausedRepIndex == null) {
      // Only save rep index on first pause
      debugPrint('📱 [StructuredTraining] App going to background - cancelling timers');

      // Cancel animation service timers (the REAL timers being used)
      _animationService.cancelAllTimers();
      _isInGracePeriod = false;

      // Save current rep index AFTER canceling timers
      _pausedRepIndex = sessionState.currentRepIndex;
      debugPrint('💾 [StructuredTraining] Saved rep index: $_pausedRepIndex');

      // Pause training mode (send BLE stop command)
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      trainingController.pauseStructuredTraining();

      // Save current rest time if in rest phase
      if (sessionState.isInRestPhase) {
        _pausedRestTime = sessionState.remainingRestTime;
        debugPrint('💤 [StructuredTraining] Paused during rest - saving remaining time: $_pausedRestTime seconds');
      }

      // Record background timestamp (ONLY on first pause)
      _backgroundTimestamp = DateTime.now();

      // Start 10 minute timeout timer
      _backgroundTimer?.cancel();
      _backgroundTimer = Timer(const Duration(minutes: 10), () {
        if (mounted) {
          _handleSessionTimeout();
        }
      });
    } else {
      debugPrint('⏭️ [StructuredTraining] Already paused, rep index: $_pausedRepIndex');
    }
  }

  void _handleAppReturningFromBackground() {
    if (_backgroundTimestamp == null) return;

    final backgroundDuration = DateTime.now().difference(_backgroundTimestamp!);
    debugPrint('📱 [StructuredTraining] App resuming after ${backgroundDuration.inSeconds} seconds');

    // Check if session timed out (> 10 min)
    if (backgroundDuration.inMinutes >= 10) {
      _handleSessionTimeout();
      return;
    }

    // Cancel timeout timer
    _backgroundTimer?.cancel();

    // Update rest timer if was in rest phase
    if (_pausedRestTime != null) {
      final elapsedSeconds = backgroundDuration.inSeconds;
      final newRestTime = (_pausedRestTime! - elapsedSeconds).clamp(0, double.infinity).toInt();

      debugPrint('⏰ [StructuredTraining] Rest timer updated: $_pausedRestTime -> $newRestTime seconds');

      if (newRestTime <= 0) {
        // Rest completed during background - move to next rep
        debugPrint('✅ [StructuredTraining] Rest completed during background');
        _pausedRestTime = null;
        _stopRestPhase();
      } else {
        // Update remaining rest time
        _pausedRestTime = newRestTime;
        ref
            .read(trainingSessionControllerProvider(widget.profile.id).notifier)
            .updateRemainingRestTime(newRestTime);
      }
    }

    // Clear background timestamp
    _backgroundTimestamp = null;

    // Check device connection and resume
    _attemptResume();
  }

  void _attemptResume() {
    final deviceState = ref.read(deviceControllerProvider);
    final connectedDevice = deviceState.connectedDevices.isNotEmpty
        ? deviceState.connectedDevices.first
        : null;

    if (connectedDevice != null) {
      // Device connected - show countdown then resume training
      _showCountdownAndResume(connectedDevice.id);
    } else {
      // Device disconnected - navigate to BLE selection page
      debugPrint('🔌 [StructuredTraining] Device disconnected - showing BLE selection');
      _showBLESelectionDialog();
    }
  }

  void _showBLESelectionDialog() {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GlassmorphicDialogWidget(
        barrierDismissible: false,
        icon: GlassmorphicDialogWidget.createIconContainer(
          context,
          Icons.bluetooth_disabled,
          isError: true,
        ),
        title: 'Device Disconnected',
        message: 'Your training device is disconnected. Please reconnect to continue your session.',
        actions: [
          GlassmorphicDialogWidget.createActionRow(
            context,
            [
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  _stopTrainingMode();
                  Navigator.of(context).pop(); // Exit training session
                },
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                  ),
                ),
                child: const Text('Exit Session'),
              ),
              FilledButton(
                onPressed: () async {
                  Navigator.of(context).pop(); // Close dialog
                  // Show device pairing dialog
                  await showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const DevicePairingDialog(),
                  );
                  // After returning from device pairing, check if device is connected
                  _attemptResume();
                },
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                  ),
                ),
                child: const Text('Connect Device'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleDeviceStateChange(DeviceConnectionState? previous, DeviceConnectionState current) {
    final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));

    // Only handle disconnection during active training (not during background pause)
    if (!sessionState.isActive || _pausedRepIndex != null) {
      return;
    }

    final wasConnected = previous?.connectedDevices.isNotEmpty ?? false;
    final isConnected = current.connectedDevices.isNotEmpty;

    // Device disconnected during training
    if (wasConnected && !isConnected) {
      // During rest phase, let timer continue - show dialog when rest ends
      if (sessionState.isInRestPhase) {
        debugPrint('💤 [StructuredTraining] Device disconnected during rest - timer continues, will show dialog when rest ends');
        setState(() {
          _deviceDisconnectedDuringRest = true;
        });
        return;
      }

      debugPrint('🔌 [StructuredTraining] Device disconnected during active training');
      _handleDeviceDisconnection();
    }
    // Device reconnected during rest - clear flag, no action needed
    else if (!wasConnected && isConnected && _deviceDisconnectedDuringRest) {
      debugPrint('✅ [StructuredTraining] Device reconnected during rest - auto-resume when rest ends');
      setState(() {
        _deviceDisconnectedDuringRest = false;
      });
    }
  }

  void _handleDeviceDisconnection() {
    // Cancel all timers immediately
    _animationService.cancelAllTimers();

    // Clear all training state flags to prevent false triggers on resume
    setState(() {
      _isInGracePeriod = false;
      _hasReachedThreshold = false; // CRITICAL: Prevent grace period trigger when BLE reconnects at 0kg
    });

    // Save current state
    final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));
    _pausedRepIndex = sessionState.currentRepIndex;

    if (sessionState.isInRestPhase) {
      _pausedRestTime = sessionState.remainingRestTime;
    }

    // Send BLE stop command (will fail silently if device already disconnected)
    final trainingController = ref.read(trainingModeControllerProvider.notifier);
    trainingController.pauseStructuredTraining();

    // Show reconnection dialog (no overlay needed - dialog handles everything)
    _showBLESelectionDialog();
  }

  void _showCountdownAndResume(String deviceId) {
    if (!mounted) return;

    // FIRST: Clear the paused UI state immediately to show clean screen during countdown
    final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));

    debugPrint('🧹 [StructuredTraining] Clearing paused state before countdown');

    // Reset widget state flags
    setState(() {
      _hasReachedThreshold = false;
      _isInGracePeriod = false;
    });

    // Only reset session state if NOT in rest phase AND we haven't progressed due to rest completion
    if (!sessionState.isInRestPhase) {
      // Check if we progressed during background (e.g., rest completed)
      final progressedDuringBackground = _pausedRepIndex != null &&
                                         sessionState.currentRepIndex != _pausedRepIndex;

      if (progressedDuringBackground) {
        debugPrint('✅ [StructuredTraining] Rep progressed during background (${_pausedRepIndex} -> ${sessionState.currentRepIndex}) - keeping new rep state');
        // Don't reset - we're already on the next rep with correct state
      } else {
        // Normal case - reset current rep to clean PULL state
        debugPrint('🔄 [StructuredTraining] Resetting current rep to PULL state');
        ref
            .read(trainingSessionControllerProvider(widget.profile.id).notifier)
            .resetToStartOfCurrentRep();
      }
    } else {
      debugPrint('⏸️ [StructuredTraining] In rest phase - keeping rest state');
    }

    // BEFORE countdown: Start BLE communication for better responsiveness
    _startBLECommunication(deviceId);

    // THEN: Show countdown dialog
    showResumeCountdown(context, () {
      if (mounted) {
        _completeResume(deviceId);
      }
    });
  }

  Future<void> _startBLECommunication(String deviceId) async {
    debugPrint('📡 [StructuredTraining] Starting BLE communication before countdown');

    try {
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      await trainingController.resumeStructuredTraining(deviceId);
      debugPrint('✅ [StructuredTraining] BLE communication started successfully');
    } catch (e) {
      debugPrint('❌ [StructuredTraining] Failed to start BLE communication: $e');
    }
  }

  void _completeResume(String deviceId) {
    debugPrint('▶️ [StructuredTraining] Completing resume after countdown');

    // If we're in rest phase with remaining time, restart the rest timer
    final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));
    if (sessionState.isInRestPhase && sessionState.remainingRestTime > 0) {
      final remainingTime = sessionState.remainingRestTime;
      debugPrint('⏰ [StructuredTraining] Restarting rest timer with ${remainingTime}s remaining');

      // Show rest gradient background
      Future(() {
        if (mounted) {
          ref.read(restGradientNotifierProvider.notifier).showRestGradient();
        }
      });

      // Restart rest timer with remaining time
      _animationService.startRestTimer(
        duration: remainingTime,
        vsync: this,
        onTimerComplete: () {
          if (_pausedRepIndex == null) {
            _stopRestPhase();
          } else {
            debugPrint('🚫 [RestTimer] Complete callback blocked - session is paused');
          }
        },
        onTimerTick: (tick) {
          if (mounted && _pausedRepIndex == null) {
            final timeLeft = remainingTime - tick;
            debugPrint('⏱️ Rest tick $tick/$remainingTime (remaining: $timeLeft)');
            ref
                .read(trainingSessionControllerProvider(widget.profile.id).notifier)
                .updateRemainingRestTime(timeLeft);

            // Play sound 1 second before rest ends
            if (timeLeft == 1) {
              TrainingSoundService().playRestBetweenSetsCompleteSound();
            }
          }
        },
      );

      _pausedRestTime = null;
    }

    _pausedRepIndex = null;
    _isResuming = false;
    debugPrint('✅ [StructuredTraining] Training resumed successfully');
  }

  void _handleSessionTimeout() {
    debugPrint('⏱️ [StructuredTraining] Session timed out after 10 minutes');

    _backgroundTimer?.cancel();
    _backgroundTimestamp = null;
    _pausedRestTime = null;

    // Stop training mode
    _stopTrainingMode();

    // Show timeout dialog and navigate back
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => GlassmorphicDialogWidget(
          barrierDismissible: false,
          icon: GlassmorphicDialogWidget.createIconContainer(
            context,
            Icons.timer_off,
            isError: true,
          ),
          title: 'Session Timed Out',
          message: 'Your training session was paused for more than 10 minutes and has been ended.',
          actions: [
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Return to previous screen
                },
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                  ),
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _stopTrainingMode() async {
    try {
      await ref.read(trainingModeControllerProvider.notifier).stopTrainingMode();
      debugPrint('🛑 [StructuredTraining] Training mode stopped');
    } catch (e) {
      debugPrint('❌ [StructuredTraining] Error stopping training mode: $e');
    }
  }

  Future<void> _handleBackPress() async {
    // Stop training mode before exiting
    await _stopTrainingMode();

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _handleSkipPress() {
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .triggerSkipRep();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // App going to background - pause training
      _handleAppGoingToBackground();
    } else if (state == AppLifecycleState.resumed) {
      // App returning from background - resume training
      _handleAppReturningFromBackground();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _backgroundTimer?.cancel();
    _animationService.dispose();

    // Stop training mode when disposing
    _stopTrainingMode();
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
