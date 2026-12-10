import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/training_session_entity.dart';
import '../../domain/services/training_ble_manager.dart';
import '../../domain/services/training_data_handler.dart';
import '../../domain/services/training_state_manager.dart';
import '../../domain/services/training_lifecycle_service.dart';
import '../../domain/services/training_tare_service.dart';
import '../../domain/services/serial_task_queue.dart';
import '../../domain/services/training_pause_resume_service.dart';
import '../../domain/services/training_pull_check.dart';
import '../../domain/services/training_resume_failures.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';
import 'device_controller.dart';
import 'training_link_controller.dart';
import 'training_stream_monitor.dart';

part 'training_mode_controller.g.dart';

@Riverpod(keepAlive: true)
class TrainingModeController extends _$TrainingModeController {
  late final TrainingBleManager _bleManager;
  late final TrainingDataHandler _dataHandler;
  final HighFrequencyDataCollectionService _hfDataService = HighFrequencyDataCollectionService();
  late final TrainingStateManager _stateManager;
  late final TrainingLifecycleService _lifecycleService;
  late final TrainingTareService _tareService;
  late final TrainingPauseResumeService _pauseResumeService;
  late final TrainingStreamMonitor _streamMonitor;

  /// A pause still writing to the device (see [isPausing]).
  Future<void>? _pausing;

  /// The end of the last queued operation. Start, stop, pause and resume
  /// each write to the device and to the state across awaits, so they run one
  /// after the other: a stop waits for the resume under way instead of being
  /// undone by it.
  final SerialTaskQueue _queue = SerialTaskQueue();

  Future<T> _enqueue<T>(Future<T> Function() operation) =>
      _queue.run(operation);

  @override
  TrainingModeState build() {
    _bleManager = TrainingBleManager(ref);
    _dataHandler = TrainingDataHandler();
    _lifecycleService = TrainingLifecycleService(
      bleManager: _bleManager,
      hfDataService: _hfDataService,
    );
    _stateManager = TrainingStateManager(
      dataHandler: _dataHandler,
      lifecycleService: _lifecycleService,
      hfDataService: _hfDataService,
    );
    _tareService = const TrainingTareService();
    _pauseResumeService = TrainingPauseResumeService(
      bleManager: _bleManager,
      hfDataService: _hfDataService,
    );

    _streamMonitor = TrainingStreamMonitor(
      ref: ref,
      // A paused or stopping session has stopped the stream on purpose
      isStreaming: () =>
          state.isTrainingActive && !state.isBackgroundPaused && !state.isStopping,
    );

    ref.onDispose(() {
      _cleanup();
    });

    return const TrainingModeState();
  }


  /// Initialize training mode with connected device
  Future<void> initializeWithDevice(String deviceId) async {
    try {
      // Training left streaming on another device (its page closed without
      // stopping) holds the shared connection: end it first
      await _endStreamOtherThan(deviceId);

      // Check if device is connected
      final deviceState = ref.read(deviceControllerProvider);

      final connectedDevice = deviceState.connectedDevices
          .where((device) => device.id == deviceId)
          .firstOrNull;

      if (connectedDevice == null) {
        throw Exception('Device not connected');
      }

      // Check if training characteristics are available
      final hasCharacteristics =
          await _bleManager.checkTrainingCharacteristics(deviceId);

      state = state.copyWith(
        isConnected: true,
        hasCharacteristics: hasCharacteristics,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isConnected: false,
        hasCharacteristics: false,
        errorMessage: 'Failed to initialize: $e',
      );
    }
  }

  /// A start that has not finished yet; a stop waits for it (see
  /// [stopTrainingMode]) so a start can't outlive the stop that ended it.
  Future<void>? _startInFlight;
  ({String deviceId, String trainingType})? _startingWith;

  /// Start training mode with event-based compression.
  ///
  /// Throws when the device could not be started; the device is left
  /// stopped. A second call for the same device and mode while one is
  /// running waits for it; one for a different device or mode throws
  /// [StateError].
  Future<void> startTrainingMode(String deviceId, {String trainingType = ''}) {
    if (_startInFlight case final starting?) {
      final running = _startingWith!;
      if (running.deviceId != deviceId || running.trainingType != trainingType) {
        return Future.error(StateError(
            'A ${running.trainingType} start on ${running.deviceId} is still running'));
      }
      return starting;
    }
    if (state.isTrainingActive &&
        _streamingDeviceId == deviceId &&
        state.trainingType == trainingType) {
      return Future.value();
    }
    final starting = _enqueue(() => _start(deviceId, trainingType));
    _startInFlight = starting;
    _startingWith = (deviceId: deviceId, trainingType: trainingType);
    return starting.whenComplete(() {
      if (identical(_startInFlight, starting)) {
        _startInFlight = null;
        _startingWith = null;
      }
    });
  }

  Future<void> _start(String deviceId, String trainingType) async {
    // Another device or mode still streaming is ended before this starts
    if (state.isTrainingActive) await _endStream();
    final link = ref.read(trainingLinkControllerProvider.notifier);
    // A restart (playground after its device came back) keeps the link it
    // already had: a failed restart must not end automatic reconnect
    final linkWasHeld = link.isWatching(deviceId);
    try {
      state = state.copyWith(
        isStarting: true,
        errorMessage: null,
      );

      // CRITICAL FIX: Reset effort totals to prevent persistence between training modes
      _dataHandler.clearDataBuffer();
      debugPrint('🧹 [TrainingModeController] Data buffer cleared for new $trainingType session - effort totals reset to 0');

      // Before the device is told to stream: a device that is gone fails
      // here, with nothing started
      link.watch(deviceId);

      final result = await _lifecycleService.startTrainingMode(
        deviceId: deviceId,
        trainingType: trainingType,
        ref: ref,
        onDataReceived: _handleTrainingData,
      );

      _beginStreaming(deviceId);

      state = state.copyWith(
        isStarting: false,
        isTrainingActive: true,
        currentSession: result.session, // May be null for lazy creation
        unsavedSession: null, // A new session ends any earlier one awaiting save
        isBackgroundPaused: false,
        backgroundTime: null,
        pausedDataIndex: null,
        selectedHand: state.selectedHand, // Preserve current selectedHand instead of using result
        recentDataBuffer: [],
        lastGestureState: 0,
        currentGestureState: 0,
        recentGestureEvents: [],
        trainingType: trainingType,
        isAutoSwitchingEnabled: result.isAutoSwitchingEnabled,
        lastDataReceived: DateTime.now(),
        // Store lazy creation data for max_pull and playground
        lazySessionDeviceId: result.session == null ? result.deviceId : null,
        lazySessionCorrelationId: result.session == null ? result.correlationId : null,
        pendingTareOffset: 0.0,
      );
    } catch (e) {
      if (!linkWasHeld) link.release();
      state = state.copyWith(
        isStarting: false,
        isTrainingActive: false,
        errorMessage: 'Failed to start training: $e',
      );
      rethrow;
    }
  }

  /// Set starting state (for loading overlay)
  void setStartingState(bool isStarting) {
    state = state.copyWith(isStarting: isStarting);
  }

  /// Zero the readout at the force shown now.
  ///
  /// Throws [StateError] when training is not running, paused, or the device
  /// link has a problem (the reading is out of date), or no reading has
  /// arrived yet.
  void performTareCalibration() {
    state = _tareService.tare(state,
        linkHasProblem: ref.read(trainingLinkControllerProvider).hasProblem);
  }

  /// Stop training mode.
  ///
  /// [releaseDevice] false keeps the device in the session's care, so it is
  /// still reconnected if it drops: a playground stops when its device is
  /// lost and starts again once it is back.
  Future<void> stopTrainingMode({bool force = false, bool releaseDevice = true}) async {
    // The stop turns the stream off before the state says so. It stays off
    // even when the stop fails: notifications may already be disabled, and
    // a watched silent stream would get the device disconnected while the
    // user is leaving.
    _streamMonitor.stop();

    // Queued behind a start or resume under way: Back during one stops what
    // it started instead of racing it.
    await _enqueue(() async {
      // A finished start or resume armed the monitor again
      _streamMonitor.stop();
      final result = await _lifecycleService.stopTrainingMode(
        state: state,
        ref: ref,
        force: force,
      );

      if (!result.shouldReturn) state = result.updatedState;
      if (!state.isTrainingActive) _streamingDeviceId = null;
    });

    if (releaseDevice) {
      ref.read(trainingLinkControllerProvider.notifier).release();
    }
  }

  /// A session is streaming or still starting.
  bool get isRunning => state.isTrainingActive || state.isStarting;

  /// A pause for the background or a lost device has not finished yet.
  bool get isPausing => _pausing != null;

  /// Pause max pull training when app goes to background
  Future<void> pauseMaxPullTraining() =>
      _trackPause(() async {
        final patch = await _pauseResumeService.pauseMaxPullTraining(state);
        state = patch(state);
      });

  /// Resume max pull training when app returns from background
  ///
  /// Throws [TrainingPauseExpired] when paused too long. Any other failure
  /// ([TrainingStreamRestartFailed], or a session that is not paused)
  /// disconnects the device first, so the page waits for it to come back.
  Future<void> resumeMaxPullTraining(String deviceId) => _resume(
        deviceId,
        () => _pauseResumeService.resumeMaxPullTraining(
            state, deviceId, _handleTrainingData, ref),
      );

  /// Check if background pause duration exceeds limit
  bool isBackgroundDurationTooLong() {
    return _pauseResumeService.isBackgroundDurationTooLong(state);
  }

  /// Pause structured training when app goes to background
  Future<void> pauseStructuredTraining() =>
      _trackPause(() async {
        final patch = await _pauseResumeService.pauseStructuredTraining(state);
        state = patch(state);
      });

  /// Resume structured training when app returns from background
  ///
  /// Throws [TrainingPauseExpired] when paused too long. Any other failure
  /// ([TrainingStreamRestartFailed], or a session that is not paused)
  /// disconnects the device first, so the page waits for it to come back.
  Future<void> resumeStructuredTraining(String deviceId) => _resume(
        deviceId,
        () => _pauseResumeService.resumeStructuredTraining(
            state, deviceId, _handleTrainingData, ref),
      );

  /// Run [pause], remembered in [_pausing] until it finishes.
  Future<void> _trackPause(Future<void> Function() pause) {
    final pausing = _pausing ?? _enqueue(pause);
    _pausing = pausing;
    return pausing.whenComplete(() {
      if (identical(_pausing, pausing)) _pausing = null;
    });
  }

  /// Resume once any pause, start or stop under way has finished. A session
  /// that was stopped meanwhile has nothing to resume. Any failure but an
  /// expired pause disconnects the device (unless it is already gone), so a
  /// failed resume always ends the same way: the banner shows the device is
  /// gone, and the page resumes once it is back.
  Future<void> _resume(
          String deviceId, Future<TrainingStatePatch> Function() resume) =>
      _enqueue(() async {
        if (!state.isTrainingActive) {
          debugPrint('▶️ [TrainingModeController] Session ended before it could resume');
          return;
        }
        final TrainingStatePatch patch;
        try {
          patch = await resume();
        } on TrainingPauseExpired {
          rethrow;
        } catch (_) {
          await _streamMonitor.disconnectUnresponsiveDevice(deviceId);
          rethrow;
        }
        if (!state.isTrainingActive) {
          // The session ended while the device restarted: turn the stream
          // off again rather than leave it with no page
          await _undoResumedStream();
          return;
        }
        state = patch(state);
        // Readings from before the pause must not be averaged into the first
        // ones after it (the average reaches the recorded samples)
        clearStaleData();
        _streamMonitor.watch(deviceId);
      });

  Future<void> _undoResumedStream() async {
    try {
      await _bleManager.sendStopCommand();
      await _bleManager.disableDataStreamNotifications();
    } catch (e) {
      debugPrint('❌ [TrainingModeController] Could not undo a resumed stream: $e');
    }
  }

  // ========================================================================
  // Per-Rep Data Collection Methods (Structured Training)
  // ========================================================================

  /// Set the selected hand for structured training
  void setSelectedHand(HandSelection hand) {
    state = state.copyWith(selectedHand: hand);
  }

  /// Start collecting high-frequency data for current rep
  void startRepDataCollection() {
    _hfDataService.startCollectingForRep();
  }

  /// Stop collecting data for current rep and return compressed blob
  /// Returns null if no data collected
  Future<Uint8List?> stopRepDataCollection() async {
    return await _hfDataService.stopCollectingForRep();
  }

  /// Reset HF service for next rep (clears buffer)
  void resetForNextRep() {
    _hfDataService.resetForNextRep();
  }

  /// Clear all stale data (rolling average, buffers) for fresh start after resume
  void clearStaleData() {
    debugPrint('🧹 [TrainingModeController] Clearing all stale data (rolling average, buffers)');
    _dataHandler.clearDataBuffer(); // Clears rolling average + data buffer
  }

  /// Get max force from current rep data
  double getRepMaxForce() {
    return _hfDataService.getRepMaxForce();
  }

  /// Get average force from current rep data
  double getRepAvgForce() {
    return _hfDataService.getRepAvgForce();
  }

  /// Get time above target threshold with 1 decimal precision
  double getTimeAboveTarget(double targetForce) {
    return _hfDataService.getTimeAboveTarget(targetForce);
  }

  /// Get rep sample count (number of data points collected at 60Hz)
  int getRepSampleCount() {
    return _hfDataService.getRepSampleCount();
  }

  // ========================================================================

  /// Handle incoming training data
  void _handleTrainingData(List<int> data) {
    _streamMonitor.packetArrived();

    final currentSelectedHand = state.selectedHand; // Preserve current hand selection

    final updatedState = _stateManager.processTrainingData(
      data: data,
      state: state,
      onPerformAutomaticHandSwitch: _performAutomaticHandSwitch,
    );

    // Preserve hand selection if it was changed during processing
    final finalSelectedHand = state.selectedHand != currentSelectedHand ? state.selectedHand : updatedState.selectedHand;

    state = updatedState.copyWith(selectedHand: finalSelectedHand);
  }


  /// Perform automatic hand switching for max pull training
  void _performAutomaticHandSwitch() {
    // For max pull mode, check if force is above 5kg before allowing automatic switch
    if (state.trainingType == 'max_pull' && _isPulling()) {
      debugPrint('🚫 [TrainingModeController] Automatic hand switch blocked - force above $pullThresholdKg kg');
      return;
    }

    final currentHand = state.selectedHand;
    final newHand = _stateManager.getNextHandForAutoSwitch(currentHand);

    // Update the selected hand in state
    state = state.copyWith(selectedHand: newHand);

    // Hand switch events are no longer needed - max_pull uses only force data

    // Log the hand switch for debugging
    debugPrint('🔄 [TrainingModeController] Automatic hand switch: ${currentHand.name} → ${newHand.name}');
  }




  // ========================================================================
  // Stream health: see TrainingStreamMonitor and TrainingLinkController
  // ========================================================================

  /// A session started streaming from [deviceId] (already in the link
  /// controller's care): watch the stream and say whether the screen stays
  /// on.
  /// The device the training stream is open on, while it is.
  String? _streamingDeviceId;

  Future<void> _endStreamOtherThan(String deviceId) => _enqueue(() async {
        if (state.isTrainingActive && _streamingDeviceId != deviceId) {
          await _endStream();
        }
      });

  /// Stops the open stream without waiting for a start (used by a start).
  Future<void> _endStream() async {
    _streamMonitor.stop();
    final result = await _lifecycleService.stopTrainingMode(
      state: state,
      ref: ref,
      force: true,
    );
    if (!result.shouldReturn) state = result.updatedState;
    _streamingDeviceId = null;
  }

  void _beginStreaming(String deviceId) {
    _streamingDeviceId = deviceId;
    _streamMonitor.watch(deviceId);
    unawaited(_reportScreenKeptOn());
  }

  Future<void> _reportScreenKeptOn() async {
    final keptOn = await ref.read(appLifecycleManagerProvider).isScreenKeptOn();
    ref.read(trainingLinkControllerProvider.notifier).reportScreenKeptOn(keptOn);
  }

  /// Cleanup resources
  void _cleanup() {
    _streamMonitor.stop();
    _streamingDeviceId = null;
    _dataHandler.clearDataBuffer();

    // Clear all state data
    state = const TrainingModeState();
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  /// Discard unsaved session (user chose not to save)
  void discardUnsavedSession() {
    state = state.copyWith(unsavedSession: null);
  }

  /// Clear unsaved session after successful save
  void clearUnsavedSession() {
    state = state.copyWith(unsavedSession: null);
  }

  bool _isPulling() => isPulling(
        state,
        linkHasProblem: ref.read(trainingLinkControllerProvider).hasProblem,
      );

  /// Select which hand for max pull tracking
  void selectHand(HandSelection hand) {
    // For max pull mode, check if force is above 5kg before allowing switch
    if (state.trainingType == 'max_pull' &&
        state.selectedHand != hand &&
        _isPulling()) {
      debugPrint('🚫 [TrainingModeController] Hand switch blocked - force above $pullThresholdKg kg');
      return;
    }

    state = state.copyWith(selectedHand: hand);
    
    // Hand switch events are no longer needed - max_pull uses only force data
    debugPrint('🤲 [TrainingModeController] Manual hand switch to ${hand.name}');
  }
}
