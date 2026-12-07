import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/temporal_blob_storage_service.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/utils/app_background.dart';
import '../../../../core/widgets/browser_leave_guard.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../device/domain/entities/device_connection_state.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/structured_training_target_service.dart';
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
import '../services/training_animation_service.dart';
import '../utils/training_session_utils.dart';
import 'training_session_save_page.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../../../profile/presentation/widgets/glassmorphic_dialog_widget.dart';
import '../../../../powersync.dart';
import '../../../../models/schema.dart';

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
    with TickerProviderStateMixin, WidgetsBindingObserver, BrowserLeaveGuard {
  final StructuredTrainingTargetService _targetService =
      StructuredTrainingTargetService();
  final TrainingAnimationService _animationService =
      TrainingAnimationService();

  Timer? _backgroundTimer;
  bool _isInGracePeriod = false;
  bool _hasReachedThreshold = false; // Tracks if force reached 2kg threshold
  bool _holdTimerStarted = false; // Prevents multiple hold timer starts for same rep
  bool _isProcessingRepComplete = false; // Prevents duplicate rep complete calls
  DateTime? _backgroundTimestamp;
  int? _pausedRestTime; // Store remaining rest time when backgrounded
  int? _pausedRepIndex; // Store which rep we were on when paused
  bool _isResuming = false; // Block training logic during resume
  bool _deviceDisconnectedDuringRest = false; // Track if device disconnected during rest

  // Session data collection
  late String _sessionTempId; // Temporary ID for grouping reps before save

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Generate temporary session ID for grouping reps
    _sessionTempId = const Uuid().v4();
    debugPrint('🆔 [StructuredTraining] Session temp ID: $_sessionTempId');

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
    if (sessionState.isShowingDown && currentValue < 2.0 && !_isProcessingRepComplete) {
      debugPrint('📉 [DOWN] User dropped below 2kg (${currentValue.toStringAsFixed(1)}kg) - progressing');
      _handleRepComplete(isFailed: sessionState.isFailedDown);
      return;
    }

    // Start HF data collection as soon as user passes 2kg threshold
    if (currentValue >= 2.0 && !_holdTimerStarted && !sessionState.isInHoldPhase && !sessionState.isShowingDown) {
      // Set flag immediately to prevent re-triggering
      _holdTimerStarted = true;

      // Start data collection immediately at 2kg
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      final currentRep = sessionState.currentRepetition;

      if (currentRep != null && currentRep.type != RepetitionType.rest) {
        // Set hand selection
        if (currentRep.type == RepetitionType.left) {
          trainingController.setSelectedHand(HandSelection.left);
          debugPrint('👈 [StructuredTraining] Set hand to LEFT for rep ${sessionState.currentRepIndex}');
        } else if (currentRep.type == RepetitionType.right) {
          trainingController.setSelectedHand(HandSelection.right);
          debugPrint('👉 [StructuredTraining] Set hand to RIGHT for rep ${sessionState.currentRepIndex}');
        }

        // Start HF data collection at 2kg (before entering target zone)
        trainingController.startRepDataCollection();
        debugPrint('🎬 [StructuredTraining] Started HF data collection at 2kg for rep ${sessionState.currentRepIndex}');
      }
    }

    // Check if in target zone to start hold timer
    final isInTargetZone = _isCurrentValueInTargetZone();
    if (currentValue >= 2.0 &&
        isInTargetZone &&
        sessionState.shouldShowInitialPull &&
        !sessionState.isInHoldPhase) {
      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .resetInitialPullFlag();
      _startHoldTimerOnly();
    }
    // Start hold timer when entering target zone (normal case)
    else if (currentValue >= 2.0 &&
        isInTargetZone &&
        !sessionState.isInHoldPhase &&
        !sessionState.isShowingDown) {
      _startHoldTimerOnly();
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

      // NO-FALLBACK: never substitute a fabricated default max pull. The entry
      // gate (training_page.dart) already blocks the no-data case with an
      // explicit "Max Pull Required" dialog. On a transient fetch error or
      // while loading, leave stats null → no target zone (handled below)
      // instead of training against a fake 40 kg target.
      maxPullStats = maxPullStatsAsync.when(
        data: (stats) => stats,
        loading: () => null,
        error: (_, __) => null,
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

  void _startHoldTimerOnly() {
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
      // User already released - save as failed then move to next rep
      debugPrint('⚠️ [FailedRep] User already released - saving as failed');
      _handleRepComplete(isFailed: true);
    } else {
      // Still pulling - show failed DOWN state
      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .showDownState(isFailed: true);
    }
  }

  Future<void> _handleRepComplete({required bool isFailed}) async {
    // Prevent duplicate calls
    if (_isProcessingRepComplete) {
      debugPrint('⚠️ [RepComplete] Already processing - ignoring duplicate call');
      return;
    }
    _isProcessingRepComplete = true;

    debugPrint('✅ [RepComplete] User dropped below 2kg - ${isFailed ? "FAILED" : "SUCCESS"}');

    final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;

    // ✅ CRITICAL: Skip if rest rep (no database record)
    if (currentRep == null || currentRep.type == RepetitionType.rest) {
      debugPrint('⏭️ [StructuredTraining] Rest rep - no breakdown record');
      ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
         .hideDownState();
      _moveToNextRep();
      _isProcessingRepComplete = false;
      return;
    }

    // ✅ CRITICAL: Calculate set/rep indices BEFORE incrementing currentRepIndex
    final (setIndex, repIndex) = _calculateSetAndRepIndices(
      sessionState.currentRepIndex,
      widget.profile,
    );

    // Convert to 1-based indexing for database (user-friendly)
    final setIndexDB = setIndex + 1;
    final repIndexDB = repIndex + 1;

    debugPrint('✅ [RepComplete] Saving breakdown: set=$setIndexDB, rep=$repIndexDB, outcome=${isFailed ? "failed" : "success"}');

    // ✅ CRITICAL: Stop HF data collection and get metrics BEFORE getting compressed blob
    final trainingController = ref.read(trainingModeControllerProvider.notifier);

    // Calculate force metrics from HF data BEFORE stopping collection (which clears the buffer)
    final maxForce = trainingController.getRepMaxForce();
    final avgForce = trainingController.getRepAvgForce();

    // Calculate target zone for time above lower bound
    // Get max pull statistics if needed for percentage-based modes
    MaxPullStatistics? maxPullStats;
    if (widget.profile.targetPowerMode == TargetPowerMode.percentMaxPull ||
        widget.profile.targetPowerMode == TargetPowerMode.percentTodaysMaxPull) {
      final maxPullStatsAsync = ref.read(maxPullStatisticsByDeviceProvider(widget.profile.deviceId));

      // NO-FALLBACK: never substitute a fabricated default max pull. The entry
      // gate (training_page.dart) already blocks the no-data case with an
      // explicit "Max Pull Required" dialog. On a transient fetch error or
      // while loading, leave stats null → no target zone (handled below)
      // instead of training against a fake 40 kg target.
      maxPullStats = maxPullStatsAsync.when(
        data: (stats) => stats,
        loading: () => null,
        error: (_, __) => null,
      );
    }

    // Calculate target zone to get lower bound (target - 10%)
    final targetZone = _targetService.calculateTargetZone(
      repetition: currentRep,
      targetPowerMode: widget.profile.targetPowerMode,
      maxPullStats: maxPullStats,
      currentHandType: currentRep.type,
    );

    // Calculate time spent above lower bound (not target value!)
    final lowerBoundKg = targetZone?.lowerBound ?? 0.0;
    final timeAboveLowerBound = trainingController.getTimeAboveTarget(lowerBoundKg);

    debugPrint('📊 [RepComplete] Metrics: max=${maxForce.toStringAsFixed(1)} kg, avg=${avgForce.toStringAsFixed(1)} kg, timeAboveLowerBound=$timeAboveLowerBound s (lowerBound=${lowerBoundKg.toStringAsFixed(1)} kg)');

    // Now get compressed blob (this will clear the buffer)
    final compressedBytes = await trainingController.stopRepDataCollection();

    if (compressedBytes == null) {
      debugPrint('❌ [RepComplete] No HF data collected - skipping save');
      ref.read(trainingSessionControllerProvider(widget.profile.id).notifier)
         .hideDownState();
      _moveToNextRep();
      _isProcessingRepComplete = false;
      return;
    }

    // ✅ CRITICAL: Apply complete storage pipeline: RLE-Delta → Zstd → Base64
    final base64Blob = await TemporalBlobStorageService.prepareForStorage(compressedBytes);

    // Calculate rep duration from sample count (60Hz sample rate)
    // This is more accurate than wall-clock time as it only counts actual pulling time
    final sampleCount = trainingController.getRepSampleCount();
    final repDuration = double.parse((sampleCount / 60.0).toStringAsFixed(1));

    debugPrint('⏱️ [RepComplete] Duration calculation: $sampleCount samples ÷ 60Hz = ${repDuration}s');

    // ✅ Save to training_breakdown_local
    try {
      final breakdownId = const Uuid().v4(); // Generate UUID for id column
      await db.execute('''
        INSERT INTO $trainingBreakdownLocalTable
        (id, session_temp_id, set_index, rep_index, rep_type, actual_duration_seconds,
         actual_max_force, actual_avg_force, time_above_target_seconds,
         rep_outcome, temporal_blob_data, started_at, completed_at, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''', [
        breakdownId,
        _sessionTempId,
        setIndexDB,
        repIndexDB,
        'work', // rep_type
        repDuration,
        maxForce,
        avgForce,
        timeAboveLowerBound,
        isFailed ? 'failed_low_force' : 'success',
        base64Blob,
        sessionState.repStartTime!.toIso8601String(),
        DateTime.now().toIso8601String(),
        DateTime.now().toIso8601String(),
      ]);

      debugPrint('✅ [RepComplete] Breakdown saved successfully to local table');
    } catch (e) {
      debugPrint('❌ [RepComplete] Failed to save breakdown: $e');
    }

    // ✅ Reset HF service for next rep
    trainingController.resetForNextRep();

    // Hide DOWN state
    ref
        .read(trainingSessionControllerProvider(widget.profile.id).notifier)
        .hideDownState();

    // Hide success gradient when progressing
    Future(() {
      if (mounted) {
        ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
      }
    });

    // NOW progress to next rep (increments currentRepIndex)
    _moveToNextRep();

    // Reset processing flag
    _isProcessingRepComplete = false;
  }

  void _moveToNextRep() {
    // Reset threshold and hold timer flags for next rep
    setState(() {
      _hasReachedThreshold = false;
      _holdTimerStarted = false;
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

    if (currentRep == null) {
      debugPrint('❌ [RestPhase] currentRep is null - cannot start rest');
      return;
    }

    final duration = currentRep.durationSeconds;
    debugPrint('💤 [RestPhase] Starting rest phase - duration: ${duration}s, repIndex: ${sessionState.currentRepIndex}');

    if (duration == 0) {
      debugPrint('⏭️ [RestPhase] Duration is 0 - skipping rest');
      _moveToNextRep();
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

  Future<void> _stopRestPhase() async {
    if (!mounted) return;

    // ✅ Save rest breakdown record BEFORE stopping rest phase
    await _saveRestBreakdownRecord();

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
    _moveToNextRep();

    // THEN check if device disconnected during rest - show reconnection dialog after progression
    if (_deviceDisconnectedDuringRest) {
      final deviceState = ref.read(deviceControllerProvider);
      final isStillDisconnected = deviceState.connectedDevices.isEmpty;

      setState(() {
        _deviceDisconnectedDuringRest = false;
      });

      if (isStillDisconnected) {
        debugPrint('🔌 [StructuredTraining] Rest ended with device disconnected - showing reconnection dialog');
        _handleDeviceDisconnection();
        return;
      } else {
        debugPrint('✅ [StructuredTraining] Device reconnected during rest - continuing to next rep');
      }
    }
  }

  Future<void> _handleSkip() async {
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
      // ✅ Skip rest - save rest breakdown record with 'skipped' status
      await _saveRestBreakdownRecord();

      ref
          .read(trainingSessionControllerProvider(widget.profile.id).notifier)
          .stopRestPhase();
      _moveToNextRep();
    } else {
      // ✅ Check if user actually started pulling (reached 2kg threshold)
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      final maxForce = trainingController.getRepMaxForce();

      // Use 2kg threshold to filter sensor noise (same threshold as HF data collection)
      // If max force >= 2kg, HF collection started - save as failed
      // If max force < 2kg, user never pulled (just sensor noise) - save as skipped
      if (maxForce >= 2.0) {
        // Rep started (user pulled >= 2kg) - save as failed
        debugPrint('⏭️ [Skip] Rep started (maxForce=$maxForce kg) - saving as failed');
        _handleRepComplete(isFailed: true);
      } else {
        // Rep never started (maxForce < 2kg, sensor noise) - save as skipped with 0.0 metrics
        debugPrint('⏭️ [Skip] Rep never started (maxForce=$maxForce kg < 2kg) - saving as skipped');
        await _saveSkippedWorkRep();
        ref
            .read(trainingSessionControllerProvider(widget.profile.id).notifier)
            .hideDownState();
        _moveToNextRep();
      }
    }
  }

  Future<void> _handleTrainingComplete() async {
    if (!mounted) return;

    // Stop training mode before navigating to save page
    await _stopTrainingMode();

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => TrainingSessionSavePage(
            profileId: widget.profile.id,
            sessionTempId: _sessionTempId,
          ),
        ),
      );
    }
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
                onPressed: () async {
                  Navigator.of(context).pop(); // Close dialog
                  await _stopTrainingMode();
                  if (context.mounted) {
                    // Navigate to save page where user can choose to save or discard
                    await Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TrainingSessionSavePage(
                          profileId: widget.profile.id,
                          sessionTempId: _sessionTempId,
                        ),
                      ),
                    );
                  }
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
      _holdTimerStarted = false;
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
    ref.read(trainingSessionControllerProvider(widget.profile.id));

    debugPrint('🧹 [StructuredTraining] Clearing paused state before countdown');

    // Reset widget state flags and BLOCK training logic during countdown
    setState(() {
      _hasReachedThreshold = false;
      _isInGracePeriod = false;
      _holdTimerStarted = false;
      _isResuming = true; // Block training logic until countdown completes
    });

    // DON'T reset repStartTime here - it will be reset AFTER countdown completes
    // This ensures duration only counts actual pull time, not countdown time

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

    // CRITICAL: Clear all stale data (rolling average, buffers) AND reset rep start time for fresh start
    // This ensures both duration and time tracking start from 0 after resume (Option A: treat as fresh rep)
    final trainingController = ref.read(trainingModeControllerProvider.notifier);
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
        debugPrint('👈 [Resume] Set hand to LEFT for rep ${sessionState.currentRepIndex}');
      } else if (currentRep.type == RepetitionType.right) {
        trainingController.setSelectedHand(HandSelection.right);
        debugPrint('👉 [Resume] Set hand to RIGHT for rep ${sessionState.currentRepIndex}');
      }
    }

    _isResuming = false;
    debugPrint('✅ [StructuredTraining] Training resumed successfully');
  }

  void _handleSessionTimeout() async {
    debugPrint('⏱️ [StructuredTraining] Session timed out after 10 minutes');

    _backgroundTimer?.cancel();
    _backgroundTimestamp = null;
    _pausedRestTime = null;

    // Stop training mode
    await _stopTrainingMode();

    // Show timeout dialog and navigate to save page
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
          message: 'Your training session was paused for more than 10 minutes. You can still save your progress.',
          actions: [
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  Navigator.of(context).pop(); // Close dialog
                  // Navigate to save page
                  await Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TrainingSessionSavePage(
                        profileId: widget.profile.id,
                        sessionTempId: _sessionTempId,
                      ),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                  ),
                ),
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _stopTrainingMode() async {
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

  Future<void> _handleBackPress() async {
    // Save abandoned rep if one was in progress
    await _saveAbandonedRepIfNeeded();

    // Stop training mode before navigating to save page
    await _stopTrainingMode();

    if (mounted) {
      // Navigate to save page where user can choose to save or discard
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => TrainingSessionSavePage(
            profileId: widget.profile.id,
            sessionTempId: _sessionTempId,
          ),
        ),
      );
    }
  }

  Future<void> _saveAbandonedRepIfNeeded() async {
    final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;

    // Handle rest period abandonment
    if (sessionState.isInRestPhase && currentRep?.type == RepetitionType.rest) {
      debugPrint('💤 [BackPress] Rest period abandoned - saving partial rest record');
      await _saveRestBreakdownRecord();
      return;
    }

    // Only save work rep if:
    // 1. There's a current rep
    // 2. It's not a rest rep
    // 3. The rep has started (repStartTime is not null)
    if (currentRep == null ||
        currentRep.type == RepetitionType.rest ||
        sessionState.repStartTime == null) {
      debugPrint('⏭️ [BackPress] No work rep in progress - nothing to save');
      return;
    }

    debugPrint('💾 [BackPress] Saving abandoned rep');

    // Calculate set/rep indices
    final (setIndex, repIndex) = _calculateSetAndRepIndices(
      sessionState.currentRepIndex,
      widget.profile,
    );

    // Convert to 1-based indexing for database
    final setIndexDB = setIndex + 1;
    final repIndexDB = repIndex + 1;

    // Get HF data if available
    final trainingController = ref.read(trainingModeControllerProvider.notifier);

    // Calculate force metrics from HF data BEFORE stopping collection
    final maxForce = trainingController.getRepMaxForce();
    final avgForce = trainingController.getRepAvgForce();

    // Calculate target zone for time above lower bound
    MaxPullStatistics? maxPullStats;
    if (widget.profile.targetPowerMode == TargetPowerMode.percentMaxPull ||
        widget.profile.targetPowerMode == TargetPowerMode.percentTodaysMaxPull) {
      final maxPullStatsAsync = ref.read(maxPullStatisticsByDeviceProvider(widget.profile.deviceId));

      // NO-FALLBACK: never substitute a fabricated default max pull. The entry
      // gate (training_page.dart) already blocks the no-data case with an
      // explicit "Max Pull Required" dialog. On a transient fetch error or
      // while loading, leave stats null → no target zone (handled below)
      // instead of training against a fake 40 kg target.
      maxPullStats = maxPullStatsAsync.when(
        data: (stats) => stats,
        loading: () => null,
        error: (_, __) => null,
      );
    }

    // Calculate target zone to get lower bound (target - 10%)
    final targetZone = _targetService.calculateTargetZone(
      repetition: currentRep,
      targetPowerMode: widget.profile.targetPowerMode,
      maxPullStats: maxPullStats,
      currentHandType: currentRep.type,
    );

    // Calculate time spent above lower bound (not target value!)
    final lowerBoundKg = targetZone?.lowerBound ?? 0.0;
    final timeAboveLowerBound = trainingController.getTimeAboveTarget(lowerBoundKg);

    // Get compressed blob
    final compressedBytes = await trainingController.stopRepDataCollection();

    // Calculate rep duration with 1 decimal precision
    final repDurationMillis = DateTime.now().difference(sessionState.repStartTime!).inMilliseconds;
    final repDuration = double.parse((repDurationMillis / 1000).toStringAsFixed(1));

    // Save to database with 'abandoned' status
    try {
      final breakdownId = const Uuid().v4();

      // Apply complete storage pipeline: RLE-Delta → Zstd → Base64
      final base64Blob = compressedBytes != null
          ? await TemporalBlobStorageService.prepareForStorage(compressedBytes)
          : null;

      await db.execute('''
        INSERT INTO $trainingBreakdownLocalTable
        (id, session_temp_id, set_index, rep_index, rep_type, actual_duration_seconds,
         actual_max_force, actual_avg_force, time_above_target_seconds,
         rep_outcome, temporal_blob_data, started_at, completed_at, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''', [
        breakdownId,
        _sessionTempId,
        setIndexDB,
        repIndexDB,
        'work', // rep_type
        repDuration,
        maxForce,
        avgForce,
        timeAboveLowerBound,
        'abandoned', // New status for abandoned reps
        base64Blob,
        sessionState.repStartTime!.toIso8601String(),
        DateTime.now().toIso8601String(),
        DateTime.now().toIso8601String(),
      ]);

      debugPrint('✅ [BackPress] Abandoned rep saved: set=$setIndexDB, rep=$repIndexDB, duration=${repDuration}s');
    } catch (e) {
      debugPrint('❌ [BackPress] Failed to save abandoned rep: $e');
    }
  }

  Future<void> _saveRestBreakdownRecord() async {
    final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;

    // Verify we're actually in a rest phase
    if (currentRep == null || currentRep.type != RepetitionType.rest) {
      debugPrint('⚠️ [RestBreakdown] Not in rest phase - skipping save');
      return;
    }

    // Calculate set/rep indices
    final (setIndex, repIndex) = _calculateSetAndRepIndices(
      sessionState.currentRepIndex,
      widget.profile,
    );

    // Convert to 1-based indexing for database
    final setIndexDB = setIndex + 1;
    final repIndexDB = repIndex + 1;

    // Calculate actual rest duration with 1 decimal precision
    final plannedDuration = currentRep.durationSeconds;
    final actualDuration = sessionState.repStartTime != null
        ? double.parse((DateTime.now().difference(sessionState.repStartTime!).inMilliseconds / 1000).toStringAsFixed(1))
        : plannedDuration.toDouble(); // If no start time, assume full duration

    // Determine if rest was completed or skipped
    // Rest is "completed" if actual duration >= planned duration (with 1s tolerance)
    final restCompleted = actualDuration >= (plannedDuration - 1);
    final repOutcome = restCompleted ? 'completed' : 'skipped';

    debugPrint('💤 [RestBreakdown] Saving rest record: set=$setIndexDB, rep=$repIndexDB, planned=${plannedDuration}s, actual=${actualDuration}s, outcome=$repOutcome');

    try {
      final breakdownId = const Uuid().v4();
      final now = DateTime.now().toIso8601String();
      final startTime = sessionState.repStartTime?.toIso8601String() ?? now;

      await db.execute('''
        INSERT INTO $trainingBreakdownLocalTable
        (id, session_temp_id, set_index, rep_index, rep_type, actual_duration_seconds,
         actual_max_force, actual_avg_force, time_above_target_seconds,
         rep_outcome, temporal_blob_data, started_at, completed_at, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''', [
        breakdownId,
        _sessionTempId,
        setIndexDB,
        repIndexDB,
        'rest', // rep_type
        actualDuration,
        null, // actual_max_force (NULL for rest)
        null, // actual_avg_force (NULL for rest)
        0, // time_above_target_seconds (0 for rest)
        repOutcome,
        '', // temporal_blob_data (empty for rest)
        startTime,
        now,
        now,
      ]);

      debugPrint('✅ [RestBreakdown] Rest record saved successfully');
    } catch (e) {
      debugPrint('❌ [RestBreakdown] Failed to save rest record: $e');
    }
  }

  Future<void> _saveSkippedWorkRep() async {
    final sessionState = ref.read(trainingSessionControllerProvider(widget.profile.id));
    final currentRep = sessionState.currentRepetition;

    // Verify we have a work rep
    if (currentRep == null || currentRep.type == RepetitionType.rest) {
      debugPrint('⚠️ [SkippedWorkRep] Not a work rep - skipping save');
      return;
    }

    // Calculate set/rep indices
    final (setIndex, repIndex) = _calculateSetAndRepIndices(
      sessionState.currentRepIndex,
      widget.profile,
    );

    // Convert to 1-based indexing for database
    final setIndexDB = setIndex + 1;
    final repIndexDB = repIndex + 1;

    debugPrint('⏭️ [SkippedWorkRep] Saving skipped work rep: set=$setIndexDB, rep=$repIndexDB');

    try {
      final breakdownId = const Uuid().v4();
      final now = DateTime.now().toIso8601String();

      await db.execute('''
        INSERT INTO $trainingBreakdownLocalTable
        (id, session_temp_id, set_index, rep_index, rep_type, actual_duration_seconds,
         actual_max_force, actual_avg_force, time_above_target_seconds,
         rep_outcome, temporal_blob_data, started_at, completed_at, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''', [
        breakdownId,
        _sessionTempId,
        setIndexDB,
        repIndexDB,
        'work', // rep_type
        0, // actual_duration_seconds (0 - never started)
        0.0, // actual_max_force (0.0 for skipped work rep)
        0.0, // actual_avg_force (0.0 for skipped work rep)
        0, // time_above_target_seconds (0 for skipped)
        'skipped', // rep_outcome
        '', // temporal_blob_data (empty - no force data)
        now, // started_at (when skip was pressed)
        now, // completed_at (when skip was pressed)
        now,
      ]);

      debugPrint('✅ [SkippedWorkRep] Skipped work rep saved successfully');
    } catch (e) {
      debugPrint('❌ [SkippedWorkRep] Failed to save skipped work rep: $e');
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

    if (isAppBackgrounded(state)) {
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

    // Don't stop training mode in dispose - it causes "ref after dispose" error
    // Training mode is already stopped by navigation handlers (_handleBackPress, _handleTrainingComplete)
    super.dispose();
  }

  /// Helper: Map flat currentRepIndex to (set_index, rep_index)
  /// Returns (set_index, rep_index_within_set) where rep_index counts ALL reps (including rest)
  (int, int) _calculateSetAndRepIndices(int flatIndex, TrainingProfileEntity profile) {
    int remaining = flatIndex;

    for (var setIdx = 0; setIdx < profile.sets.length; setIdx++) {
      final set = profile.sets[setIdx];
      if (remaining < set.repetitions.length) {
        // Found the set - rep_index is the position within the set (0-based)
        // This counts ALL reps (work + rest)
        return (setIdx, remaining);  // Return set index and position within set
      }
      remaining -= set.repetitions.length;
    }

    throw StateError('Invalid rep index: $flatIndex exceeds total reps');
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
            // Block during resume to prevent premature threshold detection
            if (currentValue != null &&
                currentValue >= 2.0 &&
                !_hasReachedThreshold &&
                !_isResuming) {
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
    // Use mobile alignment utility for consistent calculation (consistent visual alignment)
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
          trainingProfile: widget.profile,
        ),
      ],
    );
  }
}
