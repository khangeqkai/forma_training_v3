import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/presentation/controllers/training_link_controller.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/training_session_state_entity.dart';
import '../../domain/services/hold_zone_tracker.dart';
import '../../domain/services/training_sound_service.dart';
import '../controllers/training_session_controller.dart';
import '../providers/hold_zone_provider.dart';
import '../providers/rest_gradient_provider.dart';
import '../providers/success_gradient_provider.dart';
import '../services/training_animation_service.dart';
import '../utils/structured_session_skip.dart';
import 'structured_training_session_page.dart';
import 'structured_training_session_recorder.dart';

/// Rep, hold, grace, rest and skip handling of a live structured session.
///
/// Moved out of the page state unchanged; the page state owns the flags and
/// timers declared below as abstract members.
mixin StructuredTrainingRepFlow
    on ConsumerState<StructuredTrainingSessionPage>, TickerProvider {
  // Provided by the page state, which owns the session flags and timers.
  TrainingAnimationService get animationService;
  StructuredRepRecorder get recorder;
  StructuredSkipUndo get skipUndo;
  HoldZoneTracker get holdZoneTracker;
  abstract bool isInGracePeriod;
  abstract bool hasReachedThreshold;
  abstract bool holdTimerStarted;
  abstract bool isProcessingRepComplete;
  abstract int? pausedRepIndex;
  abstract bool isResuming;
  abstract bool deviceDisconnectedDuringRest;
  Future<void> handleTrainingComplete();
  void handleDeviceDisconnection();

  void updateTrainingLogic() {
    // Block training logic during resume to prevent race conditions
    if (isResuming) {
      debugPrint(
          '🚫 [StructuredTraining] Blocked training logic - currently resuming');
      return;
    }

    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;
    // While readings are out of date nothing is decided from them
    final readingsStale = ref.read(trainingLinkControllerProvider).hasProblem;
    if (!readingsStale) updateHoldZone(sessionState, currentValue);

    // Handle skip trigger
    if (sessionState.skipRepTriggered) {
      handleSkip();
      return;
    }

    if (readingsStale) return;

    // Handle rest phase
    if (sessionState.isInRestPhase) {
      return; // Skip all other logic during rest
    }

    // Handle DOWN state - progress when user drops below 2kg
    if (sessionState.isShowingDown &&
        currentValue < 2.0 &&
        !isProcessingRepComplete) {
      debugPrint(
          '📉 [DOWN] User dropped below 2kg (${currentValue.toStringAsFixed(1)}kg) - progressing');
      handleRepComplete(isFailed: sessionState.isFailedDown);
      return;
    }

    // Start HF data collection as soon as user passes 2kg threshold
    if (currentValue >= 2.0 &&
        !holdTimerStarted &&
        !sessionState.isInHoldPhase &&
        !sessionState.isShowingDown) {
      // Set flag immediately to prevent re-triggering
      holdTimerStarted = true;

      // Start data collection immediately at 2kg
      final trainingController =
          ref.read(trainingModeControllerProvider.notifier);
      final currentRep = sessionState.currentRepetition;

      if (currentRep != null && currentRep.type != RepetitionType.rest) {
        // Set hand selection
        if (currentRep.type == RepetitionType.left) {
          trainingController.setSelectedHand(HandSelection.left);
          debugPrint(
              '👈 [StructuredTraining] Set hand to LEFT for rep ${sessionState.currentRepIndex}');
        } else if (currentRep.type == RepetitionType.right) {
          trainingController.setSelectedHand(HandSelection.right);
          debugPrint(
              '👉 [StructuredTraining] Set hand to RIGHT for rep ${sessionState.currentRepIndex}');
        }

        // Start HF data collection at 2kg (before entering target zone)
        trainingController.startRepDataCollection();
        debugPrint(
            '🎬 [StructuredTraining] Started HF data collection at 2kg for rep ${sessionState.currentRepIndex}');
      }
    }

    // Check if in target zone to start hold timer
    final isInTargetZone = isCurrentValueInTargetZone();
    if (currentValue >= 2.0 &&
        isInTargetZone &&
        sessionState.shouldShowInitialPull &&
        !sessionState.isInHoldPhase) {
      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .resetInitialPullFlag();
      startHoldTimerOnly();
    }
    // Start hold timer when entering target zone (normal case)
    else if (currentValue >= 2.0 &&
        isInTargetZone &&
        !sessionState.isInHoldPhase &&
        !sessionState.isShowingDown) {
      startHoldTimerOnly();
    }

    // Handle grace period during hold
    if (sessionState.isInHoldPhase && !sessionState.isShowingDown) {
      if (!isInTargetZone && !isInGracePeriod) {
        startGracePeriod();
      } else if (isInTargetZone && isInGracePeriod) {
        cancelGracePeriod();
      }
    }
  }

  /// Colours the screen by where the force sits against the target zone.
  void updateHoldZone(TrainingSessionStateEntity session, double kg) {
    final rep = session.currentRepetition;
    final zone = rep == null || rep.type == RepetitionType.rest
        ? null
        : recorder.targetZoneFor(rep);
    final shown = holdZoneTracker.update(
        HoldZoneTracker.measure(session, kg, zone), DateTime.now());
    if (ref.read(holdZoneNotifierProvider) != shown) {
      // Not during a build: this also runs from didUpdateWidget.
      Future(() {
        if (mounted) ref.read(holdZoneNotifierProvider.notifier).show(shown);
      });
    }
  }

  bool isCurrentValueInTargetZone() {
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;

    if (currentRep == null || currentRep.type == RepetitionType.rest) {
      return false;
    }

    // An out-of-date reading proves nothing: no hold time is credited
    if (ref.read(trainingLinkControllerProvider).hasProblem) return false;

    final targetZone = recorder.targetZoneFor(currentRep);

    if (targetZone == null) {
      return false;
    }

    // Only check lower bound - user can pull harder than upper bound without penalty
    final isInZone = currentValue >= targetZone.lowerBound;

    return isInZone;
  }

  void startHoldTimerOnly() {
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;

    if (currentRep == null) return;

    // Don't start if already in hold phase
    if (sessionState.isInHoldPhase) return;

    final duration = currentRep.durationSeconds;

    debugPrint('⏱️ [HoldTimer] Starting - duration: ${duration}s');

    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .startHoldPhase(duration);

    animationService.startHoldTimer(
      duration: duration,
      vsync: this,
      onTimerComplete: () {
        if (pausedRepIndex == null) {
          showDownState();
        } else {
          debugPrint(
              '🚫 [HoldTimer] Complete callback blocked - session is paused');
        }
      },
      onTimerTick: (tick) {
        if (mounted && pausedRepIndex == null) {
          final remainingTime = duration - tick;
          debugPrint('⏱️ Tick $tick/$duration (remaining: $remainingTime)');
          ref
              .read(
                  trainingSessionControllerProvider(widget.profile.id).notifier)
              .updateRemainingHoldTime(remainingTime);

          // Check if timer is complete
          if (remainingTime <= 0) {
            showDownState();
          }
        }
      },
      isInTargetZone: isCurrentValueInTargetZone,
    );
  }

  void showDownState() {
    if (!mounted) return;

    debugPrint('✅ [HoldComplete] Timer finished - calling showDownState()');

    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .showDownState(isFailed: false);

    debugPrint('✅ [HoldComplete] DOWN state set - showing green gradient');

    // Show success gradient background (green)
    Future(() {
      if (mounted) {
        ref
            .read(successGradientNotifierProvider.notifier)
            .showSuccessGradient();
      }
    });
  }

  void startGracePeriod() {
    isInGracePeriod = true;
    const gracePeriodSeconds = 3;

    animationService.startGracePeriod(
      () {
        if (mounted && pausedRepIndex == null) {
          // Only handle failed rep if we're NOT paused/backgrounded
          handleFailedRep();
        } else {
          debugPrint('🚫 [GracePeriod] Callback blocked - session is paused');
        }
      },
      this,
      gracePeriodSeconds: gracePeriodSeconds,
    );
  }

  void cancelGracePeriod() {
    isInGracePeriod = false;
    animationService.cancelGracePeriod();
    animationService.resumeAnimation();
  }

  void handleFailedRep() {
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;

    if (currentValue < 2.0) {
      // User already released - save as failed then move to next rep
      debugPrint('⚠️ [FailedRep] User already released - saving as failed');
      handleRepComplete(isFailed: true);
    } else {
      // Still pulling - show failed DOWN state
      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .showDownState(isFailed: true);
    }
  }

  Future<void> handleRepComplete({required bool isFailed}) async {
    // Prevent duplicate calls
    if (isProcessingRepComplete) {
      debugPrint(
          '⚠️ [RepComplete] Already processing - ignoring duplicate call');
      return;
    }
    isProcessingRepComplete = true;

    debugPrint(
        '✅ [RepComplete] User dropped below 2kg - ${isFailed ? "FAILED" : "SUCCESS"}');

    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;

    // ✅ CRITICAL: Skip if rest rep (no database record)
    if (currentRep == null || currentRep.type == RepetitionType.rest) {
      debugPrint('⏭️ [StructuredTraining] Rest rep - no breakdown record');
      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .hideDownState();
      moveToNextRep();
      isProcessingRepComplete = false;
      return;
    }

    final saved = await recorder.saveCompletedRep(
      isFailed: isFailed,
      sessionState: sessionState,
      currentRep: currentRep,
    );

    if (!saved) {
      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .hideDownState();
      moveToNextRep();
      isProcessingRepComplete = false;
      return;
    }

    // Hide DOWN state
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .hideDownState();

    // Hide success gradient when progressing
    Future(() {
      if (mounted) {
        ref
            .read(successGradientNotifierProvider.notifier)
            .hideSuccessGradient();
      }
    });

    // NOW progress to next rep (increments currentRepIndex)
    moveToNextRep();

    // Reset processing flag
    isProcessingRepComplete = false;
  }

  void moveToNextRep() {
    // Reset threshold and hold timer flags for next rep
    setState(() {
      hasReachedThreshold = false;
      holdTimerStarted = false;
    });

    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .completeCurrentRep();

    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));

    if (sessionState.isCompleted) {
      handleTrainingComplete();
      return;
    }

    // Check if next rep is rest
    final nextRep = sessionState.currentRepetition;
    if (nextRep?.type == RepetitionType.rest) {
      startRestPhase();
    }
  }

  void startRestPhase() {
    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;

    if (currentRep == null) {
      debugPrint('❌ [RestPhase] currentRep is null - cannot start rest');
      return;
    }

    final duration = currentRep.durationSeconds;
    debugPrint(
        '💤 [RestPhase] Starting rest phase - duration: ${duration}s, repIndex: ${sessionState.currentRepIndex}');

    if (duration == 0) {
      debugPrint('⏭️ [RestPhase] Duration is 0 - skipping rest');
      moveToNextRep();
      return;
    }

    debugPrint('💤 [RestPhase] Calling startRestPhase on controller');
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .startRestPhase(duration);

    // Show rest gradient background (blue)
    Future(() {
      if (mounted) {
        ref.read(restGradientNotifierProvider.notifier).showRestGradient();
      }
    });

    animationService.startRestTimer(
      duration: duration,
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

  Future<void> stopRestPhase() async {
    if (!mounted) return;

    // ✅ Save rest breakdown record BEFORE stopping rest phase
    await recorder.saveRest();

    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .stopRestPhase();

    // Hide rest gradient when rest phase ends
    Future(() {
      if (mounted) {
        ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
      }
    });

    // Move to next rep FIRST so currentHandType is correct
    moveToNextRep();

    // THEN check if the device is still gone after rest - pause the new rep
    // until it is back (the banner asks to reconnect)
    if (deviceDisconnectedDuringRest) {
      final deviceState = ref.read(deviceControllerProvider);
      final isStillDisconnected = deviceState.connectedDevices.isEmpty;

      setState(() {
        deviceDisconnectedDuringRest = false;
      });

      if (isStillDisconnected) {
        debugPrint(
            '🔌 [StructuredTraining] Rest ended with device disconnected - pausing');
        handleDeviceDisconnection();
        return;
      } else {
        debugPrint(
            '✅ [StructuredTraining] Device reconnected during rest - continuing to next rep');
      }
    }
  }

  Future<void> handleSkip() async {
    // Cancel all timers
    animationService.cancelAllTimers();
    isInGracePeriod = false;

    // Reset skip flag
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .resetSkipFlag();

    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final skippedAt = DateTime.now();
    final skippedIndex = sessionState.currentRepIndex;
    final skippedWasRest = sessionState.isInRestPhase;

    if (sessionState.isInRestPhase) {
      // ✅ Skip rest - save rest breakdown record with 'skipped' status
      await recorder.saveRest();

      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .stopRestPhase();
      moveToNextRep();
    } else {
      // ✅ Check if user actually started pulling (reached 2kg threshold)
      final trainingController =
          ref.read(trainingModeControllerProvider.notifier);
      final maxForce = trainingController.getRepMaxForce();

      // Use 2kg threshold to filter sensor noise (same threshold as HF data collection)
      // If max force >= 2kg, HF collection started - save as failed
      // If max force < 2kg, user never pulled (just sensor noise) - save as skipped
      if (maxForce >= 2.0) {
        // Rep started (user pulled >= 2kg) - save as failed
        debugPrint(
            '⏭️ [Skip] Rep started (maxForce=$maxForce kg) - saving as failed');
        await handleRepComplete(isFailed: true);
      } else {
        // Rep never started (maxForce < 2kg, sensor noise) - save as skipped with 0.0 metrics
        debugPrint(
            '⏭️ [Skip] Rep never started (maxForce=$maxForce kg < 2kg) - saving as skipped');
        await recorder.saveSkippedWorkRep();
        ref
            .read(trainingSessionControllerProvider(widget.profile.id).notifier)
            .hideDownState();
        moveToNextRep();
      }
    }

    offerSkipUndo(skippedIndex, skippedWasRest, skippedAt);
  }

  /// Shows "Rep N skipped / Undo" once a skip has moved the session on.
  void offerSkipUndo(int skippedIndex, bool wasRest, DateTime skippedAt) {
    final after =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    // Nothing to undo when the skip did not advance, or ended the workout.
    if (!mounted ||
        after.isCompleted ||
        after.currentRepIndex == skippedIndex) {
      return;
    }
    final (setIndex, repIndex) =
        StructuredSessionRows.setAndRepIndices(skippedIndex, widget.profile);
    final workRepNumber = after.repetitions
        .take(skippedIndex + 1)
        .where((rep) => rep.type != RepetitionType.rest)
        .length;
    skipUndo.show(
      context,
      SkippedStep(
        repIndex: skippedIndex,
        wasRest: wasRest,
        setIndexDB: setIndex + 1,
        repIndexDB: repIndex + 1,
        workRepNumber: workRepNumber,
        skippedAt: skippedAt,
      ),
    );
  }

  /// Undo: put the session back on the skipped rep or rest, as if untouched.
  void restoreSkippedStep(int repIndex) {
    if (!mounted) return;
    animationService.cancelAllTimers();
    isInGracePeriod = false;
    isProcessingRepComplete = false;
    setState(() {
      hasReachedThreshold = false;
      holdTimerStarted = false;
    });

    final session =
        ref.read(trainingSessionControllerProvider(widget.profile.id).notifier);
    session.stopRestPhase();
    session.hideDownState();
    ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
    ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();

    final trainingController =
        ref.read(trainingModeControllerProvider.notifier);
    trainingController.resetForNextRep();
    trainingController.clearStaleData();

    session.revertToRepIndex(repIndex);
    final restored =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    if (restored.currentRepetition?.type == RepetitionType.rest) {
      startRestPhase();
    }
  }
}
