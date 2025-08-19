import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/training_session_entity.dart';
import '../../domain/entities/device_sleep_state_entity.dart';
import '../../domain/services/training_ble_manager.dart';
import '../../domain/services/training_data_handler.dart';
import '../../domain/services/training_session_controller.dart';
import '../../domain/services/training_ui_manager.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';
import '../../../train/data/services/high_frequency_data_collection_service_v2.dart';
import '../../../train/presentation/controllers/endurance_profile_controller.dart';
import '../../../train/domain/entities/endurance_profile_entity.dart';
import 'device_controller.dart';

part 'training_mode_controller.g.dart';

@riverpod
class TrainingModeController extends _$TrainingModeController {
  late final TrainingBleManager _bleManager;
  late final TrainingDataHandler _dataHandler;
  late final TrainingSessionController _sessionController;
  final TrainingUiManager _uiManager = TrainingUiManager();
  final HighFrequencyDataCollectionServiceV2 _hfDataService = HighFrequencyDataCollectionServiceV2();

  @override
  TrainingModeState build() {
    _bleManager = TrainingBleManager(ref);
    _dataHandler = TrainingDataHandler();
    _sessionController = TrainingSessionController();

    ref.onDispose(() {
      _cleanup();
    });

    return const TrainingModeState();
  }

  /// Initialize lifecycle callbacks when training starts
  void _initializeLifecycleCallbacks() {
    final lifecycleManager = ref.read(appLifecycleManagerProvider);
    lifecycleManager.setCallbacks(
      onResumeTraining: (deviceId) async => await startTrainingMode(deviceId, trainingType: state.trainingType),
      onPauseTraining: () async => await stopTrainingMode(force: true),
      onDeviceSleptWhileInBackground: (deviceId, trainingType) async => await _handleDeviceSleptWhileInBackground(deviceId, trainingType),
    );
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

  /// Start training mode
  Future<void> startTrainingMode(String deviceId, {String trainingType = ''}) async {
    if (state.isTrainingActive || state.isStarting) {
      return;
    }

    final correlationId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      state = state.copyWith(isStarting: true, errorMessage: null);

      // Initialize lifecycle callbacks on first training start
      _initializeLifecycleCallbacks();

      // Ensure device is ready for training
      await _ensureDeviceReady(deviceId);

      // Send start command and create session
      await _bleManager.sendStartCommand();
      var session = _sessionController.createSession(deviceId, correlationId);
      
      // Initialize endurance session progress if training type is endurance
      if (trainingType == 'endurance') {
        final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
        final selectedProfile = enduranceProfileState.selectedProfile;
        
        if (selectedProfile != null) {
          // Get reps for the first set
          final firstSetReps = selectedProfile.setsConfig.isNotEmpty 
              ? selectedProfile.setsConfig.first.reps 
              : 12;
          
          // Initialize progress for hands based on target hands configuration
          int leftCurrentSet, leftCurrentRep, leftTotalSets, leftTotalRepsInCurrentSet;
          int rightCurrentSet, rightCurrentRep, rightTotalSets, rightTotalRepsInCurrentSet;
          
          switch (selectedProfile.targetHands) {
            case TargetHands.left:
              // Only left hand is active
              leftCurrentSet = 1;
              leftCurrentRep = 1;
              leftTotalSets = selectedProfile.sets;
              leftTotalRepsInCurrentSet = firstSetReps;
              // Right hand inactive
              rightCurrentSet = 0;
              rightCurrentRep = 0;
              rightTotalSets = 0;
              rightTotalRepsInCurrentSet = 0;
              break;
            case TargetHands.right:
              // Only right hand is active
              rightCurrentSet = 1;
              rightCurrentRep = 1;
              rightTotalSets = selectedProfile.sets;
              rightTotalRepsInCurrentSet = firstSetReps;
              // Left hand inactive
              leftCurrentSet = 0;
              leftCurrentRep = 0;
              leftTotalSets = 0;
              leftTotalRepsInCurrentSet = 0;
              break;
            case TargetHands.both:
              // Both hands are active with same progress
              leftCurrentSet = 1;
              leftCurrentRep = 1;
              leftTotalSets = selectedProfile.sets;
              leftTotalRepsInCurrentSet = firstSetReps;
              rightCurrentSet = 1;
              rightCurrentRep = 1;
              rightTotalSets = selectedProfile.sets;
              rightTotalRepsInCurrentSet = firstSetReps;
              break;
          }
          
          session = session.copyWith(
            leftCurrentSet: leftCurrentSet,
            leftCurrentRep: leftCurrentRep,
            leftTotalSets: leftTotalSets,
            leftTotalRepsInCurrentSet: leftTotalRepsInCurrentSet,
            rightCurrentSet: rightCurrentSet,
            rightCurrentRep: rightCurrentRep,
            rightTotalSets: rightTotalSets,
            rightTotalRepsInCurrentSet: rightTotalRepsInCurrentSet,
          );
          
          // Set initial hand selection for endurance training
          _setInitialHandSelection(selectedProfile.targetHands);
        }
      }

      // Enable notifications (chart buffer now updates in real-time in _handleTrainingData)
      await _bleManager.enableDataStreamNotifications(_handleTrainingData);

      // Enable auto-switching for max pull training
      final isAutoSwitchingEnabled = trainingType == 'max_pull';

      state = state.copyWith(
        isStarting: false,
        isTrainingActive: true,
        currentSession: session,
        recentDataBuffer: [],
        lastGestureState: 0,
        currentGestureState: 0,
        recentGestureEvents: [],
        trainingType: trainingType,
        isAutoSwitchingEnabled: isAutoSwitchingEnabled,
        lastDataReceived: DateTime.now(),
      );

      // Initialize high-frequency data collection for max pull sessions
      if (trainingType == 'max_pull') {
        _hfDataService.reset();
        debugPrint('🚀 [HFDataCollection] Initialized for max pull session');
      }

      // Notify lifecycle manager that training started
      final lifecycleManager = ref.read(appLifecycleManagerProvider);
      await lifecycleManager.onTrainingStarted(deviceId, trainingType: trainingType);
    } catch (e) {
      state = state.copyWith(
        isStarting: false,
        isTrainingActive: false,
        errorMessage: 'Failed to start training: $e',
      );
    }
  }

  /// Stop training mode
  Future<void> stopTrainingMode({bool force = false}) async {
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

      // Complete current session
      final currentSession = state.currentSession;
      if (currentSession != null) {
        final completedSession =
            _sessionController.completeSession(currentSession);
        state = state.copyWith(currentSession: completedSession);
      }

      // Stop timers and cleanup
      _uiManager.stopUiUpdateTimer();

      state = state.copyWith(
        isStopping: false,
        isTrainingActive: false,
        recentDataBuffer: [],
        currentSession: null, // Clear the session to release memory
        deviceSleepState: null, // Clear sleep state when training is stopped
      );

      // Notify lifecycle manager that training stopped
      final lifecycleManager = ref.read(appLifecycleManagerProvider);
      await lifecycleManager.onTrainingStopped();
    } catch (e) {
      state = state.copyWith(
        isStopping: false,
        errorMessage: 'Failed to stop training: $e',
      );
    }
  }

  /// Handle incoming training data
  void _handleTrainingData(List<int> data) {
    final result = _dataHandler.processTrainingData(
      data,
      state.currentSession,
      state.isTrainingActive,
      state.lastGestureState,
      state.selectedHand,
    );

    if (result != null) {
      final (updatedSession, hallSensorState) = result;
      
      // Add to high-frequency data collection for max pull sessions
      if (updatedSession != null && state.trainingType == 'max_pull') {
        final collected = _hfDataService.addDataPoint(updatedSession.currentValue, state.selectedHand);
        if (collected) {
          final stats = _hfDataService.getStatistics();
          debugPrint('📊 [HFDataCollection] Collected ${updatedSession.currentValue.toStringAsFixed(1)}kg (${state.selectedHand.name}) - ${stats['totalPointsCollected']} total points');
        }
      }
      
      if (updatedSession != null) {
        // Check if gesture events were added to the session (already handled in data handler)
        final gestureEventsAdded = updatedSession.gestureEventTimes.length > 
            (state.currentSession?.gestureEventTimes.length ?? 0);
        final recentGestureEvents = _sessionController.updateRecentGestureEvents(
          state.recentGestureEvents,
          gestureEventsAdded,
          DateTime.now(),
        );

        // Handle automatic hand switching for max pull training
        if (gestureEventsAdded && state.isAutoSwitchingEnabled && state.trainingType == 'max_pull') {
          _performAutomaticHandSwitch();
        }

        // Update L/R max values based on selected hand
        final finalSession = _updateHandMaxValues(updatedSession);

        // Update chart buffer immediately with latest data
        final recentData = _dataHandler.getRecentDataBuffer();
        
        state = state.copyWith(
          currentSession: finalSession,
          lastGestureState: finalSession.currentGestureState, // Use the gesture state from this packet as the "last" for next packet
          currentGestureState: finalSession.currentGestureState,
          currentHallSensorState: hallSensorState,
          recentGestureEvents: recentGestureEvents,
          recentDataBuffer: recentData, // Update chart buffer in real-time
          lastDataReceived: DateTime.now(),
          currentLeftVoltage: finalSession.currentLeftVoltage,
          currentRightVoltage: finalSession.currentRightVoltage,
          hallTriggered: finalSession.hallTriggered,
        );
      } else {
        // Even if no session update, still update hall sensor state
        state = state.copyWith(
          currentHallSensorState: hallSensorState,
          lastDataReceived: DateTime.now(),
        );
      }
    }
  }

  /// Update L/R max values based on selected hand and current value
  TrainingSessionEntity _updateHandMaxValues(TrainingSessionEntity session) {
    final selectedHand = state.selectedHand;
    final currentValue = session.currentValue;
    
    // Only update max values if a hand is selected
    if (selectedHand == HandSelection.left) {
      if (currentValue > session.leftMaxValue) {
        return session.copyWith(leftMaxValue: currentValue);
      }
    } else if (selectedHand == HandSelection.right) {
      if (currentValue > session.rightMaxValue) {
        return session.copyWith(rightMaxValue: currentValue);
      }
    }
    
    return session;
  }

  /// Perform automatic hand switching for max pull training
  void _performAutomaticHandSwitch() {
    final currentHand = state.selectedHand;
    HandSelection newHand;

    // Switch to the opposite hand
    switch (currentHand) {
      case HandSelection.left:
        newHand = HandSelection.right;
        break;
      case HandSelection.right:
        newHand = HandSelection.left;
        break;
      case HandSelection.none:
        // If no hand is selected, start with right hand (matching current default)
        newHand = HandSelection.right;
        break;
    }

    // Update the selected hand in state
    state = state.copyWith(selectedHand: newHand);

    // Log the hand switch for debugging
    debugPrint('🔄 [AutoSwitch] Gesture detected! Switched from ${currentHand.name} to ${newHand.name} hand');
  }

  /// Ensure device is ready for training
  Future<void> _ensureDeviceReady(String deviceId) async {
    if (!state.isConnected || !state.hasCharacteristics) {
      await initializeWithDevice(deviceId);
      if (!state.hasCharacteristics) {
        throw Exception('Training characteristics not available on device');
      }
    }

    if (!_bleManager.hasTrainingCharacteristics()) {
      await _bleManager.initializeBleTestingController(deviceId);

      if (!_bleManager.hasTrainingCharacteristics()) {
        throw Exception(
            'Failed to initialize training characteristics in data source');
      }
    }
  }

  /// Start UI update timer
  void _startUiUpdateTimer() {
    _uiManager.startUiUpdateTimer(() => _updateRecentDataBuffer());
  }

  /// Update recent data buffer for UI display
  void _updateRecentDataBuffer() {
    final recentData = _dataHandler.getRecentDataBuffer();
    if (recentData.isNotEmpty) {
      state = state.copyWith(recentDataBuffer: recentData);
    }
  }

  /// Cleanup resources
  void _cleanup() {
    _bleManager.dispose();
    _uiManager.dispose();
    _dataHandler.clearDataBuffer();

    // Clear all state data
    state = const TrainingModeState();
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  /// Get training session statistics
  TrainingSessionStats? getSessionStats() {
    return _sessionController.getSessionStats(state.currentSession);
  }

  /// Select which hand for max pull tracking
  void selectHand(HandSelection hand) {
    state = state.copyWith(selectedHand: hand);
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

  /// Pause training for navigation (stops data collection but preserves session state)
  Future<void> pauseTrainingForNavigation() async {
    if (!state.isTrainingActive) return;

    try {
      // Send stop command to device to stop data collection
      await _bleManager.sendStopCommand();
      
      // Create sleep state with fixed 150-second timer (2.5 minutes)
      final stopTimestamp = DateTime.now();
      const deviceSleepTimer = Duration(seconds: 150); // Fixed 2.5 minute timer
      final sleepState = DeviceSleepStateCalculations.createInitialState(
        deviceSleepTimer: deviceSleepTimer,
        stopTimestamp: stopTimestamp,
      );
      
      // Disable notifications to save battery
      await _bleManager.disableDataStreamNotifications();
      
      // Stop UI update timer
      _uiManager.stopUiUpdateTimer();
      
      // Mark as paused but keep session data intact
      state = state.copyWith(
        isTrainingActive: false,
        deviceSleepState: sleepState,
        // Keep currentSession and all training data intact
      );
    } catch (e) {
      // Handle error silently but log for debugging
      debugPrint('Failed to pause training: $e');
    }
  }

  /// Resume training from navigation (restarts data collection with preserved session state)
  Future<void> resumeTrainingFromNavigation(String deviceId) async {
    if (state.isTrainingActive || state.currentSession == null) return;

    try {
      // Ensure device is ready
      await _ensureDeviceReady(deviceId);
      
      // Send start command to device to resume data collection
      await _bleManager.sendStartCommand();
      
      // Re-enable notifications
      await _bleManager.enableDataStreamNotifications(_handleTrainingData);
      
      // Restart UI update timer
      _startUiUpdateTimer();
      
      // Mark as active again and clear sleep state
      state = state.copyWith(
        isTrainingActive: true,
        lastDataReceived: DateTime.now(),
        deviceSleepState: null, // Clear sleep state when resuming
      );
    } catch (e) {
      // Handle error silently but log for debugging
      debugPrint('Failed to resume training: $e');
      state = state.copyWith(
        errorMessage: 'Failed to resume training: $e',
      );
    }
  }

  /// Get current device sleep state with real-time calculations
  DeviceSleepState? getCurrentSleepState() {
    final sleepState = state.deviceSleepState;
    if (sleepState == null) return null;
    
    // Calculate current state based on current time
    return sleepState.calculateCurrentState();
  }

  /// Handle device sleep scenario when app was in background too long
  Future<void> _handleDeviceSleptWhileInBackground(String deviceId, String trainingType) async {
    debugPrint('🏥 [DeviceSleep] Device likely went to sleep while app was in background. Training type: $trainingType');
    
    try {
      // Create sleep state to show that device is asleep and back button should be disabled
      final sleepTimestamp = DateTime.now();
      const deviceSleepTimer = Duration(seconds: 150);
      final sleepState = DeviceSleepStateCalculations.createInitialState(
        deviceSleepTimer: deviceSleepTimer,
        stopTimestamp: sleepTimestamp.subtract(deviceSleepTimer), // Set to already expired
      );
      
      // Complete current session since device is no longer responding
      final currentSession = state.currentSession;
      TrainingSessionEntity? completedSession;
      if (currentSession != null) {
        completedSession = _sessionController.completeSession(currentSession);
      }
      
      // Update state to show device is disconnected due to sleep
      state = state.copyWith(
        isTrainingActive: false,
        deviceSleepState: sleepState,
        currentSession: completedSession,
        errorMessage: 'Device went to sleep while app was in background',
      );
      
      // For both max_pull and playground, navigate to add_page
      debugPrint('🏥 [DeviceSleep] $trainingType session - device went to sleep, UI will navigate to add page');
      
    } catch (e) {
      debugPrint('🏥 [DeviceSleep] Error handling device sleep scenario: $e');
      state = state.copyWith(
        errorMessage: 'Failed to handle device sleep scenario: $e',
      );
    }
  }

  /// Get compressed temporal data for max pull sessions
  Future<Uint8List?> getTemporalDataBlob() async {
    if (state.trainingType != 'max_pull') {
      return null;
    }
    
    return await _hfDataService.getFinalCompressedData();
  }

  /// Set initial hand selection for endurance training
  void _setInitialHandSelection(TargetHands targetHands) {
    HandSelection initialHand;
    
    switch (targetHands) {
      case TargetHands.left:
        initialHand = HandSelection.left;
        break;
      case TargetHands.right:
        initialHand = HandSelection.right;
        break;
      case TargetHands.both:
        // For both hands mode, always start with right hand
        initialHand = HandSelection.right;
        break;
    }
    
    state = state.copyWith(selectedHand: initialHand);
  }

  /// Complete a rep in endurance training and update counters
  void completeEnduranceRep() {
    final currentSession = state.currentSession;
    if (currentSession == null || state.trainingType != 'endurance') return;

    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    if (selectedProfile == null) return;

    switch (selectedProfile.targetHands) {
      case TargetHands.left:
        final updatedSession = _completeRepForHand(currentSession, selectedProfile, HandSelection.left);
        state = state.copyWith(currentSession: updatedSession);
        break;
      case TargetHands.right:
        final updatedSession = _completeRepForHand(currentSession, selectedProfile, HandSelection.right);
        state = state.copyWith(currentSession: updatedSession);
        break;
      case TargetHands.both:
        final result = _completeRepForBothHands(currentSession, selectedProfile);
        state = state.copyWith(
          currentSession: result.session,
          selectedHand: result.newHand,
        );
        break;
    }
  }

  /// Complete a rep for a specific hand (left or right only mode)
  TrainingSessionEntity _completeRepForHand(
    TrainingSessionEntity session,
    EnduranceProfileEntity profile,
    HandSelection hand,
  ) {
    if (hand == HandSelection.left) {
      final newLeftRep = session.leftCurrentRep + 1;
      
      // Check if this completes the current set
      if (newLeftRep > session.leftTotalRepsInCurrentSet) {
        // Move to next set
        final newLeftSet = session.leftCurrentSet + 1;
        
        // Check if we have more sets
        if (newLeftSet <= session.leftTotalSets) {
          // Get reps for the new set
          final newSetReps = newLeftSet <= profile.setsConfig.length 
              ? profile.setsConfig[newLeftSet - 1].reps 
              : profile.setsConfig.last.reps;
          
          return session.copyWith(
            leftCurrentSet: newLeftSet,
            leftCurrentRep: 1,
            leftTotalRepsInCurrentSet: newSetReps,
          );
        } else {
          // Training completed - keep current state
          return session;
        }
      } else {
        // Just increment the rep
        return session.copyWith(leftCurrentRep: newLeftRep);
      }
    } else if (hand == HandSelection.right) {
      final newRightRep = session.rightCurrentRep + 1;
      
      // Check if this completes the current set
      if (newRightRep > session.rightTotalRepsInCurrentSet) {
        // Move to next set
        final newRightSet = session.rightCurrentSet + 1;
        
        // Check if we have more sets
        if (newRightSet <= session.rightTotalSets) {
          // Get reps for the new set
          final newSetReps = newRightSet <= profile.setsConfig.length 
              ? profile.setsConfig[newRightSet - 1].reps 
              : profile.setsConfig.last.reps;
          
          return session.copyWith(
            rightCurrentSet: newRightSet,
            rightCurrentRep: 1,
            rightTotalRepsInCurrentSet: newSetReps,
          );
        } else {
          // Training completed - keep current state
          return session;
        }
      } else {
        // Just increment the rep
        return session.copyWith(rightCurrentRep: newRightRep);
      }
    }
    
    return session;
  }

  /// Result class for both hands rep completion
  ({TrainingSessionEntity session, HandSelection newHand}) _completeRepForBothHands(
    TrainingSessionEntity session,
    EnduranceProfileEntity profile,
  ) {
    final currentHand = state.selectedHand;
    
    if (currentHand == HandSelection.right) {
      final newRightRep = session.rightCurrentRep + 1;
      
      // Check if this completes the current rep within the set
      if (newRightRep <= session.rightTotalRepsInCurrentSet) {
        // Just increment the right hand rep, stay on right hand
        return (
          session: session.copyWith(rightCurrentRep: newRightRep),
          newHand: currentHand,
        );
      } else {
        // Completed all reps in this set for right hand
        final newRightSet = session.rightCurrentSet + 1;
        
        // Always switch to left hand after completing a set (even if it's the last set)
        // The left hand will determine if training continues or not
        if (newRightSet <= session.rightTotalSets) {
          // More sets to do, update to next set
          final newSetReps = newRightSet <= profile.setsConfig.length 
              ? profile.setsConfig[newRightSet - 1].reps 
              : profile.setsConfig.last.reps;
          
          return (
            session: session.copyWith(
              rightCurrentSet: newRightSet,
              rightCurrentRep: 1,
              rightTotalRepsInCurrentSet: newSetReps,
            ),
            newHand: HandSelection.left, // Switch to left
          );
        } else {
          // Right hand completed all sets, but still switch to left
          // Left hand might still have sets to complete
          return (
            session: session,
            newHand: HandSelection.left, // Switch to left even after last set
          );
        }
      }
    } else if (currentHand == HandSelection.left) {
      final newLeftRep = session.leftCurrentRep + 1;
      
      // Check if this completes the current rep within the set
      if (newLeftRep <= session.leftTotalRepsInCurrentSet) {
        // Just increment the left hand rep, stay on left hand
        return (
          session: session.copyWith(leftCurrentRep: newLeftRep),
          newHand: currentHand,
        );
      } else {
        // Completed all reps in this set for left hand
        final newLeftSet = session.leftCurrentSet + 1;
        
        // Always switch to right hand after completing a set (even if it's the last set)
        // The right hand will determine if training continues or not
        if (newLeftSet <= session.leftTotalSets) {
          // More sets to do, update to next set
          final newSetReps = newLeftSet <= profile.setsConfig.length 
              ? profile.setsConfig[newLeftSet - 1].reps 
              : profile.setsConfig.last.reps;
          
          return (
            session: session.copyWith(
              leftCurrentSet: newLeftSet,
              leftCurrentRep: 1,
              leftTotalRepsInCurrentSet: newSetReps,
            ),
            newHand: HandSelection.right, // Switch to right
          );
        } else {
          // Left hand completed all sets, but still switch to right
          // Right hand might still have sets to complete
          return (
            session: session,
            newHand: HandSelection.right, // Switch to right even after last set
          );
        }
      }
    }
    
    return (session: session, newHand: currentHand);
  }
}
