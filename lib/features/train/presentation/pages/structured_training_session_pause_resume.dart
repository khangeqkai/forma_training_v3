import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../device/domain/entities/device_connection_state.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../../device/domain/services/training_pause_resume_service.dart';
import '../../../device/domain/services/training_resume_failures.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/training_sound_service.dart';
import '../controllers/training_session_controller.dart';
import '../providers/rest_gradient_provider.dart';
import '../services/training_animation_service.dart';
import '../utils/structured_session_skip.dart';
import '../widgets/resume_countdown_dialog.dart';
import '../widgets/session_timed_out_dialog.dart';
import 'structured_training_session_page.dart';

/// How restarting the device stream after a pause ended.
enum StreamRestartOutcome {
  restarted,

  /// Paused longer than structured training allows: the session ends.
  expired,

  /// The stream did not come back: the device must be reconnected.
  failed,
}

/// Backgrounding, device loss, resume countdown and timeout of a live
/// structured session.
///
/// A lost device never blocks the screen: the page shows
/// `TrainingLinkBanner`, the link controller reconnects, and the session
/// resumes here once the device is back. During rest the rest keeps running.
///
/// The page state owns the flags and timers declared below as abstract
/// members.
mixin StructuredTrainingPauseResume
    on ConsumerState<StructuredTrainingSessionPage>, TickerProvider {
  TrainingAnimationService get animationService;
  StructuredSkipUndo get skipUndo;
  abstract Timer? backgroundTimer;
  abstract DateTime? backgroundTimestamp;
  abstract int? pausedRestTime;
  abstract int? pausedRepIndex;
  abstract bool isInGracePeriod;
  abstract bool hasReachedThreshold;
  abstract bool holdTimerStarted;
  abstract bool isResuming;
  abstract bool deviceDisconnectedDuringRest;

  /// The device stream is being restarted before the resume countdown.
  abstract bool isRestartingStream;

  /// The device dropped while a resume was under way, so the stream it
  /// restarted is dead.
  bool _resumeInterrupted = false;
  Future<void> stopRestPhase();
  Future<void> stopTrainingMode();
  Future<void> openSavePage();

  void handleAppGoingToBackground() {
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));

    if (!sessionState.isActive) return;

    // CRITICAL: Cancel all timers IMMEDIATELY to prevent rep progression during pause
    if (pausedRepIndex == null) {
      // Only save rep index on first pause
      debugPrint(
          '📱 [StructuredTraining] App going to background - cancelling timers');
      skipUndo.dismiss();

      // Cancel animation service timers (the REAL timers being used)
      animationService.cancelAllTimers();
      isInGracePeriod = false;

      // Save current rep index AFTER canceling timers
      pausedRepIndex = sessionState.currentRepIndex;
      debugPrint('💾 [StructuredTraining] Saved rep index: $pausedRepIndex');

      // Pause training mode (send BLE stop command)
      final trainingController =
          ref.read(trainingModeControllerProvider.notifier);
      trainingController.pauseStructuredTraining();

      // Save current rest time if in rest phase
      if (sessionState.isInRestPhase) {
        pausedRestTime = sessionState.remainingRestTime;
        debugPrint(
            '💤 [StructuredTraining] Paused during rest - saving remaining time: $pausedRestTime seconds');
      }

      // Record background timestamp (ONLY on first pause)
      backgroundTimestamp = DateTime.now();

      // Start 10 minute timeout timer
      backgroundTimer?.cancel();
      backgroundTimer = Timer(TrainingPauseResumeService.structuredPauseLimit, () {
        if (mounted) {
          handleSessionTimeout();
        }
      });
    } else {
      debugPrint(
          '⏭️ [StructuredTraining] Already paused, rep index: $pausedRepIndex');
    }
  }

  void handleAppReturningFromBackground() {
    if (backgroundTimestamp == null) return;

    final backgroundDuration = DateTime.now().difference(backgroundTimestamp!);
    debugPrint(
        '📱 [StructuredTraining] App resuming after ${backgroundDuration.inSeconds} seconds');

    // Check if session timed out (> 10 min)
    if (backgroundDuration >= TrainingPauseResumeService.structuredPauseLimit) {
      handleSessionTimeout();
      return;
    }

    // Cancel timeout timer
    backgroundTimer?.cancel();

    // Update rest timer if was in rest phase
    if (pausedRestTime != null) {
      final elapsedSeconds = backgroundDuration.inSeconds;
      final newRestTime =
          (pausedRestTime! - elapsedSeconds).clamp(0, double.infinity).toInt();

      debugPrint(
          '⏰ [StructuredTraining] Rest timer updated: $pausedRestTime -> $newRestTime seconds');

      if (newRestTime <= 0) {
        // Rest completed during background - move to next rep
        debugPrint('✅ [StructuredTraining] Rest completed during background');
        pausedRestTime = null;
        stopRestPhase();
      } else {
        // Update remaining rest time
        pausedRestTime = newRestTime;
        ref
            .read(trainingSessionControllerProvider(widget.profile.id).notifier)
            .updateRemainingRestTime(newRestTime);
      }
    }

    // Clear background timestamp
    backgroundTimestamp = null;

    // Check device connection and resume
    attemptResume();
  }

  void attemptResume() {
    if (isResuming) return; // A resume is already on its way

    final deviceState = ref.read(deviceControllerProvider);
    final connectedDevice = deviceState.connectedDevices.firstOrNull;

    if (connectedDevice != null) {
      showCountdownAndResume(connectedDevice.id);
    } else {
      // The banner shows the device is gone; handleDeviceStateChange resumes
      // once it is back.
      debugPrint(
          '🔌 [StructuredTraining] No device - resuming once it is back');
    }
  }

  void handleDeviceStateChange(
      DeviceConnectionState? previous, DeviceConnectionState current) {
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    if (!sessionState.isActive) return;

    final wasConnected = previous?.connectedDevices.isNotEmpty ?? false;
    final isConnected = current.connectedDevices.isNotEmpty;

    if (wasConnected && !isConnected) {
      if (pausedRepIndex != null) {
        // Already paused. Mid-resume, the stream just restarted is gone:
        // the resume must not complete on it.
        if (isResuming) _resumeInterrupted = true;
        return;
      }

      if (sessionState.isInRestPhase) {
        // The rest keeps running; the banner asks to reconnect before it
        // ends. Pausing the stream lets it restart once the device is back.
        debugPrint(
            '💤 [StructuredTraining] Device lost during rest - rest continues');
        setState(() {
          deviceDisconnectedDuringRest = true;
        });
        ref
            .read(trainingModeControllerProvider.notifier)
            .pauseStructuredTraining();
        return;
      }

      debugPrint(
          '🔌 [StructuredTraining] Device lost during active training');
      handleDeviceDisconnection();
    } else if (!wasConnected && isConnected) {
      final deviceId = current.connectedDevices.first.id;
      if (deviceDisconnectedDuringRest && pausedRepIndex == null) {
        restartStreamDuringRest(deviceId);
      } else if (pausedRepIndex != null && backgroundTimestamp == null) {
        // Paused for the lost device (a backgrounded session resumes when
        // the app returns)
        debugPrint('✅ [StructuredTraining] Device back - resuming');
        attemptResume();
      }
    }
  }

  /// The device came back during rest: restart its stream while the rest
  /// runs on, so the next rep starts normally.
  Future<void> restartStreamDuringRest(String deviceId) async {
    final outcome = await startBLECommunication(deviceId);
    if (!mounted) return;
    switch (outcome) {
      case StreamRestartOutcome.restarted:
        // Readings from before the drop must not feed the next rep. The rep
        // start time stays: the rest is still running and its length counts.
        ref.read(trainingModeControllerProvider.notifier).clearStaleData();
        setState(() {
          deviceDisconnectedDuringRest = false;
        });
      case StreamRestartOutcome.expired:
        handleSessionTimeout();
      case StreamRestartOutcome.failed:
        // The device was disconnected again; the banner asks to reconnect.
        break;
    }
  }

  void handleDeviceDisconnection() {
    // Cancel all timers immediately
    animationService.cancelAllTimers();

    // Clear all training state flags to prevent false triggers on resume
    setState(() {
      isInGracePeriod = false;
      hasReachedThreshold =
          false; // CRITICAL: Prevent grace period trigger when BLE reconnects at 0kg
      holdTimerStarted = false;
    });

    // Save current state
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    pausedRepIndex = sessionState.currentRepIndex;

    if (sessionState.isInRestPhase) {
      pausedRestTime = sessionState.remainingRestTime;
    }

    // Send BLE stop command (will fail silently if device already disconnected)
    final trainingController =
        ref.read(trainingModeControllerProvider.notifier);
    trainingController.pauseStructuredTraining();

    // The banner says the device is gone and offers to reconnect; the
    // session resumes once it is back (handleDeviceStateChange).
    setState(() {});
  }

  /// Restart the device stream, then count down and resume. The countdown
  /// only starts once readings are back; while the stream restarts the
  /// banner says so, and a failed restart goes straight to the banner.
  Future<void> showCountdownAndResume(String deviceId) async {
    if (!mounted) return;

    // Reset widget state flags and BLOCK training logic until the countdown
    // completes. DON'T reset repStartTime here - it is reset AFTER the
    // countdown, so duration only counts actual pull time.
    setState(() {
      hasReachedThreshold = false;
      isInGracePeriod = false;
      holdTimerStarted = false;
      isResuming = true;
      isRestartingStream = true;
    });
    _resumeInterrupted = false;

    final outcome = await startBLECommunication(deviceId);
    if (!mounted) return;
    setState(() {
      isRestartingStream = false;
    });

    switch (outcome) {
      case StreamRestartOutcome.restarted:
        showResumeCountdown(context, () {
          if (!mounted) return;
          if (_resumeInterrupted) {
            _restartAfterInterruptedResume();
          } else {
            completeResume(deviceId);
          }
        });
      case StreamRestartOutcome.expired:
        isResuming = false;
        handleSessionTimeout();
      case StreamRestartOutcome.failed:
        // The controller disconnected the device; the banner shows it and
        // the session resumes once it is back.
        isResuming = false;
    }
  }

  /// The device dropped during the countdown: stay paused (pausing the
  /// stream again, so the next resume restarts it) and resume once the
  /// device is back, or now if it already reconnected.
  Future<void> _restartAfterInterruptedResume() async {
    debugPrint(
        '🔌 [StructuredTraining] Device dropped during the countdown - staying paused');
    _resumeInterrupted = false;
    await ref
        .read(trainingModeControllerProvider.notifier)
        .pauseStructuredTraining();
    if (!mounted) return;
    isResuming = false;
    setState(() {});
    if (ref.read(deviceControllerProvider).connectedDevices.isNotEmpty) {
      attemptResume();
    }
  }

  /// Restart the device stream. On [StreamRestartOutcome.failed] the controller
  /// has disconnected the device, unless it was already gone.
  Future<StreamRestartOutcome> startBLECommunication(String deviceId) async {
    debugPrint(
        '📡 [StructuredTraining] Starting BLE communication before countdown');

    try {
      final trainingController =
          ref.read(trainingModeControllerProvider.notifier);
      await trainingController.resumeStructuredTraining(deviceId);
      debugPrint(
          '✅ [StructuredTraining] BLE communication started successfully');
      return StreamRestartOutcome.restarted;
    } on TrainingPauseExpired catch (e) {
      debugPrint('⏰ [StructuredTraining] Not resuming: $e');
      return StreamRestartOutcome.expired;
    } catch (e) {
      debugPrint(
          '❌ [StructuredTraining] Failed to start BLE communication: $e');
      return StreamRestartOutcome.failed;
    }
  }

  void completeResume(String deviceId) {
    debugPrint('▶️ [StructuredTraining] Completing resume after countdown');

    // If we're in rest phase with remaining time, restart the rest timer
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    if (sessionState.isInRestPhase && sessionState.remainingRestTime > 0) {
      final remainingTime = sessionState.remainingRestTime;
      debugPrint(
          '⏰ [StructuredTraining] Restarting rest timer with ${remainingTime}s remaining');

      // Show rest gradient background
      Future(() {
        if (mounted) {
          ref.read(restGradientNotifierProvider.notifier).showRestGradient();
        }
      });

      // Restart rest timer with remaining time
      animationService.startRestTimer(
        duration: remainingTime,
        vsync: this,
        onTimerComplete: () {
          if (pausedRepIndex == null) {
            stopRestPhase();
          } else {
            debugPrint(
                '🚫 [RestTimer] Complete callback blocked - session is paused');
          }
        },
        onTimerTick: (tick) {
          if (mounted && pausedRepIndex == null) {
            final timeLeft = remainingTime - tick;
            debugPrint(
                '⏱️ Rest tick $tick/$remainingTime (remaining: $timeLeft)');
            ref
                .read(trainingSessionControllerProvider(widget.profile.id)
                    .notifier)
                .updateRemainingRestTime(timeLeft);

            // Play sound 1 second before rest ends
            if (timeLeft == 1) {
              TrainingSoundService().playRestBetweenSetsCompleteSound();
            }
          }
        },
      );

      pausedRestTime = null;
    }

    pausedRepIndex = null;

    // CRITICAL: Clear all stale data (rolling average, buffers) AND reset rep start time for fresh start
    // This ensures both duration and time tracking start from 0 after resume (Option A: treat as fresh rep)
    final trainingController =
        ref.read(trainingModeControllerProvider.notifier);
    trainingController.clearStaleData();

    // CRITICAL: ALWAYS reset rep start time after resume (even during rest phase)
    // This ensures work reps after rest don't use stale repStartTime from before rest started
    debugPrint('🔄 [Resume] Resetting rep start time for fresh rep (Option A)');
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .resetToStartOfCurrentRep();

    // CRITICAL: Set hand selection immediately after countdown so user knows which hand to use
    final currentRep = sessionState.currentRepetition;
    if (currentRep != null && currentRep.type != RepetitionType.rest) {
      if (currentRep.type == RepetitionType.left) {
        trainingController.setSelectedHand(HandSelection.left);
        debugPrint(
            '👈 [Resume] Set hand to LEFT for rep ${sessionState.currentRepIndex}');
      } else if (currentRep.type == RepetitionType.right) {
        trainingController.setSelectedHand(HandSelection.right);
        debugPrint(
            '👉 [Resume] Set hand to RIGHT for rep ${sessionState.currentRepIndex}');
      }
    }

    isResuming = false;
    debugPrint('✅ [StructuredTraining] Training resumed successfully');
  }

  void handleSessionTimeout() async {
    debugPrint('⏱️ [StructuredTraining] Session timed out after 10 minutes');

    backgroundTimer?.cancel();
    backgroundTimestamp = null;
    pausedRestTime = null;

    // Stop training mode
    await stopTrainingMode();

    // Show timeout dialog and navigate to save page
    if (mounted) {
      showSessionTimedOutDialog(
        context: context,
        pauseLimit: TrainingPauseResumeService.structuredPauseLimit,
        onContinue: () async {
          if (mounted) await openSavePage();
        },
      );
    }
  }
}
