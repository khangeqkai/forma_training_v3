import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../device/domain/entities/device_connection_state.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/training_sound_service.dart';
import '../controllers/training_session_controller.dart';
import '../providers/rest_gradient_provider.dart';
import '../services/training_animation_service.dart';
import '../utils/structured_session_skip.dart';
import '../widgets/resume_countdown_dialog.dart';
import '../widgets/structured_training_session_dialogs.dart';
import 'structured_training_session_page.dart';

/// Backgrounding, device loss, resume countdown and timeout of a live
/// structured session.
///
/// Moved out of the page state unchanged; the page state owns the flags and
/// timers declared below as abstract members.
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
      backgroundTimer = Timer(const Duration(minutes: 10), () {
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
    if (backgroundDuration.inMinutes >= 10) {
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
    final deviceState = ref.read(deviceControllerProvider);
    final connectedDevice = deviceState.connectedDevices.isNotEmpty
        ? deviceState.connectedDevices.first
        : null;

    if (connectedDevice != null) {
      // Device connected - show countdown then resume training
      showCountdownAndResume(connectedDevice.id);
    } else {
      // Device disconnected - navigate to BLE selection page
      debugPrint(
          '🔌 [StructuredTraining] Device disconnected - showing BLE selection');
      showBLESelectionDialog();
    }
  }

  void showBLESelectionDialog() {
    if (!mounted) return;

    showStructuredDeviceDisconnectedDialog(
      context: context,
      onExitSession: () async {
        await stopTrainingMode();
        // The save page lets the user keep or discard the reps done so far.
        if (mounted) await openSavePage();
      },
      onConnectFinished: attemptResume,
    );
  }

  void handleDeviceStateChange(
      DeviceConnectionState? previous, DeviceConnectionState current) {
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));

    // Only handle disconnection during active training (not during background pause)
    if (!sessionState.isActive || pausedRepIndex != null) {
      return;
    }

    final wasConnected = previous?.connectedDevices.isNotEmpty ?? false;
    final isConnected = current.connectedDevices.isNotEmpty;

    // Device disconnected during training
    if (wasConnected && !isConnected) {
      // During rest phase, let timer continue - show dialog when rest ends
      if (sessionState.isInRestPhase) {
        debugPrint(
            '💤 [StructuredTraining] Device disconnected during rest - timer continues, will show dialog when rest ends');
        setState(() {
          deviceDisconnectedDuringRest = true;
        });
        return;
      }

      debugPrint(
          '🔌 [StructuredTraining] Device disconnected during active training');
      handleDeviceDisconnection();
    }
    // Device reconnected during rest - clear flag, no action needed
    else if (!wasConnected && isConnected && deviceDisconnectedDuringRest) {
      debugPrint(
          '✅ [StructuredTraining] Device reconnected during rest - auto-resume when rest ends');
      setState(() {
        deviceDisconnectedDuringRest = false;
      });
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

    // Show reconnection dialog (no overlay needed - dialog handles everything)
    showBLESelectionDialog();
  }

  void showCountdownAndResume(String deviceId) {
    if (!mounted) return;

    // FIRST: Clear the paused UI state immediately to show clean screen during countdown
    ref.read(trainingSessionControllerProvider(widget.profile.id));

    debugPrint(
        '🧹 [StructuredTraining] Clearing paused state before countdown');

    // Reset widget state flags and BLOCK training logic during countdown
    setState(() {
      hasReachedThreshold = false;
      isInGracePeriod = false;
      holdTimerStarted = false;
      isResuming = true; // Block training logic until countdown completes
    });

    // DON'T reset repStartTime here - it will be reset AFTER countdown completes
    // This ensures duration only counts actual pull time, not countdown time

    // BEFORE countdown: Start BLE communication for better responsiveness
    startBLECommunication(deviceId);

    // THEN: Show countdown dialog
    showResumeCountdown(context, () {
      if (mounted) {
        completeResume(deviceId);
      }
    });
  }

  Future<void> startBLECommunication(String deviceId) async {
    debugPrint(
        '📡 [StructuredTraining] Starting BLE communication before countdown');

    try {
      final trainingController =
          ref.read(trainingModeControllerProvider.notifier);
      await trainingController.resumeStructuredTraining(deviceId);
      debugPrint(
          '✅ [StructuredTraining] BLE communication started successfully');
    } catch (e) {
      debugPrint(
          '❌ [StructuredTraining] Failed to start BLE communication: $e');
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
      showStructuredSessionTimeoutDialog(
        context: context,
        onContinue: () async {
          if (mounted) await openSavePage();
        },
      );
    }
  }
}
