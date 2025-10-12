import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/training_session_entity.dart';
import '../../domain/services/training_ble_manager.dart';
import '../../domain/services/training_data_handler.dart';
import '../../domain/services/training_session_controller.dart';
import '../../domain/services/training_ui_manager.dart';
import '../../domain/services/training_state_manager.dart';
import '../../domain/services/training_lifecycle_service.dart';
import '../../domain/services/training_tare_service.dart';
import '../../domain/services/training_pause_resume_service.dart';
import '../../domain/services/training_data_processor_service.dart';
import '../../domain/services/training_lifecycle_manager_service.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import 'device_controller.dart';

part 'training_mode_controller.g.dart';

@Riverpod(keepAlive: true)
class TrainingModeController extends _$TrainingModeController {
  late final TrainingBleManager _bleManager;
  late final TrainingDataHandler _dataHandler;
  late final TrainingSessionController _sessionController;
  final TrainingUiManager _uiManager = TrainingUiManager();
  final HighFrequencyDataCollectionService _hfDataService = HighFrequencyDataCollectionService();
  late final TrainingStateManager _stateManager;
  late final TrainingLifecycleService _lifecycleService;
  late final TrainingTareService _tareService;
  late final TrainingPauseResumeService _pauseResumeService;
  late final TrainingDataProcessorService _dataProcessorService;
  late final TrainingLifecycleManagerService _lifecycleManagerService;

  @override
  TrainingModeState build() {
    _bleManager = TrainingBleManager(ref);
    _dataHandler = TrainingDataHandler();
    _sessionController = TrainingSessionController();
    _stateManager = TrainingStateManager(
      dataHandler: _dataHandler,
      sessionController: _sessionController,
      hfDataService: _hfDataService,
    );
    _lifecycleService = TrainingLifecycleService(
      bleManager: _bleManager,
      sessionController: _sessionController,
      uiManager: _uiManager,
      hfDataService: _hfDataService,
    );
    _tareService = TrainingTareService(
      lifecycleService: _lifecycleService,
    );
    _pauseResumeService = TrainingPauseResumeService(
      bleManager: _bleManager,
      hfDataService: _hfDataService,
    );
    _dataProcessorService = TrainingDataProcessorService(
      dataHandler: _dataHandler,
      stateManager: _stateManager,
      lifecycleService: _lifecycleService,
    );
    _lifecycleManagerService = TrainingLifecycleManagerService(
      bleManager: _bleManager,
      sessionController: _sessionController,
      uiManager: _uiManager,
      hfDataService: _hfDataService,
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

    try {
      state = state.copyWith(
        isStarting: true,
        errorMessage: null,
      );

      // CRITICAL FIX: Reset effort totals to prevent persistence between training modes
      _dataHandler.clearDataBuffer();
      debugPrint('🧹 [TrainingModeController] Data buffer cleared for new $trainingType session - effort totals reset to 0');

      final result = await _lifecycleService.startTrainingMode(
        deviceId: deviceId,
        trainingType: trainingType,
        ref: ref,
        onDataReceived: _handleTrainingData,
      );

      state = state.copyWith(
        isStarting: false,
        isTrainingActive: true,
        currentSession: result.session, // May be null for lazy creation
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
    state = await _tareService.initializeForTaring(state, deviceId, _handleTrainingData, ref);
  }

  /// Perform tare calibration before training officially starts
  Future<void> performPreTrainingTare() async {
    final result = await _tareService.performPreTrainingTare(state);
    state = state.copyWith(
      currentSession: result.session,
      errorMessage: result.errorMessage,
    );
  }

  /// Get current force reading for display in taring dialog
  double getCurrentForceReading() {
    return _tareService.getCurrentForceReading(state);
  }

  /// Get the current tare offset
  double getCurrentTareOffset() {
    return _tareService.getCurrentTareOffset(state);
  }

  /// Check if currently in taring mode
  bool get isInTaringMode => _tareService.isInTaringMode(state);

  /// Stop training mode
  Future<void> stopTrainingMode({bool force = false}) async {
    final result = await _lifecycleManagerService.stopTrainingMode(
      state: state,
      ref: ref,
      force: force,
    );
    
    if (result.shouldReturn) return;
    
    state = result.updatedState;
  }

  /// Pause max pull training when app goes to background
  Future<void> pauseMaxPullTraining() async {
    state = await _pauseResumeService.pauseMaxPullTraining(state);
  }

  /// Resume max pull training when app returns from background
  Future<void> resumeMaxPullTraining(String deviceId) async {
    state = await _pauseResumeService.resumeMaxPullTraining(state, deviceId, _handleTrainingData, ref);
  }

  /// Check if background pause duration exceeds limit
  bool isBackgroundDurationTooLong() {
    return _pauseResumeService.isBackgroundDurationTooLong(state);
  }

  /// Pause structured training when app goes to background
  Future<void> pauseStructuredTraining() async {
    state = await _pauseResumeService.pauseStructuredTraining(state);
  }

  /// Resume structured training when app returns from background
  Future<void> resumeStructuredTraining(String deviceId) async {
    state = await _pauseResumeService.resumeStructuredTraining(state, deviceId, _handleTrainingData, ref);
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

  // ========================================================================

  /// Handle incoming training data
  void _handleTrainingData(List<int> data) {
    final currentSelectedHand = state.selectedHand; // Preserve current hand selection

    final result = _dataProcessorService.processTrainingData(
      data: data,
      state: state,
      ref: ref,
      onPerformAutomaticHandSwitch: _performAutomaticHandSwitch,
    );

    // Preserve hand selection if it was changed during processing
    final finalSelectedHand = state.selectedHand != currentSelectedHand ? state.selectedHand : result.updatedState.selectedHand;

    state = result.updatedState.copyWith(selectedHand: finalSelectedHand);
  }


  /// Perform automatic hand switching for max pull and sustainable force training
  void _performAutomaticHandSwitch() {
    // For max pull and sustainable force modes, check if force is above 5kg before allowing automatic switch
    if (state.trainingType == 'max_pull' || state.trainingType == 'sustainable_force') {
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




  /// Cleanup resources
  void _cleanup() {
    _uiManager.dispose();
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

  /// Check if there is an unsaved session
  bool hasUnsavedSession() {
    return state.unsavedSession != null;
  }


  /// Get the unsaved session for saving
  TrainingSessionEntity? getUnsavedSession() {
    return state.unsavedSession;
  }

  /// Get training session statistics
  TrainingSessionStats? getSessionStats() {
    return _sessionController.getSessionStats(state.currentSession);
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

  /// Update max values for specific hand
  void updateHandMaxValue(HandSelection hand, double value) {
    final currentSession = state.currentSession;
    if (currentSession == null) return;

    final updatedSession = hand == HandSelection.left
        ? currentSession.copyWith(leftMaxValue: value)
        : hand == HandSelection.right
        ? currentSession.copyWith(rightMaxValue: value)
        : currentSession;

    state = state.copyWith(currentSession: updatedSession);
  }

  /// Get max value for specific hand
  double getHandMaxValue(HandSelection hand) {
    final currentSession = state.currentSession;
    if (currentSession == null) return 0.0;

    return hand == HandSelection.left
        ? currentSession.leftMaxValue
        : hand == HandSelection.right
        ? currentSession.rightMaxValue
        : 0.0;
  }


  /// Get compressed temporal data for training sessions
  Future<Uint8List?> getTemporalDataBlob() async {
    // Collect temporal data for max_pull and sustainable_force sessions
    // Each mode uses its own compression algorithm
    if (state.trainingType != 'max_pull' && state.trainingType != 'sustainable_force') {
      return null;
    }

    return await _hfDataService.getFinalCompressedData();
  }

  /// Get high frequency data collection service for sample counting
  HighFrequencyDataCollectionService get hfDataCollectionService => _hfDataService;
}
