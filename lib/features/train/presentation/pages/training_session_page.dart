import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/utils/app_background.dart';
import '../../../../core/widgets/browser_leave_guard.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/domain/entities/device_connection_state.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../../device/domain/services/training_pause_resume_service.dart';
import '../../../device/domain/services/training_pull_check.dart';
import '../../../device/domain/services/training_resume_failures.dart';
import '../../../../core/services/snackbar_service.dart';
import '../training_session_strings.dart';
import '../widgets/training_session_mode_content.dart';
import '../widgets/end_max_pull_session_dialog.dart';
import '../widgets/session_timed_out_dialog.dart';
import '../widgets/training_link_banner.dart';
import '../utils/training_session_utils.dart';
import 'max_pull_session_save_page.dart';
import '../../domain/entities/training_common_enums.dart';
import '../../../device/domain/entities/training_device_choice.dart';
import '../../../device/presentation/controllers/training_link_controller.dart';

class TrainingSessionPage extends ConsumerStatefulWidget {
  final String trainingType;
  final bool returnToTrainings;
  final String? preferredDeviceId;
  final TargetHands? targetHands;

  const TrainingSessionPage({
    super.key,
    required this.trainingType,
    this.returnToTrainings = false,
    this.preferredDeviceId,
    this.targetHands,
  });

  @override
  ConsumerState<TrainingSessionPage> createState() =>
      _TrainingSessionPageState();
}

class _TrainingSessionPageState extends ConsumerState<TrainingSessionPage>
    with WidgetsBindingObserver, BrowserLeaveGuard {
  bool _trainingStarted = false;
  bool _hasReachedThreshold = false; // For both max_pull and playground
  bool _isInitializing = true; // Prevent display flicker during initialization
  bool _startFailed = false; // Start failed; show error instead of chart
  String? _startError; // Why, when it is known before trying the device
  bool _isBackgrounded = false; // Set between going to background and resuming
  bool _restartOnReconnect = false; // Playground stopped because the device was lost
  bool _isResumingMaxPull = false; // A max pull resume is under way
  bool _isEndingExpired = false; // The expired max pull is being ended
  bool _isLeaving = false; // A back press is being handled
  // Held for dispose, where `ref` can no longer be used
  late final TrainingLinkController _link;
  late final TrainingModeController _training;

  @override
  void initState() {
    super.initState();
    _link = ref.read(trainingLinkControllerProvider.notifier);
    _training = ref.read(trainingModeControllerProvider.notifier);

    // Add app lifecycle observer to detect when app resumes
    WidgetsBinding.instance.addObserver(this);

    // A session awaiting save only exists while its save page is open, so
    // opening this page always starts a new session.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startTrainingImmediately();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Every way out ends here: this page acquired the device link (a
    // playground stopped for a lost device keeps it), so it lets go of it
    // unless a session is still running. Later, as a provider can't change
    // while the tree is being torn down.
    Future.microtask(() {
      if (!_training.isRunning) _link.release();
    });
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (isAppBackgrounded(state)) {
      // App going to background - handle based on training type
      _isBackgrounded = true;
      _handleAppGoingToBackground();
    } else if (state == AppLifecycleState.resumed && _isBackgrounded) {
      // App returning from background - handle based on training type and pause state.
      // A browser also reports `resumed` when the window merely regains
      // focus; that is not a return from the background.
      _isBackgrounded = false;
      _handleAppReturningFromBackground();
    }
  }

  /// Handle app going to background - different behavior per training type
  void _handleAppGoingToBackground() {
    if (!_trainingStarted) return;

    final trainingController = ref.read(trainingModeControllerProvider.notifier);
    
    if (widget.trainingType == 'max_pull') {
      // Max pull: Pause training for potential resume
      debugPrint('📱 [TrainingSessionPage] Max pull going to background - pausing training');
      trainingController.pauseMaxPullTraining();
    }
    // Other training types: no special handling needed
  }

  /// Handle app returning from background: a paused max pull resumes, or
  /// ends if it was away too long. Other modes keep running untouched.
  void _handleAppReturningFromBackground() {
    if (widget.trainingType == 'max_pull' && _isMaxPullPaused()) {
      debugPrint('📱 [TrainingSessionPage] Max pull resuming from background');
      _handleMaxPullBackgroundResume();
    }
  }

  /// The max pull is paused, or its pause is still being sent to the
  /// device (the resume waits for it).
  bool _isMaxPullPaused() =>
      ref.read(trainingModeControllerProvider).isBackgroundPaused ||
      ref.read(trainingModeControllerProvider.notifier).isPausing;

  /// Handle max pull resume from background
  void _handleMaxPullBackgroundResume() async {
    final trainingController = ref.read(trainingModeControllerProvider.notifier);

    // Away too long: end the session and offer to save what was recorded
    if (trainingController.isBackgroundDurationTooLong()) {
      debugPrint('⏰ [TrainingSessionPage] Background duration too long - ending session');
      await _endExpiredMaxPull();
      return;
    }

    // Resume on the session's own device, never on another one connected
    final deviceId = _sessionDeviceId;
    if (deviceId == null ||
        !ref.read(deviceControllerProvider).isConnected(deviceId)) {
      // The banner shows the device is gone; the session resumes once it is
      // back (_handleDeviceStateChange)
      debugPrint('📱 [TrainingSessionPage] Session device not connected - resuming once it is back');
      return;
    }

    await _resumeMaxPull(deviceId);
  }

  /// Resume a paused max pull on [deviceId]. Paused too long, the session
  /// ends; otherwise a failed resume leaves it paused (the controller has
  /// disconnected a device whose stream did not restart, and the banner
  /// shows it), and it resumes once the device is back.
  ///
  /// One resume at a time: the app returning and the device coming back can
  /// both ask for one.
  Future<void> _resumeMaxPull(String deviceId) async {
    if (_isResumingMaxPull) return;
    _isResumingMaxPull = true;
    try {
      await ref
          .read(trainingModeControllerProvider.notifier)
          .resumeMaxPullTraining(deviceId);
      debugPrint('▶️ [TrainingSessionPage] Max pull training resumed');
    } on TrainingPauseExpired catch (e) {
      debugPrint('⏰ [TrainingSessionPage] Not resuming: $e');
      await _endExpiredMaxPull();
    } catch (e) {
      debugPrint('❌ [TrainingSessionPage] Failed to resume training: $e');
    } finally {
      _isResumingMaxPull = false;
    }
  }

  /// End a max pull paused too long to resume. With something recorded the
  /// user is told why first, then lands on the save page.
  Future<void> _endExpiredMaxPull() async {
    if (_isEndingExpired) return;
    _isEndingExpired = true;
    final hasSession =
        ref.read(trainingModeControllerProvider).currentSession != null;
    if (!hasSession || !mounted) {
      await _endExpiredSessionNow();
      return;
    }
    showSessionTimedOutDialog(
      context: context,
      pauseLimit: TrainingPauseResumeService.maxPullPauseLimit,
      onContinue: _endExpiredSessionNow,
    );
  }

  /// A failed end leaves the session on screen; a later expiry may try again.
  Future<void> _endExpiredSessionNow() async {
    try {
      await _endMaxPullSession();
    } finally {
      _isEndingExpired = false;
    }
  }

  /// React to the device dropping or coming back during a session.
  ///
  /// A device counts as lost when it disconnects or sends no data (the
  /// training controller then disconnects it). The link controller
  /// reconnects it and the banner keeps the user informed. A max pull pauses
  /// and resumes on reconnect; a playground, which has nothing to resume,
  /// stops and starts again on reconnect.
  void _handleDeviceStateChange(
      DeviceConnectionState? previous, DeviceConnectionState current) {
    final trainingState = ref.read(trainingModeControllerProvider);
    // Only the session's own device counts: another device connecting or
    // dropping changes nothing for this session
    final deviceId = _sessionDeviceId;
    if (deviceId == null) return;
    final wasConnected = previous?.isConnected(deviceId) ?? false;
    final isConnected = current.isConnected(deviceId);
    final deviceLost = wasConnected && !isConnected;
    final deviceBack = isConnected && !wasConnected;

    if (widget.trainingType == 'max_pull') {
      if (deviceLost &&
          trainingState.isTrainingActive &&
          !trainingState.isBackgroundPaused) {
        debugPrint('🔌 [TrainingSessionPage] Device lost during max_pull - pausing');
        _pauseForLostDevice();
      } else if (deviceBack && _isMaxPullPaused() && !_isBackgrounded) {
        // While the app is in the background it resumes on return
        // (_handleMaxPullBackgroundResume), not here
        debugPrint('📱 [TrainingSessionPage] Device connected during max_pull pause - attempting resume');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _resumeMaxPull(deviceId);
        });
      }
    } else if (widget.trainingType == 'playground') {
      if (deviceLost && _trainingStarted) {
        debugPrint('🔌 [TrainingSessionPage] Device lost during playground - stopping');
        _restartOnReconnect = true;
        // Keep the device in the session's care so it is reconnected
        _stopTrainingMode(releaseDevice: false);
      } else if (deviceBack && _restartOnReconnect) {
        debugPrint('📱 [TrainingSessionPage] Device back - restarting playground');
        _restartOnReconnect = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _retryStart();
        });
      }
    }
  }

  /// Pause the max pull; it resumes once the device is back (see
  /// [_handleDeviceStateChange], which also sees a pause still under way).
  Future<void> _pauseForLostDevice() async {
    await ref.read(trainingModeControllerProvider.notifier).pauseMaxPullTraining();
  }


  /// Stop the max pull and open its save page, or leave if nothing was
  /// pulled (the session is only created once the user pulls).
  Future<void> _endMaxPullSession() async {
    if (_hasRunningStart) await _stopTrainingMode();
    if (!mounted) return;

    final hasSession =
        ref.read(trainingModeControllerProvider).unsavedSession != null;
    if (hasSession) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => MaxPullSessionSavePage(
            returnToTrainings: widget.returnToTrainings,
            preferredDeviceId: widget.preferredDeviceId,
          ),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  /// Handle tare calibration request from training display tap
  void _handleTareCalibration() {
    try {
      ref.read(trainingModeControllerProvider.notifier).performTareCalibration();
    } on StateError catch (e) {
      SnackBarService.showWarning(context, TrainingSessionStrings.tareFailed(e.message));
    }
  }

  void _setMaxPullHandSelection(TargetHands targetHands) {
    final trainingController = ref.read(trainingModeControllerProvider.notifier);

    switch (targetHands) {
      case TargetHands.left:
        trainingController.selectHand(HandSelection.left);
        break;
      case TargetHands.right:
        trainingController.selectHand(HandSelection.right);
        break;
      case TargetHands.both:
        trainingController.selectHand(HandSelection.right); // Default to right for both
        break;
    }
  }

  void _startTrainingImmediately() {
    // Delay provider modification to avoid widget tree building conflict
    Future(() async {
      if (mounted) {
        // Set hand selection first, then start training
        if (widget.trainingType == 'max_pull') {
          // Hand selection updates the state synchronously, before the start
          if (widget.targetHands != null) {
            _setMaxPullHandSelection(widget.targetHands!);
          } else {
            ref.read(trainingModeControllerProvider.notifier).selectHand(HandSelection.right);
          }
          await _startTrainingMode();
        } else {
          // Start training for other modes
          await _startTrainingMode();
        }

        // Mark initialization complete to stop showing loading state
        if (mounted) {
          setState(() {
            _isInitializing = false;
          });
        }
      }
    });
  }

  /// The device this session streams from, held from its start until it
  /// ends; null before a start.
  String? get _sessionDeviceId =>
      ref.read(trainingLinkControllerProvider.notifier).sessionDeviceId;

  Future<void> _startTrainingMode() async {
    _startFailed = true; // cleared only once the start succeeds
    _startError = null;
    // A playground restarting after a drop keeps its own device; a new
    // session needs exactly one connected device
    final String? deviceId;
    try {
      deviceId = _sessionDeviceId ??
          ref.read(deviceControllerProvider).trainingDevice?.id;
    } on SeveralDevicesConnected catch (e) {
      _startError = e.message;
      return;
    }

    if (deviceId != null) {
      try {
        final trainingController =
            ref.read(trainingModeControllerProvider.notifier);
        await trainingController.initializeWithDevice(deviceId);
        await trainingController.startTrainingMode(deviceId, trainingType: widget.trainingType);
        if (!mounted) {
          // The page left while the device was starting: stop it again
          await trainingController.stopTrainingMode(force: true);
          return;
        }
        _trainingStarted = true;
        _startFailed = false;
      } catch (e) {
        debugPrint('Failed to start ${widget.trainingType}: $e');
      }
    } else {
      _startError = TrainingSessionStrings.noDeviceConnected;
    }
  }

  void _retryStart() {
    setState(() {
      _startFailed = false;
      _isInitializing = true;
    });
    _startTrainingImmediately();
  }

  Future<void> _stopTrainingMode({bool releaseDevice = true}) async {
    if (!mounted) return;
    
    try {
      // Always try to stop, even if state says it's not active
      final trainingController =
          ref.read(trainingModeControllerProvider.notifier);
      await trainingController.stopTrainingMode(
          force: true, releaseDevice: releaseDevice);
      _trainingStarted = false;
    } catch (e) {
      // The user is leaving; nothing to act on, but keep the trace.
      debugPrint('Failed to stop training: $e');
    }
  }


  /// The device is streaming or still being started. Read from the
  /// controller: [_trainingStarted] is set only once the start returns, so
  /// Back during a start would otherwise leave the device streaming.
  bool get _hasRunningStart {
    final training = ref.read(trainingModeControllerProvider);
    return _trainingStarted || training.isStarting || training.isTrainingActive;
  }

  /// Check if force is over 5kg (actively pulling). The last reading is
  /// stale once the session is paused or its device link has a problem, so
  /// then nobody is known to be pulling and the user may leave.
  bool _isForceHigh() => isPulling(
        ref.read(trainingModeControllerProvider),
        linkHasProblem: ref.read(trainingLinkControllerProvider).hasProblem,
      );

  /// One back press at a time: a second tap while the stop is awaited would
  /// pop the page below, or stack a second end dialog.
  Future<void> _handleBackNavigation() async {
    if (_isLeaving) return;
    _isLeaving = true;
    try {
      await _leave();
    } finally {
      _isLeaving = false;
    }
  }

  Future<void> _leave() async {
    // Nothing was started, so there is no session to end or save.
    if (_startFailed && !_isInitializing) {
      // A failed restart may still hold the device from the first run
      if (!_training.isRunning) _link.release();
      Navigator.of(context).pop();
      return;
    }
    // For max_pull training, show confirmation dialog first
    if (widget.trainingType == 'max_pull') {
      if (mounted) {
        final shouldEnd = await showDialog<bool>(
          context: context,
          builder: (context) => const EndMaxPullSessionDialog(),
        );

        if (shouldEnd == true) await _endMaxPullSession();
        // If user selected No or dismissed dialog, do nothing (stay in session)
      }
    } else {
      // Stop training mode completely for other training types. A playground
      // stopped for a lost device still holds the device: release it too.
      if (_hasRunningStart || _restartOnReconnect) {
        _restartOnReconnect = false;
        await _stopTrainingMode();
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final chartBottomPadding =
        MobileAlignmentUtils.chartBottomPaddingForBaseline(context);

    // Device dropped or came back during the session
    ref.listen<DeviceConnectionState>(
        deviceControllerProvider, _handleDeviceStateChange);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _handleBackNavigation();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final currentValue = trainingState.currentSession?.currentValue;
            // Back depends on the link: rebuild when it gains or loses a problem
            ref.watch(trainingLinkControllerProvider
                .select((link) => link.hasProblem));
            
            // Check if threshold reached and update state (for max_pull and playground)
            if (currentValue != null && currentValue >= 0.5 && !_hasReachedThreshold &&
                (widget.trainingType == 'max_pull' || widget.trainingType == 'playground')) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _hasReachedThreshold = true;
                  });
                }
              });
            }
            
            return AnimatedContainer(
              duration: const Duration(milliseconds: 500), // Smooth transition
              curve: Curves.easeInOut,
              decoration: TrainingSessionUtils.getBackgroundDecoration(
                context, 
                widget.trainingType,
                ref: ref,
              ),
              child: Stack(
                children: [
                  // Red overlay that fades out for max_pull and playground
                  if (widget.trainingType == 'max_pull' || widget.trainingType == 'playground')
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeInOut,
                      opacity: _hasReachedThreshold ? 0.0 : 1.0,
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: AppColors.playgroundEnd, // FF5449 overlay
                      ),
                    ),
                  // Main content
                  SafeArea(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.lg),
                      ),
                      child: TrainingSessionModeContent(
                        trainingType: widget.trainingType,
                        isInitializing: _isInitializing,
                        startFailed: _startFailed,
                        startError: _startError,
                        hasReachedThreshold: _hasReachedThreshold,
                        chartBottomPadding: chartBottomPadding,
                        onTare: _handleTareCalibration,
                        onRetry: _retryStart,
                        onBack: _handleBackNavigation,
                      ),
                    ),
                  ),
                  // Loading overlay when training is starting
                  if (trainingState.isStarting)
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Theme.of(context)
                          .colorScheme
                          .scrim
                          .withValues(alpha: AppOpacity.x70),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            AppSizedBox.heightMd,
                            Text(
                              TrainingSessionStrings.initializingTraining,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  TrainingLinkBanner(lostDetail: switch (widget.trainingType) {
                    'max_pull' => TrainingSessionStrings.maxPullPausedUntilBack,
                    'playground' => TrainingSessionStrings.playgroundRestartsWhenBack,
                    _ => null,
                  }),
                  // Unified bottom bar with back and skip buttons
                  UnifiedBottomBar.backOnly(
                      onPressed: _isForceHigh() ? null : _handleBackNavigation,
                      iconColor: TrainingSessionUtils.getBackButtonIconColor(context, widget.trainingType),
                    ),
                ],
              ),
            );
          }
        ),
      ),
    );
  }
}
