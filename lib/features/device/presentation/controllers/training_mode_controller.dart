import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/training_session_entity.dart';
import '../../domain/services/training_ble_manager.dart';
import '../../domain/services/training_data_handler.dart';
import '../../domain/services/training_state_manager.dart';
import '../../domain/services/training_lifecycle_service.dart';
import '../../domain/services/training_tare_service.dart';
import '../../domain/services/training_pause_resume_service.dart';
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

  /// A pause still writing to the device. A resume waits for it: resumed
  /// first, the pause would land afterwards and leave the session paused.
  Future<void>? _pausing;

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
    _tareService = TrainingTareService(
      lifecycleService: _lifecycleService,
    );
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

  /// Start training mode with event-based compression
  Future<void> startTrainingMode(String deviceId, {String trainingType = ''}) async {
    if (state.isTrainingActive || state.isStarting) {
      return;
    }

    final link = ref.read(trainingLinkControllerProvider.notifier);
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
      );
    } catch (e) {
      link.release();
      state = state.copyWith(
        isStarting: false,
        isTrainingActive: false,
        errorMessage: 'Failed to start training: $e',
      );
    }
  }

  /// Set starting state (for loading overlay)
  void setStartingState(bool isStarting) {
    state = state.copyWith(isStarting: isStarting);
  }

  /// Perform tare calibration during training
  Future<void> performTareCalibration() async {
    final result = await _tareService.performTareCalibration(state);
    state = state.copyWith(
      currentSession: result.session,
      errorMessage: result.errorMessage,
    );
  }

  /// Initialize minimal training mode for taring purposes (before actual training starts)
  Future<void> initializeForTaring(String deviceId) async {
    // Before the device is told to stream (see startTrainingMode)
    final link = ref.read(trainingLinkControllerProvider.notifier)
      ..watch(deviceId);
    try {
      state = await _tareService.initializeForTaring(state, deviceId, _handleTrainingData, ref);
    } catch (_) {
      link.release();
      rethrow;
    }
    if (state.isTrainingActive) {
      _beginStreaming(deviceId);
    } else {
      link.release();
    }
  }

  /// Perform tare calibration before training officially starts
  Future<void> performPreTrainingTare() async {
    final result = await _tareService.performPreTrainingTare(state);
    state = state.copyWith(
      currentSession: result.session,
      errorMessage: result.errorMessage,
    );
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

    final result = await _lifecycleService.stopTrainingMode(
      state: state,
      ref: ref,
      force: force,
    );

    if (!result.shouldReturn) state = result.updatedState;

    if (releaseDevice) {
      ref.read(trainingLinkControllerProvider.notifier).release();
    }
  }

  /// A pause for the background or a lost device has not finished yet.
  bool get isPausing => _pausing != null;

  /// Pause max pull training when app goes to background
  Future<void> pauseMaxPullTraining() =>
      _trackPause(() async {
        state = await _pauseResumeService.pauseMaxPullTraining(state);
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
        state = await _pauseResumeService.pauseStructuredTraining(state);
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
    final pausing = _pausing ?? pause();
    _pausing = pausing;
    return pausing.whenComplete(() {
      if (identical(_pausing, pausing)) _pausing = null;
    });
  }

  /// Resume once any pause under way has finished. Any failure but an
  /// expired pause disconnects the device (unless it is already gone), so a
  /// failed resume always ends the same way: the banner shows the device is
  /// gone, and the page resumes once it is back.
  Future<void> _resume(
      String deviceId, Future<TrainingModeState> Function() resume) async {
    final pausing = _pausing;
    if (pausing != null) await pausing;
    try {
      state = await resume();
    } on TrainingPauseExpired {
      rethrow;
    } catch (_) {
      await _streamMonitor.disconnectUnresponsiveDevice(deviceId);
      rethrow;
    }
    _streamMonitor.watch(deviceId);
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
    if (state.trainingType == 'max_pull') {
      final currentValue = state.currentSession?.currentValue ?? 0.0;
      final isForceHigh = currentValue > 5.0;

      if (isForceHigh) {
        debugPrint('🚫 [TrainingModeController] Automatic hand switch blocked - force ${currentValue}kg > 5kg threshold');
        return;
      }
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
  void _beginStreaming(String deviceId) {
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

  /// Select which hand for max pull tracking
  void selectHand(HandSelection hand) {
    // For max pull mode, check if force is above 5kg before allowing switch
    if (state.trainingType == 'max_pull') {
      final currentValue = state.currentSession?.currentValue ?? 0.0;
      final isForceHigh = currentValue > 5.0;
      final isDifferentHand = state.selectedHand != hand;
      
      if (isForceHigh && isDifferentHand) {
        debugPrint('🚫 [TrainingModeController] Hand switch blocked - force ${currentValue}kg > 5kg threshold');
        return;
      }
    }
    
    state = state.copyWith(selectedHand: hand);
    
    // Hand switch events are no longer needed - max_pull uses only force data
    debugPrint('🤲 [TrainingModeController] Manual hand switch to ${hand.name}');
  }
}
