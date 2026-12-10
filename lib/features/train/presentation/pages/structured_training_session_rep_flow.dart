import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../device/domain/entities/training_device_choice.dart';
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
import '../training_session_strings.dart';
import '../utils/rep_outcome.dart';
import '../utils/structured_session_skip.dart';
import 'structured_training_session_action_gate.dart';
import 'structured_training_session_page.dart';
import 'structured_training_session_recorder.dart';

/// Rep, hold, grace, rest and skip handling of a live structured session.
///
/// The page state owns the flags and timers declared below as abstract
/// members. Rep complete, rest end and skip go through
/// [StructuredSessionActionGate.runStepAction], so only one runs at a time.
mixin StructuredTrainingRepFlow
    on
        ConsumerState<StructuredTrainingSessionPage>,
        TickerProvider,
        StructuredSessionActionGate {
  // Provided by the page state, which owns the session flags and timers.
  TrainingAnimationService get animationService;
  StructuredRepRecorder get recorder;
  StructuredSkipUndo get skipUndo;
  HoldZoneTracker get holdZoneTracker;
  abstract bool isInGracePeriod;
  abstract bool hasReachedThreshold;
  abstract bool holdTimerStarted;
  abstract int? pausedRepIndex;
  abstract bool isResuming;
  abstract bool deviceDisconnectedDuringRest;
  Future<void> handleTrainingComplete();
  void handleDeviceDisconnection();
  Future<void> handleSkip(); // StructuredTrainingSkipFlow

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

    if (readingsStale) return;

    // A step (rep complete, rest end, skip) is deciding this rep: readings
    // arriving meanwhile must not arm timers or finish it a second time.
    if (stepActionRunning || sessionEnding) return;

    // Handle rest phase
    if (sessionState.isInRestPhase) {
      return; // Skip all other logic during rest
    }

    // Handle DOWN state - progress when user drops below 2kg
    if (sessionState.isShowingDown && currentValue < 2.0) {
      debugPrint(
          '📉 [DOWN] User dropped below 2kg (${currentValue.toStringAsFixed(1)}kg) - progressing');
      handleRepEnd(RepEnd.released);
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
        if (mounted && pausedRepIndex == null && !sessionEnding) {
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
      // Another step running now (a skip) takes the rep on; if that step
      // didn't, the grace period runs again so the rep is never left open
      if (!handleRepEnd(RepEnd.graceExpired) && !sessionEnding) {
        startGracePeriod();
      }
    } else {
      // Still pulling - the rep failed for good: stop the hold countdown so
      // coming back into the zone cannot turn it into a success
      animationService.cancelHoldTimer();
      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .showDownState(isFailed: true);
    }
  }

  /// The rep is over: save it and move on (a step action). Returns whether
  /// it ran.
  bool handleRepEnd(RepEnd end) => runStepAction(() => finishRep(end));

  /// Stops everything that belongs to the rep in progress: grace, hold and
  /// animation timers and the page flags set by them. Every rep or rest
  /// transition goes through it ([moveToNextRep]).
  void cancelRepTimers() {
    animationService.cancelAllTimers();
    isInGracePeriod = false;
    holdTimerStarted = false;
    hasReachedThreshold = false;
  }

  /// The one way a work rep ends (release, grace expiry, skip): cancels the
  /// rep's timers, picks the outcome from the rep's own state, saves it and
  /// moves on. Only from inside a step action.
  Future<void> finishRep(RepEnd end) async {
    cancelRepTimers();

    final sessionState =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;
    final sessionNotifier =
        ref.read(trainingSessionControllerProvider(widget.profile.id).notifier);

    // ✅ CRITICAL: Skip if rest rep (no database record)
    if (currentRep == null || currentRep.type == RepetitionType.rest) {
      debugPrint('⏭️ [StructuredTraining] Rest rep - no breakdown record');
      sessionNotifier.hideDownState();
      moveToNextRep();
      return;
    }

    final outcome = decideRepOutcome(
      session: sessionState,
      maxForceKg:
          ref.read(trainingModeControllerProvider.notifier).getRepMaxForce(),
      end: end,
    );
    debugPrint('✅ [RepFinish] $end -> $outcome');

    try {
      switch (outcome) {
        case RepOutcome.success:
        case RepOutcome.failed:
          await recorder.saveCompletedRep(
            outcome: outcome,
            sessionState: sessionState,
            currentRep: currentRep,
          );
        case RepOutcome.skipped:
          await recorder.saveSkippedWorkRep();
        case RepOutcome.abandoned:
        case RepOutcome.notRecorded:
          throw StateError('A rep that ends by $end cannot be $outcome');
      }
    } catch (e) {
      reportSaveFailure(e);
    }
    if (!mounted) return;

    sessionNotifier.hideDownState();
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
  }

  /// Runs one save of a session row. A failure doesn't stop the workout: the
  /// user is told that part was not saved.
  Future<void> saveOrReport(Future<void> Function() save) async {
    try {
      await save();
    } catch (e) {
      reportSaveFailure(e);
    }
  }

  void reportSaveFailure(Object error) {
    debugPrint('❌ [StructuredTraining] Save failed: $error');
    if (mounted) {
      SnackBarService.showError(
          context, TrainingSessionStrings.rowNotSaved(error));
    }
  }

  void moveToNextRep() {
    // Nothing of the rep that ended may reach the next one
    setState(cancelRepTimers);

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

  /// The rest is over (a step action).
  void stopRestPhase() => runStepAction(endRest);

  /// The one way a rest ends: its timer ran out, or the user skipped it.
  /// Only from inside a step action.
  Future<void> endRest() async {
    if (!mounted) return;
    cancelRepTimers();

    // ✅ Save rest breakdown record BEFORE stopping rest phase
    await saveOrReport(recorder.saveRest);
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

    // Move to next rep FIRST so currentHandType is correct
    moveToNextRep();

    // THEN check if the device is still gone after rest - pause the new rep
    // until it is back (the banner asks to reconnect)
    if (deviceDisconnectedDuringRest) {
      // The session's own device, not any connected device
      final deviceId =
          ref.read(trainingLinkControllerProvider.notifier).sessionDeviceId;
      final isStillDisconnected = deviceId == null ||
          !ref.read(deviceControllerProvider).isConnected(deviceId);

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
}
