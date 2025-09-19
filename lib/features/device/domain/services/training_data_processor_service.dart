import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import 'training_data_handler.dart';
import 'training_state_manager.dart';
import 'training_lifecycle_service.dart';
import 'endurance_session_service.dart';
import '../../../train/presentation/providers/endurance_session_providers.dart';
import '../../../train/presentation/controllers/endurance_profile_controller.dart';

class TrainingDataProcessorService {
  final TrainingDataHandler _dataHandler;
  final TrainingStateManager _stateManager;
  final TrainingLifecycleService _lifecycleService;
  final EnduranceSessionService _enduranceSessionService;

  TrainingDataProcessorService({
    required TrainingDataHandler dataHandler,
    required TrainingStateManager stateManager,
    required TrainingLifecycleService lifecycleService,
    required EnduranceSessionService enduranceSessionService,
  }) : _dataHandler = dataHandler,
       _stateManager = stateManager,
       _lifecycleService = lifecycleService,
       _enduranceSessionService = enduranceSessionService;

  /// Process incoming training data and handle lazy session creation
  TrainingDataProcessorResult processTrainingData({
    required List<int> data,
    required TrainingModeState state,
    required dynamic ref,
    required void Function() onPerformAutomaticHandSwitch,
  }) {
    // LAZY SESSION CREATION: Create session if user starts training (force > threshold)  
    // Extract force value directly from the raw data for threshold check
    TrainingModeState updatedState = state;
    if (state.currentSession == null && state.lazySessionDeviceId != null) {
      final rawForce = _dataHandler.extractForceValue(data);
      if (rawForce != null) {
        // Apply tare adjustment (though likely 0 for new sessions)
        const tareOffset = 0.0; // New sessions have no tare
        final currentValue = rawForce - tareOffset;
        
        // Create lazy session if force threshold reached
        final lazySessionResult = createLazySessionIfNeeded(currentValue, state, ref);
        if (lazySessionResult != null) {
          updatedState = lazySessionResult;
        }
      }
    }
    
    // Check if we should ignore force data during endurance rest periods
    final shouldIgnoreForceData = state.trainingType == 'endurance' &&
        ref.read(enduranceCountdownVisibilityProvider);

    final stateData = TrainingStateData(
      currentSession: updatedState.currentSession,
      isTrainingActive: updatedState.isTrainingActive,
      lastGestureState: updatedState.currentGestureState, // Use currentGestureState as lastGestureState for edge detection
      selectedHand: updatedState.selectedHand,
      trainingType: updatedState.trainingType,
      recentGestureEvents: updatedState.recentGestureEvents,
      currentLeftVoltage: updatedState.currentLeftVoltage,
      currentRightVoltage: updatedState.currentRightVoltage,
      hallTriggered: updatedState.hallTriggered,
      isAutoSwitchingEnabled: updatedState.isAutoSwitchingEnabled,
      recentDataBuffer: updatedState.recentDataBuffer,
      ignoreForceData: shouldIgnoreForceData,
    );

    final result = _stateManager.handleTrainingData(
      data: data,
      currentState: stateData,
    );

    if (result != null) {
      // Handle automatic hand switching if needed
      if (result.shouldSwitchHand) {
        onPerformAutomaticHandSwitch();
      }

      // Update state with processed data
      if (result.currentSession != null) {
        updatedState = updatedState.copyWith(
          currentSession: result.currentSession,
          lastGestureState: updatedState.currentGestureState, // Keep the previous currentGestureState as lastGestureState
          currentGestureState: result.currentSession!.currentGestureState,
          currentHallSensorState: result.currentHallSensorState,
          recentGestureEvents: result.recentGestureEvents,
          recentDataBuffer: result.recentDataBuffer,
          lastDataReceived: result.lastDataReceived,
          currentLeftVoltage: result.currentLeftVoltage ?? updatedState.currentLeftVoltage,
          currentRightVoltage: result.currentRightVoltage ?? updatedState.currentRightVoltage,
          hallTriggered: result.hallTriggered,
        );
      } else {
        // Even if no session update, still update hall sensor state
        updatedState = updatedState.copyWith(
          currentHallSensorState: result.currentHallSensorState,
          lastDataReceived: result.lastDataReceived,
        );
      }
    }

    return TrainingDataProcessorResult(updatedState: updatedState);
  }

  /// Create lazy session when user first starts training (force above threshold)
  TrainingModeState? createLazySessionIfNeeded(double currentValue, TrainingModeState state, dynamic ref) {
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
      
      debugPrint('🚀 [TrainingDataProcessorService] Creating lazy session - user started training with ${currentValue.toStringAsFixed(2)}kg force');
      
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
      final updatedState = state.copyWith(
        currentSession: finalSession,
        lazySessionDeviceId: null,
        lazySessionCorrelationId: null,
      );
      
      debugPrint('✅ [TrainingDataProcessorService] Lazy session created successfully: ${finalSession.sessionId}');
      return updatedState;
    }
    
    return null;
  }
}

class TrainingDataProcessorResult {
  final TrainingModeState updatedState;

  TrainingDataProcessorResult({
    required this.updatedState,
  });
}