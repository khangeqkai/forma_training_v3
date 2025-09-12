import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/training_session_entity.dart';
import '../../domain/services/training_ble_manager.dart';
import '../../domain/services/training_data_handler.dart';
import '../../domain/services/training_session_controller.dart';
import '../../domain/services/training_ui_manager.dart';
import '../../domain/services/endurance_session_service.dart';
import '../../domain/services/endurance_skip_service.dart';
import '../../domain/services/training_state_manager.dart';
import '../../domain/services/training_lifecycle_service.dart';
import '../../domain/services/endurance_operations_manager.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import '../../../train/presentation/providers/endurance_session_providers.dart';
import '../../../train/presentation/providers/endurance_widget_state_provider.dart';
import '../../../train/presentation/controllers/endurance_profile_controller.dart';
import '../../../train/presentation/providers/realtime_rep_breakdown_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import 'device_controller.dart';

part 'training_mode_controller.g.dart';

@Riverpod(keepAlive: true)
class TrainingModeController extends _$TrainingModeController {
  late final TrainingBleManager _bleManager;
  late final TrainingDataHandler _dataHandler;
  late final TrainingSessionController _sessionController;
  final TrainingUiManager _uiManager = TrainingUiManager();
  final HighFrequencyDataCollectionService _hfDataService = HighFrequencyDataCollectionService();
  final EnduranceSessionService _enduranceSessionService = EnduranceSessionService();
  final EnduranceSkipService _enduranceSkipService = EnduranceSkipService();
  late final TrainingStateManager _stateManager;
  late final TrainingLifecycleService _lifecycleService;
  late final EnduranceOperationsManager _enduranceOpsManager;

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
      enduranceSessionService: _enduranceSessionService,
      hfDataService: _hfDataService,
    );
    _enduranceOpsManager = EnduranceOperationsManager(
      enduranceSessionService: _enduranceSessionService,
      enduranceSkipService: _enduranceSkipService,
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
        enduranceTrainingCompleted: false,
      );

      // CRITICAL FIX: Reset effort totals to prevent persistence between training modes
      // This ensures max pull and endurance sessions start with clean effort tracking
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
        enduranceTrainingCompleted: false, // Reset completion flag for new session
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
    if (!state.isTrainingActive || (state.trainingType != 'max_pull' && state.trainingType != 'playground' && state.trainingType != 'endurance')) {
      throw Exception('Tare only available during active training');
    }

    final currentSession = state.currentSession;
    if (currentSession == null || currentSession.isTareInProgress) {
      return;
    }

    try {
      // Set tare in progress state
      final updatedSession = currentSession.copyWith(isTareInProgress: true);
      state = state.copyWith(currentSession: updatedSession);

      // Send tare command through BLE manager (assuming this method exists or will be added)
      // await _bleManager.sendTareCommand();
      
      // Quick tare operation
      await Future.delayed(const Duration(milliseconds: 500));

      // Calculate new cumulative tare offset to zero out current displayed reading
      // The displayed currentValue is already tare-adjusted, so we need to add it to existing offset
      final newTareOffset = currentSession.tareOffset + currentSession.currentValue;
      
      final tareCompletedSession = updatedSession.copyWith(
        isTareInProgress: false,
        tareOffset: newTareOffset, // Accumulate offsets to handle multiple tares correctly
        currentValue: 0.0, // Immediately show zero after tare
      );
      
      state = state.copyWith(currentSession: tareCompletedSession);
      
      debugPrint('🎯 [TrainingModeController] Tare calibration completed - new cumulative offset: ${newTareOffset}kg (was ${currentSession.tareOffset}kg, added ${currentSession.currentValue}kg)');
    } catch (e) {
      // Reset tare in progress state on error
      final errorSession = currentSession.copyWith(isTareInProgress: false);
      state = state.copyWith(
        currentSession: errorSession,
        errorMessage: 'Tare calibration failed: $e',
      );
      debugPrint('❌ [TrainingModeController] Tare calibration failed: $e');
    }
  }

  /// Initialize minimal training mode for taring purposes (before actual training starts)
  Future<void> initializeForTaring(String deviceId) async {
    if (state.isTrainingActive || state.isStarting) {
      return; // Already active or starting
    }

    try {
      state = state.copyWith(
        isStarting: true, 
        errorMessage: null,
        trainingType: 'taring', // Special mode for taring
      );

      // Start minimal training mode just for readings
      final result = await _lifecycleService.startTrainingMode(
        deviceId: deviceId,
        trainingType: 'taring',
        ref: ref,
        onDataReceived: _handleTrainingData,
      );

      state = state.copyWith(
        isStarting: false,
        isTrainingActive: true,
        currentSession: result.session, // Should always exist for taring
        selectedHand: state.selectedHand,
        recentDataBuffer: [],
        lastGestureState: 0,
        currentGestureState: 0,
        recentGestureEvents: [],
        isAutoSwitchingEnabled: result.isAutoSwitchingEnabled,
        lastDataReceived: DateTime.now(),
        // Clear lazy creation data for taring
        lazySessionDeviceId: null,
        lazySessionCorrelationId: null,
      );

      debugPrint('🎯 [TrainingModeController] Initialized for taring - ready to receive force readings');
    } catch (e) {
      state = state.copyWith(
        isStarting: false,
        isTrainingActive: false,
        errorMessage: 'Failed to initialize for taring: $e',
      );
      debugPrint('❌ [TrainingModeController] Failed to initialize for taring: $e');
      rethrow;
    }
  }

  /// Perform tare calibration before training officially starts
  Future<void> performPreTrainingTare() async {
    if (!state.isTrainingActive || state.trainingType != 'taring') {
      throw Exception('Pre-training tare only available during taring mode');
    }

    final currentSession = state.currentSession;
    if (currentSession == null || currentSession.isTareInProgress) {
      return;
    }

    try {
      // Set tare in progress state
      final updatedSession = currentSession.copyWith(isTareInProgress: true);
      state = state.copyWith(currentSession: updatedSession);

      // Send tare command through BLE manager (if available)
      // await _bleManager.sendTareCommand();
      
      // Simulate tare operation
      await Future.delayed(const Duration(milliseconds: 500));

      // Store the current reading as the tare offset
      final tareOffset = currentSession.currentValue;
      
      // Reset tare in progress and set offset to zero out current reading
      final tareCompletedSession = updatedSession.copyWith(
        isTareInProgress: false,
        tareOffset: tareOffset,
        currentValue: 0.0, // Immediately show zero after tare
      );
      
      state = state.copyWith(currentSession: tareCompletedSession);
      
      debugPrint('🎯 [TrainingModeController] Pre-training tare completed - offset: ${tareOffset}kg will be applied to all future readings');
    } catch (e) {
      // Reset tare in progress state on error
      final errorSession = currentSession.copyWith(isTareInProgress: false);
      state = state.copyWith(
        currentSession: errorSession,
        errorMessage: 'Pre-training tare failed: $e',
      );
      debugPrint('❌ [TrainingModeController] Pre-training tare failed: $e');
      rethrow;
    }
  }

  /// Get current force reading for display in taring dialog
  double getCurrentForceReading() {
    return state.currentSession?.currentValue ?? 0.0;
  }

  /// Get the current tare offset
  double getCurrentTareOffset() {
    return state.currentSession?.tareOffset ?? 0.0;
  }

  /// Check if currently in taring mode
  bool get isInTaringMode => state.trainingType == 'taring' && state.isTrainingActive;

  /// Stop training mode
  Future<void> stopTrainingMode({bool force = false}) async {
    debugPrint('🛑 [TrainingModeController] stopTrainingMode() called - force: $force, isTrainingActive: ${state.isTrainingActive}, isStopping: ${state.isStopping}, isBackgroundPaused: ${state.isBackgroundPaused}');
    
    if (!force && (!state.isTrainingActive || state.isStopping)) {
      // Even if state says not active, try to send stop command as a safety measure
      try {
        await _bleManager.sendStopCommand();
      } catch (e) {
        // Handle error silently
      }
      return;
    }

    try {
      state = state.copyWith(isStopping: true, errorMessage: null);

      // Disable notifications and send stop command
      await _bleManager.disableDataStreamNotifications();
      await _bleManager.sendStopCommand();

      // Complete current session and preserve it for save/discard decision
      final currentSession = state.currentSession;
      TrainingSessionEntity? completedSession;
      if (currentSession != null) {
        // Get temporal data blob BEFORE resetting HF service (only for max pull)
        Uint8List? temporalDataBlob;
        if (state.trainingType == 'max_pull') {
          temporalDataBlob = await _hfDataService.getFinalCompressedData();
        }
        
        completedSession = _sessionController.completeSession(currentSession);
        
        // Add temporal data to completed session (only for max pull)
        if (temporalDataBlob != null) {
          completedSession = completedSession.copyWith(temporalDataBlob: temporalDataBlob);
        }
      }

      // Stop timers and cleanup
      _uiManager.stopUiUpdateTimer();
      
      // Reset high-frequency data collection service to clear temporal data for next session
      _hfDataService.reset();
      debugPrint('🧹 [TrainingModeController] HFDataService reset - temporal data cleared for next session');
      
      // Verify reset was successful
      final stats = _hfDataService.getStatistics();
      debugPrint('🔍 [TrainingModeController] Post-reset verification: ${stats['totalSamplesCollected']} samples, ${stats['totalEventsGenerated']} events');

      state = state.copyWith(
        isStopping: false,
        isTrainingActive: false,
        recentDataBuffer: [],
        currentSession: null, // Clear active session
        unsavedSession: completedSession, // Preserve completed session for save/discard
        enduranceTrainingCompleted: false, // Reset completion flag when stopping
      );
      
      // Session preserved for save/discard decision

      // Notify lifecycle manager that training stopped
      final lifecycleManager = ref.read(appLifecycleManagerProvider);
      await lifecycleManager.onTrainingStopped();
    } catch (e) {
      state = state.copyWith(
        isStopping: false,
        errorMessage: 'Failed to stop training: $e',
        enduranceTrainingCompleted: false, // Reset completion flag even on error
      );
    }
  }

  /// Pause max pull training when app goes to background
  Future<void> pauseMaxPullTraining() async {
    if (state.trainingType != 'max_pull' || !state.isTrainingActive) {
      debugPrint('⚠️ [TrainingModeController] pauseMaxPullTraining() only works for active max_pull training');
      return;
    }

    if (state.isBackgroundPaused) {
      debugPrint('⚠️ [TrainingModeController] Training already paused');
      return;
    }

    try {
      // Send stop command to device
      await _bleManager.sendStopCommand();
      
      // Get current data index and pause HF data service
      final currentIndex = _hfDataService.currentIndex;
      _hfDataService.pauseAt(currentIndex);
      
      // Update state to paused
      state = state.copyWith(
        isBackgroundPaused: true,
        pausedDataIndex: currentIndex,
        backgroundTime: DateTime.now(),
      );
      
      debugPrint('⏸️ [TrainingModeController] Max pull training paused at index $currentIndex');
    } catch (e) {
      debugPrint('❌ [TrainingModeController] Failed to pause training: $e');
      state = state.copyWith(errorMessage: 'Failed to pause training: $e');
    }
  }

  /// Resume max pull training when app returns from background
  Future<void> resumeMaxPullTraining(String deviceId) async {
    if (state.trainingType != 'max_pull' || !state.isBackgroundPaused) {
      debugPrint('⚠️ [TrainingModeController] resumeMaxPullTraining() only works for paused max_pull training');
      return;
    }

    try {
      // Check if too much time has passed (30 minutes)
      if (state.backgroundTime != null) {
        final backgroundDuration = DateTime.now().difference(state.backgroundTime!);
        if (backgroundDuration.inMinutes > 30) {
          debugPrint('⏰ [TrainingModeController] Background duration too long (${backgroundDuration.inMinutes}min), not resuming');
          throw Exception('Background duration exceeded 30 minutes');
        }
      }

      // Check device connection
      final deviceState = ref.read(deviceControllerProvider);
      final isDeviceConnected = deviceState.connectedDevices
          .any((device) => device.id == deviceId);

      if (!isDeviceConnected) {
        debugPrint('📱 [TrainingModeController] Device not connected, cannot resume');
        throw Exception('Device not connected');
      }

      // Wait for stability as requested
      await Future.delayed(const Duration(seconds: 1));

      // Re-enable data stream notifications and send start command
      await _bleManager.enableDataStreamNotifications(_handleTrainingData);
      await _bleManager.sendStartCommand();

      // Resume HF data service from next index
      final resumeIndex = (state.pausedDataIndex ?? 0) + 1;
      _hfDataService.resumeFrom(resumeIndex);

      // Update state to active
      state = state.copyWith(
        isBackgroundPaused: false,
        pausedDataIndex: null,
        backgroundTime: null,
        errorMessage: null,
      );

      debugPrint('▶️ [TrainingModeController] Max pull training resumed from index $resumeIndex');
    } catch (e) {
      debugPrint('❌ [TrainingModeController] Failed to resume training: $e');
      
      // Clear pause state on error so UI can decide what to do next
      state = state.copyWith(
        isBackgroundPaused: false,
        pausedDataIndex: null,
        backgroundTime: null,
        errorMessage: 'Failed to resume training: $e',
      );
      
      rethrow; // Let caller handle the error
    }
  }

  /// Check if background pause duration exceeds limit
  bool isBackgroundDurationTooLong() {
    if (!state.isBackgroundPaused || state.backgroundTime == null) {
      return false;
    }
    
    final duration = DateTime.now().difference(state.backgroundTime!);
    return duration.inMinutes > 30;
  }

  /// Pause endurance training when app goes to background
  Future<void> pauseEnduranceTraining() async {
    debugPrint('⏸️ [TrainingModeController] pauseEnduranceTraining() called - trainingType: ${state.trainingType}, isTrainingActive: ${state.isTrainingActive}, isBackgroundPaused: ${state.isBackgroundPaused}');
    
    if (state.trainingType != 'endurance' || !state.isTrainingActive) {
      debugPrint('⚠️ [TrainingModeController] pauseEnduranceTraining() only works for active endurance training');
      return;
    }

    if (state.isBackgroundPaused) {
      debugPrint('⚠️ [TrainingModeController] Endurance training already paused - EXITING to prevent duplicate operations');
      return;
    }

    try {
      debugPrint('⏸️ [TrainingModeController] Starting pause operations...');
      // Send stop command to device (same BLE logic as max pull)
      await _bleManager.sendStopCommand();
      
      // Capture current data and endurance state
      final currentIndex = _hfDataService.currentIndex;
      final currentPhase = _hfDataService.currentEndurancePhase;
      
      // Capture widget state if available
      final widgetState = _captureEnduranceWidgetState();
      
      // Pause HF data service with phase preservation
      _hfDataService.pauseAtWithPhase(currentIndex, currentPhase);
      
      // Update state with all endurance-specific pause data
      state = state.copyWith(
        isBackgroundPaused: true,
        pausedDataIndex: currentIndex,
        backgroundTime: DateTime.now(),
        pausedEndurancePhase: currentPhase,
        pausedRemainingHoldTime: widgetState['remainingHoldTime'],
        pausedRemainingRestTime: widgetState['remainingRestTime'],
        pausedIsInHoldPhase: widgetState['isInHoldPhase'],
        pausedIsInRestPhase: widgetState['isInRestPhase'],
        pausedRestType: widgetState['restType'],
        pausedIsShowingDown: widgetState['isShowingDown'],
        pausedIsPostRestDown: widgetState['isPostRestDown'],
        pausedIsFailedDown: widgetState['isFailedDown'],
        pausedShouldShowInitialPull: widgetState['shouldShowInitialPull'],
        pausedRepStartTriggered: widgetState['repStartTriggered'],
        pausedAnimationState: widgetState['animationState'],
      );
      
      debugPrint('⏸️ [TrainingModeController] Endurance training paused at index $currentIndex, phase: $currentPhase');
    } catch (e) {
      debugPrint('❌ [TrainingModeController] Failed to pause endurance training: $e');
      state = state.copyWith(errorMessage: 'Failed to pause endurance training: $e');
    }
  }

  /// Resume endurance training when app returns from background
  Future<void> resumeEnduranceTraining(String deviceId) async {
    if (state.trainingType != 'endurance' || !state.isBackgroundPaused) {
      debugPrint('⚠️ [TrainingModeController] resumeEnduranceTraining() only works for paused endurance training');
      return;
    }

    try {
      // Same timeout and device validation as max pull
      Duration? backgroundDuration;
      if (state.backgroundTime != null) {
        backgroundDuration = DateTime.now().difference(state.backgroundTime!);
        if (backgroundDuration.inMinutes > 30) {
          debugPrint('⏰ [TrainingModeController] Background duration too long (${backgroundDuration.inMinutes}min), not resuming endurance');
          throw Exception('Background duration exceeded 30 minutes');
        }
      }

      // Same device connection check as max pull
      final deviceState = ref.read(deviceControllerProvider);
      final isDeviceConnected = deviceState.connectedDevices
          .any((device) => device.id == deviceId);

      if (!isDeviceConnected) {
        debugPrint('📱 [TrainingModeController] Device not connected, cannot resume endurance');
        throw Exception('Device not connected');
      }

      // Wait for stability
      await Future.delayed(const Duration(seconds: 1));

      // Same BLE stream re-establishment as max pull (critical fix)
      debugPrint('🔄 [TrainingModeController] Re-establishing BLE data stream...');
      await _bleManager.enableDataStreamNotifications(_handleTrainingData);
      debugPrint('🔄 [TrainingModeController] BLE data stream notifications enabled');
      
      await _bleManager.sendStartCommand();
      debugPrint('🔄 [TrainingModeController] BLE start command sent');

      // Resume HF data service with phase restoration
      final resumeIndex = (state.pausedDataIndex ?? 0) + 1;
      final resumePhase = state.pausedEndurancePhase ?? 'rest';
      debugPrint('🔄 [TrainingModeController] Resuming HF data service from index $resumeIndex, phase: $resumePhase');
      
      // Use resumeFromWithPhase for endurance mode
      _hfDataService.resumeFromWithPhase(resumeIndex, resumePhase);

      // CRITICAL FIX: Reset countdown visibility to ensure force data is not blocked
      ref.read(enduranceCountdownVisibilityProvider.notifier).hideCountdown();
      debugPrint('🔄 [TrainingModeController] Reset endurance countdown visibility');

      // Adjust timer values for elapsed background time before clearing state
      if (backgroundDuration != null) {
        final elapsedSeconds = backgroundDuration.inSeconds;
        debugPrint('⏰ [TrainingModeController] Adjusting timers for ${elapsedSeconds}s background time');
        
        // Adjust remaining timer values by subtracting elapsed background time
        final adjustedHoldTime = math.max(0, (state.pausedRemainingHoldTime ?? 0) - elapsedSeconds);
        final adjustedRestTime = math.max(0, (state.pausedRemainingRestTime ?? 0) - elapsedSeconds);
        
        debugPrint('⏰ [TrainingModeController] Timer adjustment: Hold ${state.pausedRemainingHoldTime}s → ${adjustedHoldTime}s, Rest ${state.pausedRemainingRestTime}s → ${adjustedRestTime}s');
        
        // Update the state with adjusted timer values for the widget to read during restoration
        state = state.copyWith(
          pausedRemainingHoldTime: adjustedHoldTime,
          pausedRemainingRestTime: adjustedRestTime,
        );
        
        // Give the widget a moment to read the adjusted values
        await Future.delayed(const Duration(milliseconds: 100));
      }

      // Clear all endurance pause state
      state = state.copyWith(
        isBackgroundPaused: false,
        pausedDataIndex: null,
        backgroundTime: null,
        pausedEndurancePhase: null,
        pausedRemainingHoldTime: null,
        pausedRemainingRestTime: null,
        pausedIsInHoldPhase: null,
        pausedIsInRestPhase: null,
        pausedRestType: null,
        pausedIsShowingDown: null,
        pausedIsPostRestDown: null,
        pausedIsFailedDown: null,
        pausedShouldShowInitialPull: null,
        pausedRepStartTriggered: null,
        pausedAnimationState: null,
        errorMessage: null,
      );

      debugPrint('▶️ [TrainingModeController] Endurance training resumed from index $resumeIndex');
    } catch (e) {
      debugPrint('❌ [TrainingModeController] Failed to resume endurance training: $e');
      
      // Clear pause state on error so UI can decide what to do next
      state = state.copyWith(
        isBackgroundPaused: false,
        pausedDataIndex: null,
        backgroundTime: null,
        pausedEndurancePhase: null,
        pausedRemainingHoldTime: null,
        pausedRemainingRestTime: null,
        pausedIsInHoldPhase: null,
        pausedIsInRestPhase: null,
        pausedRestType: null,
        pausedIsShowingDown: null,
        pausedIsPostRestDown: null,
        pausedIsFailedDown: null,
        pausedShouldShowInitialPull: null,
        pausedRepStartTriggered: null,
        pausedAnimationState: null,
        errorMessage: 'Failed to resume endurance training: $e',
      );
      
      rethrow; // Let caller handle the error
    }
  }

  /// Capture endurance widget state for pause
  Map<String, dynamic> _captureEnduranceWidgetState() {
    try {
      // Get the captured state from the widget bridge
      final bridge = ref.read(enduranceWidgetStateBridgeProvider.notifier);
      final capturedState = bridge.getCapturedState();
      
      // If we have captured state, return it; otherwise return defaults
      if (capturedState.isNotEmpty) {
        return capturedState;
      }
      
      // Fallback defaults if no state captured
      return {
        'remainingHoldTime': 0,
        'remainingRestTime': 0,
        'isInHoldPhase': false,
        'isInRestPhase': false,
        'restType': 'none',
        'isShowingDown': false,
        'isPostRestDown': false,
        'isFailedDown': false,
        'shouldShowInitialPull': true, // Default to showing initial PULL
        'repStartTriggered': false,
        'animationState': <String, dynamic>{},
      };
    } catch (e) {
      debugPrint('❌ [TrainingModeController] Error capturing widget state: $e');
      // Return safe defaults on error
      return {
        'remainingHoldTime': 0,
        'remainingRestTime': 0,
        'isInHoldPhase': false,
        'isInRestPhase': false,
        'restType': 'none',
        'isShowingDown': false,
        'isPostRestDown': false,
        'isFailedDown': false,
        'shouldShowInitialPull': true,
        'repStartTriggered': false,
        'animationState': <String, dynamic>{},
      };
    }
  }

  /// Restore endurance widget state after resume

  /// Handle incoming training data
  void _handleTrainingData(List<int> data) {
    // LAZY SESSION CREATION: Create session if user starts training (force > threshold)  
    // Extract force value directly from the raw data for threshold check
    if (state.currentSession == null && state.lazySessionDeviceId != null) {
      final rawForce = _dataHandler.extractForceValue(data);
      if (rawForce != null) {
        // Apply tare adjustment (though likely 0 for new sessions)
        const tareOffset = 0.0; // New sessions have no tare
        final currentValue = rawForce - tareOffset;
        
        // Create lazy session if force threshold reached
        _createLazySessionIfNeeded(currentValue);
      }
    }
    
    // Check if we should ignore force data during endurance rest periods
    final shouldIgnoreForceData = state.trainingType == 'endurance' && 
        ref.read(enduranceCountdownVisibilityProvider);
    
    final stateData = TrainingStateData(
      currentSession: state.currentSession,
      isTrainingActive: state.isTrainingActive,
      lastGestureState: state.lastGestureState,
      selectedHand: state.selectedHand,
      trainingType: state.trainingType,
      recentGestureEvents: state.recentGestureEvents,
      currentLeftVoltage: state.currentLeftVoltage,
      currentRightVoltage: state.currentRightVoltage,
      hallTriggered: state.hallTriggered,
      isAutoSwitchingEnabled: state.isAutoSwitchingEnabled,
      recentDataBuffer: state.recentDataBuffer,
      ignoreForceData: shouldIgnoreForceData,
    );
    
    final result = _stateManager.handleTrainingData(
      data: data,
      currentState: stateData,
    );

    if (result != null) {
      // Handle automatic hand switching if needed
      if (result.shouldSwitchHand) {
        _performAutomaticHandSwitch();
      }

      // Update state with processed data
      if (result.currentSession != null) {
        state = state.copyWith(
          currentSession: result.currentSession,
          lastGestureState: result.currentSession!.currentGestureState,
          currentGestureState: result.currentSession!.currentGestureState,
          currentHallSensorState: result.currentHallSensorState,
          recentGestureEvents: result.recentGestureEvents,
          recentDataBuffer: result.recentDataBuffer,
          lastDataReceived: result.lastDataReceived,
          currentLeftVoltage: result.currentLeftVoltage ?? state.currentLeftVoltage,
          currentRightVoltage: result.currentRightVoltage ?? state.currentRightVoltage,
          hallTriggered: result.hallTriggered,
        );
      } else {
        // Even if no session update, still update hall sensor state
        state = state.copyWith(
          currentHallSensorState: result.currentHallSensorState,
          lastDataReceived: result.lastDataReceived,
        );
      }
    }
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

  /// Create lazy session when user first starts training (force above threshold)
  void _createLazySessionIfNeeded(double currentValue) {
    // Only create lazy session if:
    // 1. No current session exists
    // 2. We have lazy session creation data  
    // 3. Force is above meaningful threshold (5.0kg - same as _isForceHigh())
    // 4. Training type is max_pull or playground
    if (state.currentSession == null && 
        state.lazySessionDeviceId != null && 
        state.lazySessionCorrelationId != null &&
        currentValue > 5.0 &&
        (state.trainingType == 'max_pull' || state.trainingType == 'playground')) {
      
      debugPrint('🚀 [TrainingModeController] Creating lazy session - user started training with ${currentValue.toStringAsFixed(2)}kg force');
      
      // Create the session using lifecycle service
      final lazySession = _lifecycleService.createLazySession(
        state.lazySessionDeviceId!, 
        state.lazySessionCorrelationId!
      );
      
      // Initialize endurance session if needed (though unlikely for lazy creation)
      TrainingSessionEntity finalSession = lazySession;
      if (state.trainingType == 'endurance') {
        // This shouldn't happen since endurance creates sessions immediately, but handle it safely
        final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
        final selectedProfile = enduranceProfileState.selectedProfile;
        if (selectedProfile != null) {
          finalSession = _enduranceSessionService.initializeEnduranceSession(
            session: lazySession,
            profile: selectedProfile,
          );
        }
      }
      
      // Update state with the new session and clear lazy creation data
      state = state.copyWith(
        currentSession: finalSession,
        lazySessionDeviceId: null,
        lazySessionCorrelationId: null,
      );
      
      debugPrint('✅ [TrainingModeController] Lazy session created successfully: ${finalSession.sessionId}');
    }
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
    // Collect temporal data for both max_pull and endurance sessions
    // Each mode uses its own compression algorithm
    if (state.trainingType != 'max_pull' && state.trainingType != 'endurance') {
      return null;
    }
    
    return await _hfDataService.getFinalCompressedData();
  }


  /// Complete a rep in endurance training and update counters
  void completeEnduranceRep() {
    final currentSession = state.currentSession;
    if (currentSession == null || state.trainingType != 'endurance') return;

    // CRITICAL: Capture rep numbers BEFORE operations manager increments them
    final currentSetNumber = state.selectedHand == HandSelection.left 
        ? currentSession.leftCurrentSet 
        : currentSession.rightCurrentSet;
    final currentRepNumber = state.selectedHand == HandSelection.left 
        ? currentSession.leftCurrentRep 
        : currentSession.rightCurrentRep;

    final result = _enduranceOpsManager.completeEnduranceRep(
      currentSession: currentSession,
      selectedHand: state.selectedHand,
      ref: ref,
    );

    // NEW: Real-time rep breakdown saving using actual event boundaries and preserved counters
    _saveRepBreakdownRealTime(
      currentSession: result.session,
      selectedHand: state.selectedHand,
      actualSetNumber: currentSetNumber,
      actualRepNumber: currentRepNumber,
    );

    state = state.copyWith(
      currentSession: result.session,
      selectedHand: result.newHand,
      isSkipInProgress: state.isSkipInProgress,
      skipRepTriggered: state.skipRepTriggered,
    );

    if (result.shouldSetCompletionFlag) {
      _handleEnduranceTrainingCompletion();
    }
  }

  /// Skip current endurance rep or rest period based on context
  void skipEnduranceRep() {
    final currentSession = state.currentSession;
    if (currentSession == null || state.trainingType != 'endurance') return;

    final result = _enduranceOpsManager.skipEnduranceRep(
      currentSession: currentSession,
      selectedHand: state.selectedHand,
      isCurrentlySkipInProgress: state.isSkipInProgress,
      ref: ref,
    );

    if (result.shouldTriggerSkip) {
      state = state.copyWith(
        isSkipInProgress: result.isSkipInProgress,
        skipRepTriggered: true,
      );
    }
  }

  /// Reset skip flags after UI has processed the skip
  void resetSkipFlags() {
    state = state.copyWith(
      isSkipInProgress: false,
      skipRepTriggered: false,
    );
  }

  /// Start timing for current rep (called when hold timer begins)
  void startRepTiming() {
    debugPrint('🕒 [RepTiming] startRepTiming() called');
    // Delay the state modification to avoid widget lifecycle conflicts
    Future.microtask(() {
      final currentSession = state.currentSession;
      if (currentSession == null || state.trainingType != 'endurance') {
        debugPrint('🕒 [RepTiming] Cannot start timing - session: ${currentSession?.sessionId}, type: ${state.trainingType}');
        return;
      }

      final updatedSession = _enduranceSessionService.startRepTiming(currentSession);
      state = state.copyWith(currentSession: updatedSession);
      debugPrint('🕒 [RepTiming] Rep timing started at ${updatedSession.currentRepStartTime}');
      
    });
  }

  /// Skip endurance rep atomically (fail + complete in one operation)
  void skipEnduranceRepAtomic() {
    final currentSession = state.currentSession;
    if (currentSession == null || state.trainingType != 'endurance') return;

    final result = _enduranceOpsManager.skipEnduranceRepAtomic(
      currentSession: currentSession,
      selectedHand: state.selectedHand,
      ref: ref,
    );

    state = state.copyWith(
      currentSession: result.session,
      selectedHand: result.newHand,
      isSkipInProgress: state.isSkipInProgress,
      skipRepTriggered: state.skipRepTriggered,
    );

    if (result.shouldSetCompletionFlag) {
      _handleEnduranceTrainingCompletion();
    }
  }

  /// Mark current endurance rep as failed and move to next
  void failEnduranceRep() {
    final currentSession = state.currentSession;
    if (currentSession == null || state.trainingType != 'endurance') return;

    final result = _enduranceOpsManager.failEnduranceRep(
      currentSession: currentSession,
      selectedHand: state.selectedHand,
      ref: ref,
    );

    state = state.copyWith(
      currentSession: result.session,
      selectedHand: result.newHand,
      isSkipInProgress: state.isSkipInProgress,
      skipRepTriggered: state.skipRepTriggered,
    );

    if (result.shouldSetCompletionFlag) {
      _handleEnduranceTrainingCompletion();
    }
  }

  /// Handle completion of endurance training
  void _handleEnduranceTrainingCompletion() async {
    debugPrint('🏁 [TrainingMode] _handleEnduranceTrainingCompletion() called');
    debugPrint('🏁 [TrainingMode] Current state - isBackgroundPaused: ${state.isBackgroundPaused}, trainingType: ${state.trainingType}');
    
    // CRITICAL FIX: Don't complete training if we're in a background pause
    if (state.isBackgroundPaused) {
      debugPrint('🏁 [TrainingMode] SKIPPING completion during background pause - this prevents HF service reset and UI navigation');
      return;
    }
    
    debugPrint('🏁 [TrainingMode] Endurance training completed - setting completion flag');
    
    // Set completion flag immediately
    state = state.copyWith(
      enduranceTrainingCompleted: true,
    );
    
    debugPrint('🏁 [TrainingMode] Completion flag set');
    
    // Complete the session (sets endTime and status) but don't save automatically
    final currentSession = state.currentSession;
    if (currentSession != null && state.trainingType == 'endurance') {
      // Complete the session first (sets endTime and status)
      final completedSession = _sessionController.completeSession(currentSession);
      
      // No temporal data blob needed for endurance sessions (uses per-rep breakdown instead)
      final sessionWithTemporalData = completedSession;
      
      // Update state with completed session
      state = state.copyWith(currentSession: sessionWithTemporalData);
      
      debugPrint('🏁 [TrainingMode] Session completed, user will be navigated to save page');
    }
    
    // Note: Don't stop training or save automatically - let the save page handle it
    debugPrint('🏁 [TrainingMode] Completion handler finished - waiting for user save decision');
  }

  /// Get high frequency data collection service for sample counting
  HighFrequencyDataCollectionService get hfDataCollectionService => _hfDataService;

  /// Check if current endurance training is completed
  bool get isEnduranceTrainingCompleted {
    final currentSession = state.currentSession;
    if (state.trainingType != 'endurance' || currentSession == null) {
      return false;
    }

    return _enduranceOpsManager.isEnduranceTrainingCompleted(
      currentSession: currentSession,
      ref: ref,
    );
  }

  /// Initialize event-based compression for training session
  void initializeEventBasedCompression(String trainingMode) {
    _hfDataService.initialize(trainingMode: trainingMode);
    debugPrint('🎯 [TrainingModeController] Event-based compression initialized for $trainingMode');
  }

  // Manual rest and BLE connection events removed - not used in any training mode

  /// Get high-frequency data service statistics for debugging
  Map<String, dynamic> getHfDataStatistics() {
    return _hfDataService.getStatistics();
  }
  
  // === Endurance Temporal Data Collection Methods ===
  
  /// Update endurance training phase for temporal data collection
  void updateEndurancePhase(String phase) {
    if (state.trainingType == 'endurance') {
      _hfDataService.updateEndurancePhase(phase);
    }
  }
  
  /// Add endurance rep start event
  void addEnduranceRepStartEvent() {
    if (state.trainingType == 'endurance') {
      _hfDataService.addEnduranceRepStart();
      // ✅ NEW: Start collecting rep data for simplified breakdown
      _hfDataService.startRepPullPhase();
    }
  }
  
  /// Add endurance rep success event
  void addEnduranceRepSuccessEvent() {
    if (state.trainingType == 'endurance') {
      debugPrint('🎯 [TrainingModeController] addEnduranceRepSuccessEvent() called');
      _hfDataService.addEnduranceRepSuccess();
      // ✅ NEW: End collecting rep data for simplified breakdown
      _hfDataService.endRepPullPhase();
    }
  }
  
  /// Add endurance rep failed event
  void addEnduranceRepFailedEvent() {
    if (state.trainingType == 'endurance') {
      // 🐛 FIX: Save meaningful rep data BEFORE resetting (if user pulled above 5kg then failed)
      final currentSession = state.currentSession;
      if (currentSession != null) {
        final repData = _hfDataService.getCurrentRepData();
        if (repData.hasMeaningfulData) {
          debugPrint('💾 [RepBreakdown] Failed rep has meaningful data (${repData.maxForce.toStringAsFixed(1)}kg ≥ 5kg) - saving before reset');
          
          // Use current rep/set counters to save the meaningful data
          final currentSetNumber = state.selectedHand == HandSelection.left 
              ? currentSession.leftCurrentSet 
              : currentSession.rightCurrentSet;
          final currentRepNumber = state.selectedHand == HandSelection.left 
              ? currentSession.leftCurrentRep 
              : currentSession.rightCurrentRep;
          
          // Save the meaningful rep data even though it failed
          _saveRepBreakdownRealTime(
            currentSession: currentSession,
            selectedHand: state.selectedHand,
            actualSetNumber: currentSetNumber,
            actualRepNumber: currentRepNumber,
          );
        } else {
          debugPrint('🗑️ [RepBreakdown] Failed rep has no meaningful data - not saving');
        }
      }
      
      _hfDataService.addEnduranceRepFailed();
      // Reset rep data after saving (if needed)
      _hfDataService.resetCurrentRepData();
    }
  }
  
  /// Add endurance rep skip event (during active pull/hold)
  void addEnduranceRepSkipEvent() {
    if (state.trainingType == 'endurance') {
      // 🐛 FIX: Save meaningful rep data BEFORE resetting (if user pulled above 5kg then skipped)
      final currentSession = state.currentSession;
      if (currentSession != null) {
        final repData = _hfDataService.getCurrentRepData();
        if (repData.hasMeaningfulData) {
          debugPrint('💾 [RepBreakdown] Skipped rep has meaningful data (${repData.maxForce.toStringAsFixed(1)}kg ≥ 5kg) - saving before reset');
          
          // Use current rep/set counters to save the meaningful data
          final currentSetNumber = state.selectedHand == HandSelection.left 
              ? currentSession.leftCurrentSet 
              : currentSession.rightCurrentSet;
          final currentRepNumber = state.selectedHand == HandSelection.left 
              ? currentSession.leftCurrentRep 
              : currentSession.rightCurrentRep;
          
          // Save the meaningful rep data even though it was skipped
          _saveRepBreakdownRealTime(
            currentSession: currentSession,
            selectedHand: state.selectedHand,
            actualSetNumber: currentSetNumber,
            actualRepNumber: currentRepNumber,
          );
        } else {
          debugPrint('🗑️ [RepBreakdown] Skipped rep has no meaningful data - not saving');
        }
      }
      
      _hfDataService.addEnduranceRepSkip();
      // Reset rep data after saving (if needed)
      _hfDataService.resetCurrentRepData();
    }
  }
  
  /// Add endurance rep rest skip event (during "RH/LH IN X")
  void addEnduranceRepRestSkipEvent() {
    if (state.trainingType == 'endurance') {
      _hfDataService.addEnduranceRepRestSkip();
    }
  }
  
  /// Add endurance set rest skip event (during "REST X")
  void addEnduranceSetRestSkipEvent() {
    if (state.trainingType == 'endurance') {
      _hfDataService.addEnduranceSetRestSkip();
    }
  }

  /// Get compression preview without actually compressing
  Map<String, dynamic> getCompressionPreview() {
    return _hfDataService.previewCompressionStats();
  }

  /// Save rep breakdown data in real-time (simplified approach)
  Future<void> _saveRepBreakdownRealTime({
    required TrainingSessionEntity currentSession,
    required HandSelection selectedHand,
    required int actualSetNumber,
    required int actualRepNumber,
  }) async {
    try {
      final realTimeService = ref.read(realTimeRepBreakdownServiceProvider);
      
      // Get user ID for the breakdown
      final authState = ref.read(authControllerProvider);
      final userId = authState.user?.id;
      if (userId == null) {
        debugPrint('❌ [RepBreakdown] No user ID available for real-time breakdown');
        return;
      }
      
      // Get current rep data from HF service (simplified approach)
      final repData = _hfDataService.getCurrentRepData();
      
      debugPrint('🔍 [RepBreakdown] Got rep data: ${repData.forceData.length} samples, max: ${repData.maxForce.toStringAsFixed(1)}kg');
      
      // Check if rep has meaningful data before saving (>= 5kg threshold)
      if (!repData.hasMeaningfulData) {
        debugPrint('⚠️ [RepBreakdown] Rep has no meaningful data (max: ${repData.maxForce.toStringAsFixed(1)}kg < 5kg) - not saving');
        return;
      }
      
      // Save the rep breakdown with simplified data
      await realTimeService.saveCompletedRep(
        sessionId: currentSession.sessionId,
        userId: userId,
        hand: selectedHand,
        setNumber: actualSetNumber, // ✅ Use preserved pre-increment value
        repNumber: actualRepNumber, // ✅ Use preserved pre-increment value
        forceData: repData.forceData, // ✅ Simplified: just force values
        maxForce: repData.maxForce, // ✅ Pre-calculated max force
      );
      
      debugPrint('✅ [RepBreakdown] Saved ${selectedHand.name} set $actualSetNumber rep $actualRepNumber (${repData.forceData.length} samples, ${repData.maxForce.toStringAsFixed(1)}kg max)');
      
      // ✅ NEW: Reset rep data after successful save
      _hfDataService.resetCurrentRepData();
    } catch (e) {
      debugPrint('❌ [RepBreakdown] Save failed: $e');
      // Reset rep data even if save failed to prevent data accumulation
      _hfDataService.resetCurrentRepData();
      // Don't throw - rep completion should continue even if breakdown save fails
    }
  }

}
