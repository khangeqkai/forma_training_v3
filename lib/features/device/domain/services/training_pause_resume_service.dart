import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import 'training_ble_manager.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import '../../../train/presentation/providers/endurance_session_providers.dart';
import '../../../train/presentation/providers/endurance_widget_state_provider.dart';
import '../../presentation/controllers/device_controller.dart';

class TrainingPauseResumeService {
  final TrainingBleManager _bleManager;
  final HighFrequencyDataCollectionService _hfDataService;

  TrainingPauseResumeService({
    required TrainingBleManager bleManager,
    required HighFrequencyDataCollectionService hfDataService,
  }) : _bleManager = bleManager,
       _hfDataService = hfDataService;

  /// Pause max pull and sustainable force training when app goes to background
  Future<TrainingModeState> pauseMaxPullTraining(TrainingModeState state) async {
    if ((state.trainingType != 'max_pull' && state.trainingType != 'sustainable_force') || !state.isTrainingActive) {
      return state;
    }

    if (state.isBackgroundPaused) {
      debugPrint('⚠️ [TrainingPauseResumeService] Training already paused');
      return state;
    }

    try {
      // Send stop command to device
      await _bleManager.sendStopCommand();
      
      // Get current data index and pause HF data service
      final currentIndex = _hfDataService.currentIndex;
      _hfDataService.pauseAt(currentIndex);
      
      // Update state to paused
      final updatedState = state.copyWith(
        isBackgroundPaused: true,
        pausedDataIndex: currentIndex,
        backgroundTime: DateTime.now(),
      );
      
      debugPrint('⏸️ [TrainingPauseResumeService] Max pull training paused at index $currentIndex');
      return updatedState;
    } catch (e) {
      debugPrint('❌ [TrainingPauseResumeService] Failed to pause training: $e');
      return state.copyWith(errorMessage: 'Failed to pause training: $e');
    }
  }

  /// Resume max pull training when app returns from background
  Future<TrainingModeState> resumeMaxPullTraining(
    TrainingModeState state,
    String deviceId,
    void Function(List<int>) handleTrainingData,
    dynamic ref,
  ) async {
    if ((state.trainingType != 'max_pull' && state.trainingType != 'sustainable_force') || !state.isBackgroundPaused) {
      return state;
    }

    try {
      // Check if too much time has passed (30 minutes)
      if (state.backgroundTime != null) {
        final backgroundDuration = DateTime.now().difference(state.backgroundTime!);
        if (backgroundDuration.inMinutes > 30) {
          debugPrint('⏰ [TrainingPauseResumeService] Background duration too long (${backgroundDuration.inMinutes}min), not resuming');
          throw Exception('Background duration exceeded 30 minutes');
        }
      }

      // Check device connection
      final deviceState = ref.read(deviceControllerProvider);
      final isDeviceConnected = deviceState.connectedDevices
          .any((device) => device.id == deviceId);

      if (!isDeviceConnected) {
        debugPrint('📱 [TrainingPauseResumeService] Device not connected, cannot resume');
        throw Exception('Device not connected');
      }

      // Wait for stability as requested
      await Future.delayed(const Duration(seconds: 1));

      // Re-enable data stream notifications and send start command
      await _bleManager.enableDataStreamNotifications(handleTrainingData);
      await _bleManager.sendStartCommand();

      // Resume HF data service from next index
      final resumeIndex = (state.pausedDataIndex ?? 0) + 1;
      _hfDataService.resumeFrom(resumeIndex);

      // Update state to active
      final updatedState = state.copyWith(
        isBackgroundPaused: false,
        pausedDataIndex: null,
        backgroundTime: null,
        errorMessage: null,
      );

      debugPrint('▶️ [TrainingPauseResumeService] Max pull training resumed from index $resumeIndex');
      return updatedState;
    } catch (e) {
      debugPrint('❌ [TrainingPauseResumeService] Failed to resume training: $e');
      
      rethrow; // Let caller handle the error
    }
  }

  /// Check if background pause duration exceeds limit
  bool isBackgroundDurationTooLong(TrainingModeState state) {
    if (!state.isBackgroundPaused || state.backgroundTime == null) {
      return false;
    }
    
    final duration = DateTime.now().difference(state.backgroundTime!);
    return duration.inMinutes > 30;
  }

  /// Pause endurance training when app goes to background
  Future<TrainingModeState> pauseEnduranceTraining(TrainingModeState state, dynamic ref) async {
    debugPrint('⏸️ [TrainingPauseResumeService] pauseEnduranceTraining() called - trainingType: ${state.trainingType}, isTrainingActive: ${state.isTrainingActive}, isBackgroundPaused: ${state.isBackgroundPaused}');
    
    if (state.trainingType != 'endurance' || !state.isTrainingActive) {
      debugPrint('⚠️ [TrainingPauseResumeService] pauseEnduranceTraining() only works for active endurance training');
      return state;
    }

    if (state.isBackgroundPaused) {
      debugPrint('⚠️ [TrainingPauseResumeService] Endurance training already paused - EXITING to prevent duplicate operations');
      return state;
    }

    try {
      debugPrint('⏸️ [TrainingPauseResumeService] Starting pause operations...');
      // Send stop command to device (same BLE logic as max pull)
      await _bleManager.sendStopCommand();
      
      // Capture current data and endurance state
      final currentIndex = _hfDataService.currentIndex;
      final currentPhase = _hfDataService.currentEndurancePhase;
      
      // Capture widget state if available
      final widgetState = _captureEnduranceWidgetState(ref);
      
      // Pause HF data service with phase preservation
      _hfDataService.pauseAtWithPhase(currentIndex, currentPhase);
      
      // Update state with all endurance-specific pause data
      final updatedState = state.copyWith(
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
      
      debugPrint('⏸️ [TrainingPauseResumeService] Endurance training paused at index $currentIndex, phase: $currentPhase');
      return updatedState;
    } catch (e) {
      debugPrint('❌ [TrainingPauseResumeService] Failed to pause endurance training: $e');
      return state.copyWith(errorMessage: 'Failed to pause endurance training: $e');
    }
  }

  /// Resume endurance training when app returns from background
  Future<TrainingModeState> resumeEnduranceTraining(
    TrainingModeState state,
    String deviceId,
    void Function(List<int>) handleTrainingData,
    dynamic ref,
  ) async {
    if (state.trainingType != 'endurance' || !state.isBackgroundPaused) {
      debugPrint('⚠️ [TrainingPauseResumeService] resumeEnduranceTraining() only works for paused endurance training');
      return state;
    }

    try {
      // Same timeout and device validation as max pull
      Duration? backgroundDuration;
      if (state.backgroundTime != null) {
        backgroundDuration = DateTime.now().difference(state.backgroundTime!);
        if (backgroundDuration.inMinutes > 30) {
          debugPrint('⏰ [TrainingPauseResumeService] Background duration too long (${backgroundDuration.inMinutes}min), not resuming endurance');
          throw Exception('Background duration exceeded 30 minutes');
        }
      }

      // Same device connection check as max pull
      final deviceState = ref.read(deviceControllerProvider);
      final isDeviceConnected = deviceState.connectedDevices
          .any((device) => device.id == deviceId);

      if (!isDeviceConnected) {
        debugPrint('📱 [TrainingPauseResumeService] Device not connected, cannot resume endurance');
        throw Exception('Device not connected');
      }

      // Wait for stability
      await Future.delayed(const Duration(seconds: 1));

      // Same BLE stream re-establishment as max pull (critical fix)
      debugPrint('🔄 [TrainingPauseResumeService] Re-establishing BLE data stream...');
      await _bleManager.enableDataStreamNotifications(handleTrainingData);
      debugPrint('🔄 [TrainingPauseResumeService] BLE data stream notifications enabled');
      
      await _bleManager.sendStartCommand();
      debugPrint('🔄 [TrainingPauseResumeService] BLE start command sent');

      // Resume HF data service with phase restoration
      final resumeIndex = (state.pausedDataIndex ?? 0) + 1;
      final resumePhase = state.pausedEndurancePhase ?? 'rest';
      debugPrint('🔄 [TrainingPauseResumeService] Resuming HF data service from index $resumeIndex, phase: $resumePhase');
      
      // Use resumeFromWithPhase for endurance mode
      _hfDataService.resumeFromWithPhase(resumeIndex, resumePhase);

      // CRITICAL FIX: Reset countdown visibility to ensure force data is not blocked
      ref.read(enduranceCountdownVisibilityProvider.notifier).hideCountdown();
      debugPrint('🔄 [TrainingPauseResumeService] Reset endurance countdown visibility');

      // Adjust timer values for elapsed background time before clearing state
      var updatedState = state;
      if (backgroundDuration != null) {
        final elapsedSeconds = backgroundDuration.inSeconds;
        debugPrint('⏰ [TrainingPauseResumeService] Adjusting timers for ${elapsedSeconds}s background time');
        
        // Adjust remaining timer values by subtracting elapsed background time
        final adjustedHoldTime = math.max(0, (state.pausedRemainingHoldTime ?? 0) - elapsedSeconds);
        final adjustedRestTime = math.max(0, (state.pausedRemainingRestTime ?? 0) - elapsedSeconds);
        
        debugPrint('⏰ [TrainingPauseResumeService] Timer adjustment: Hold ${state.pausedRemainingHoldTime}s → ${adjustedHoldTime}s, Rest ${state.pausedRemainingRestTime}s → ${adjustedRestTime}s');
        
        // Update the state with adjusted timer values for the widget to read during restoration
        updatedState = state.copyWith(
          pausedRemainingHoldTime: adjustedHoldTime,
          pausedRemainingRestTime: adjustedRestTime,
        );
        
        // Give the widget a moment to read the adjusted values
        await Future.delayed(const Duration(milliseconds: 100));
      }

      // Clear all endurance pause state
      final finalState = updatedState.copyWith(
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

      debugPrint('▶️ [TrainingPauseResumeService] Endurance training resumed from index $resumeIndex');
      return finalState;
    } catch (e) {
      debugPrint('❌ [TrainingPauseResumeService] Failed to resume endurance training: $e');
      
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
  Map<String, dynamic> _captureEnduranceWidgetState(dynamic ref) {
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
      debugPrint('❌ [TrainingPauseResumeService] Error capturing widget state: $e');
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

  /// Pause structured training when app goes to background
  Future<TrainingModeState> pauseStructuredTraining(TrainingModeState state) async {
    debugPrint('⏸️ [TrainingPauseResumeService] pauseStructuredTraining() called - trainingType: ${state.trainingType}, isTrainingActive: ${state.isTrainingActive}');

    if (state.trainingType != 'structured_training' || !state.isTrainingActive) {
      debugPrint('⚠️ [TrainingPauseResumeService] pauseStructuredTraining() only works for active structured training');
      return state;
    }

    if (state.isBackgroundPaused) {
      debugPrint('⚠️ [TrainingPauseResumeService] Structured training already paused');
      return state;
    }

    try {
      debugPrint('⏸️ [TrainingPauseResumeService] Starting pause operations for structured training...');
      // Send stop command to device
      await _bleManager.sendStopCommand();

      // Get current data index
      final currentIndex = _hfDataService.currentIndex;

      // Pause HF data service
      _hfDataService.pauseAt(currentIndex);

      // Update state to paused
      final updatedState = state.copyWith(
        isBackgroundPaused: true,
        pausedDataIndex: currentIndex,
        backgroundTime: DateTime.now(),
      );

      debugPrint('⏸️ [TrainingPauseResumeService] Structured training paused at index $currentIndex');
      return updatedState;
    } catch (e) {
      debugPrint('❌ [TrainingPauseResumeService] Failed to pause structured training: $e');
      return state.copyWith(errorMessage: 'Failed to pause structured training: $e');
    }
  }

  /// Resume structured training when app returns from background
  Future<TrainingModeState> resumeStructuredTraining(
    TrainingModeState state,
    String deviceId,
    void Function(List<int>) handleTrainingData,
    dynamic ref,
  ) async {
    if (state.trainingType != 'structured_training' || !state.isBackgroundPaused) {
      debugPrint('⚠️ [TrainingPauseResumeService] resumeStructuredTraining() only works for paused structured training');
      return state;
    }

    try {
      // Check timeout (10 minutes for structured training)
      if (state.backgroundTime != null) {
        final backgroundDuration = DateTime.now().difference(state.backgroundTime!);
        if (backgroundDuration.inMinutes >= 10) {
          debugPrint('⏰ [TrainingPauseResumeService] Background duration too long (${backgroundDuration.inMinutes}min), not resuming');
          throw Exception('Background duration exceeded 10 minutes');
        }
      }

      // Check device connection
      final deviceState = ref.read(deviceControllerProvider);
      final isDeviceConnected = deviceState.connectedDevices
          .any((device) => device.id == deviceId);

      if (!isDeviceConnected) {
        debugPrint('📱 [TrainingPauseResumeService] Device not connected, cannot resume');
        throw Exception('Device not connected');
      }

      // Wait for stability
      await Future.delayed(const Duration(seconds: 1));

      // Re-enable data stream notifications and send start command
      debugPrint('🔄 [TrainingPauseResumeService] Re-establishing BLE data stream...');
      await _bleManager.enableDataStreamNotifications(handleTrainingData);
      await _bleManager.sendStartCommand();
      debugPrint('🔄 [TrainingPauseResumeService] BLE data stream restored');

      // Resume HF data service from same index (don't increment - user restarts same rep)
      final resumeIndex = state.pausedDataIndex ?? 0;
      _hfDataService.resumeFrom(resumeIndex);

      // Update state to active
      final updatedState = state.copyWith(
        isBackgroundPaused: false,
        pausedDataIndex: null,
        backgroundTime: null,
        errorMessage: null,
      );

      debugPrint('▶️ [TrainingPauseResumeService] Structured training resumed from index $resumeIndex');
      return updatedState;
    } catch (e) {
      debugPrint('❌ [TrainingPauseResumeService] Failed to resume structured training: $e');

      // Clear pause state on error
      state.copyWith(
        isBackgroundPaused: false,
        pausedDataIndex: null,
        backgroundTime: null,
        errorMessage: 'Failed to resume structured training: $e',
      );

      rethrow; // Let caller handle the error
    }
  }
}