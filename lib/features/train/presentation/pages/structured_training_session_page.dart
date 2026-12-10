import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/utils/app_background.dart';
import '../../../../core/widgets/browser_leave_guard.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/presentation/controllers/training_link_controller.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/services/hold_zone_tracker.dart';
import '../controllers/training_session_controller.dart';
import '../providers/hold_zone_provider.dart';
import '../services/training_animation_service.dart';
import '../training_session_strings.dart';
import '../utils/structured_session_skip.dart';
import '../utils/training_session_utils.dart';
import '../widgets/end_structured_workout_dialog.dart';
import '../widgets/structured_training_session_content.dart';
import '../widgets/training_link_banner.dart';
import 'structured_training_session_pause_resume.dart';
import 'structured_training_session_recorder.dart';
import 'structured_training_session_rep_flow.dart';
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
    with
        TickerProviderStateMixin,
        WidgetsBindingObserver,
        BrowserLeaveGuard,
        StructuredTrainingRepFlow,
        StructuredTrainingPauseResume {
  @override
  final TrainingAnimationService animationService =
      TrainingAnimationService();

  @override
  Timer? backgroundTimer;
  @override
  bool isInGracePeriod = false;
  @override
  bool hasReachedThreshold = false; // Tracks if force reached 2kg threshold
  @override
  bool holdTimerStarted = false; // Prevents multiple hold timer starts for same rep
  @override
  bool isProcessingRepComplete = false; // Prevents duplicate rep complete calls
  @override
  DateTime? backgroundTimestamp;
  @override
  int? pausedRestTime; // Store remaining rest time when backgrounded
  @override
  int? pausedRepIndex; // Store which rep we were on when paused
  @override
  bool isResuming = false; // Block training logic during resume
  @override
  bool deviceDisconnectedDuringRest = false; // Track if device disconnected during rest
  @override
  bool isRestartingStream = false; // Restarting the stream before a resume

  // Session data collection
  late String sessionTempId; // Temporary ID for grouping reps before save
  @override
  late final StructuredSkipUndo skipUndo;
  @override
  final HoldZoneTracker holdZoneTracker = HoldZoneTracker();

  @override
  StructuredRepRecorder get recorder => StructuredRepRecorder(
        ref: ref,
        profile: widget.profile,
        sessionTempId: sessionTempId,
      );
  bool endDialogOpen = false; // "End workout?" dialog is on screen

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Generate temporary session ID for grouping reps
    sessionTempId = const Uuid().v4();
    debugPrint('🆔 [StructuredTraining] Session temp ID: $sessionTempId');
    skipUndo = StructuredSkipUndo(
      ref: ref,
      profileId: widget.profile.id,
      sessionTempId: sessionTempId,
      onRestore: restoreSkippedStep,
    );

    // Training is already initialized from training_page
    // Just start the session
    WidgetsBinding.instance.addPostFrameCallback((_) {
      startTrainingSession();
    });

    // Listen to training state changes to update logic
    ref.listenManual(trainingModeControllerProvider, (previous, next) {
      if (mounted) {
        updateTrainingLogic();
      }
    });

    // Listen for device disconnection during training
    ref.listenManual(deviceControllerProvider, (previous, next) {
      if (mounted) {
        handleDeviceStateChange(previous, next);
      }
    });

    // Readings out of date: freeze the hold and stop colouring by them
    ref.listenManual(
      trainingLinkControllerProvider.select((link) => link.hasProblem),
      (_, readingsStale) {
        if (!mounted) return;
        if (readingsStale) {
          animationService.pauseForMissingData();
          isInGracePeriod = false;
          ref.read(holdZoneNotifierProvider.notifier).show(HoldZone.none);
        } else {
          animationService.resumeAfterMissingData();
          // The reading that ended the gap is applied right after this
          // notification; decide from it
          Future(() {
            if (mounted) _resumeHoldAfterMissingData();
          });
        }
      },
    );
  }

  /// Readings are back during a hold: drain again if on target. Under
  /// target the rep flow has already started a fresh grace period.
  void _resumeHoldAfterMissingData() {
    final session =
        ref.read(trainingSessionControllerProvider(widget.profile.id));
    if (!session.isInHoldPhase ||
        session.isShowingDown ||
        pausedRepIndex != null ||
        isResuming ||
        isInGracePeriod) {
      return;
    }
    if (isCurrentValueInTargetZone()) {
      animationService.resumeAnimation();
    } else {
      startGracePeriod();
    }
  }

  /// What happens to the session while the device is gone.
  String get _lostDetail =>
      deviceDisconnectedDuringRest && pausedRepIndex == null
          ? TrainingSessionStrings.restContinuesUntilBack
          : TrainingSessionStrings.repRestartsWhenBack;

  void startTrainingSession() {
    // Initialize session controller with profile data
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .initialize(widget.profile);

    // Start training session
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .startTraining();

    // A drop between the tare dialog closing and this first frame was seen
    // by nobody: handleDeviceStateChange ignores an inactive session. Paused
    // here, the session resumes when the device is back.
    if (ref.read(deviceControllerProvider).connectedDevices.isEmpty) {
      debugPrint(
          '🔌 [StructuredTraining] Device lost before the first rep - pausing');
      handleDeviceDisconnection();
    }
  }

  @override
  void didUpdateWidget(StructuredTrainingSessionPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    updateTrainingLogic();
  }

  @override
  Future<void> handleTrainingComplete() async {
    if (!mounted) return;
    if (endDialogOpen) Navigator.of(context).pop(); // close "End workout?"

    // Stop training mode before navigating to save page
    await stopTrainingMode();

    if (mounted) {
      openSavePage();
    }
  }

  @override
  Future<void> openSavePage() => Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => TrainingSessionSavePage(
            profileId: widget.profile.id,
            sessionTempId: sessionTempId,
          ),
        ),
      );

  @override
  Future<void> stopTrainingMode() async {
    // Don't try to use ref if widget is disposed
    if (!mounted) {
      debugPrint('⚠️ [StructuredTraining] Widget disposed - skipping training mode stop');
      return;
    }

    try {
      await ref.read(trainingModeControllerProvider.notifier).stopTrainingMode();
      debugPrint('🛑 [StructuredTraining] Training mode stopped');
    } catch (e) {
      debugPrint('❌ [StructuredTraining] Error stopping training mode: $e');
    }
  }

  /// Back and system back ask first; only "End and review" ends the workout.
  Future<void> confirmEndWorkout() async {
    if (endDialogOpen) return;
    final performed =
        await StructuredSessionRows.countPerformedWorkReps(sessionTempId);
    if (!mounted) return;
    endDialogOpen = true;
    final endWorkout = await EndStructuredWorkoutDialog.show(
      context,
      completedReps: performed,
      totalReps: widget.profile.workRepCount,
    );
    endDialogOpen = false;
    if (endWorkout && mounted) await handleBackPress();
  }

  Future<void> handleBackPress() async {
    skipUndo.dismiss();
    // Save abandoned rep if one was in progress
    await recorder.saveAbandonedRepIfNeeded();

    // Stop training mode before navigating to save page
    await stopTrainingMode();

    if (mounted) {
      // Navigate to save page where user can choose to save or discard
      await openSavePage();
    }
  }
  void handleSkipPress() {
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .triggerSkipRep();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (isAppBackgrounded(state)) {
      // App going to background - pause training
      handleAppGoingToBackground();
    } else if (state == AppLifecycleState.resumed) {
      // App returning from background - resume training
      handleAppReturningFromBackground();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    backgroundTimer?.cancel();
    skipUndo.dismiss();
    animationService.dispose();

    // Don't stop training mode in dispose - it causes "ref after dispose" error
    // Training mode is already stopped by navigation handlers (handleBackPress, handleTrainingComplete)
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chartBottomPadding =
        MobileAlignmentUtils.chartBottomPaddingForBaseline(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await confirmEndWorkout();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final currentValue = trainingState.currentSession?.currentValue;

            // Check if threshold reached and update state (2kg threshold)
            // Block during resume to prevent premature threshold detection
            if (currentValue != null &&
                currentValue >= 2.0 &&
                !hasReachedThreshold &&
                !isResuming) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    hasReachedThreshold = true;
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
                            context, AppSpacing.lg),
                      ),
                      child: StructuredTrainingSessionContent(
                        profile: widget.profile,
                        hasReachedThreshold: hasReachedThreshold,
                        animationService: animationService,
                        chartBottomPadding: chartBottomPadding,
                      ),
                    ),
                  ),
                  TrainingLinkBanner(
                    lostDetail: _lostDetail,
                    isResuming: isRestartingStream,
                  ),
                  // Unified bottom bar with back and skip buttons
                  UnifiedBottomBar.backAndSkip(
                    onBack: confirmEndWorkout,
                    onSkip: handleSkipPress,
                    skipLabel: ref
                            .watch(trainingSessionControllerProvider(
                                widget.profile.id))
                            .isInRestPhase
                        ? TrainingSessionStrings.skipRest
                        : TrainingSessionStrings.skipRep,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
