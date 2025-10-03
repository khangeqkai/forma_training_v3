import 'dart:async';
import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import 'training_ble_manager.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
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
      return state.copyWith(
        isBackgroundPaused: false,
        pausedDataIndex: null,
        backgroundTime: null,
        errorMessage: 'Failed to resume structured training: $e',
      );
    }
  }
}