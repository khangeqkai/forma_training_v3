import 'dart:async';
import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import 'training_ble_manager.dart';
import 'training_resume_failures.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import '../../presentation/controllers/device_controller.dart';

/// A change to the session state, applied by the caller to the state as it is
/// when the change lands. The services await the device, and the state moves
/// on meanwhile (a hand tapped, a packet): a whole state built before the
/// awaits would write the old one back.
typedef TrainingStatePatch = TrainingModeState Function(TrainingModeState live);

class TrainingPauseResumeService {
  /// Longest pause a max pull can resume from.
  static const Duration maxPullPauseLimit = Duration(minutes: 30);

  /// Longest pause a structured session can resume from.
  static const Duration structuredPauseLimit = Duration(minutes: 10);

  final TrainingBleManager _bleManager;
  final HighFrequencyDataCollectionService _hfDataService;

  TrainingPauseResumeService({
    required TrainingBleManager bleManager,
    required HighFrequencyDataCollectionService hfDataService,
  }) : _bleManager = bleManager,
       _hfDataService = hfDataService;

  /// Pause max pull training when app goes to background
  Future<TrainingStatePatch> pauseMaxPullTraining(TrainingModeState state) async {
    if (state.trainingType != 'max_pull' || !state.isTrainingActive) {
      return (TrainingModeState live) => live;
    }

    if (state.isBackgroundPaused) {
      debugPrint('⚠️ [TrainingPauseResumeService] Training already paused');
      return (TrainingModeState live) => live;
    }

    try {
      // Send stop command to device
      await _bleManager.sendStopCommand();
      
      // Get current data index and pause HF data service
      final currentIndex = _hfDataService.currentIndex;
      _hfDataService.pauseAt(currentIndex);

      final pausedAt = DateTime.now();
      debugPrint('⏸️ [TrainingPauseResumeService] Max pull training paused at index $currentIndex');
      return (TrainingModeState live) => live.copyWith(
            isBackgroundPaused: true,
            backgroundTime: pausedAt,
          );
    } catch (e) {
      debugPrint('❌ [TrainingPauseResumeService] Failed to pause training: $e');
      return (TrainingModeState live) =>
          live.copyWith(errorMessage: 'Failed to pause training: $e');
    }
  }

  /// Resume max pull training when app returns from background
  Future<TrainingStatePatch> resumeMaxPullTraining(
    TrainingModeState state,
    String deviceId,
    void Function(List<int>) handleTrainingData,
    dynamic ref,
  ) async {
    if (state.trainingType != 'max_pull' || !state.isBackgroundPaused) {
      // Restarting nothing would report a resume with no stream
      throw StateError(
          'No paused max pull to resume (type: ${state.trainingType})');
    }

    try {
      // Check if too much time has passed (30 minutes)
      if (state.backgroundTime != null) {
        final backgroundDuration = DateTime.now().difference(state.backgroundTime!);
        if (backgroundDuration.inMinutes > maxPullPauseLimit.inMinutes) {
          debugPrint('⏰ [TrainingPauseResumeService] Background duration too long (${backgroundDuration.inMinutes}min), not resuming');
          throw const TrainingPauseExpired(maxPullPauseLimit);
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

      // Re-enable data stream notifications and send start command
      await _restartStream(deviceId, handleTrainingData);

      // Resume HF data service from next index
      final resumeIndex = (_hfDataService.pausedAtIndex ?? 0) + 1;
      _hfDataService.resumeFrom(resumeIndex);

      debugPrint('▶️ [TrainingPauseResumeService] Max pull training resumed from index $resumeIndex');
      return _resumedPatch;
    } catch (e) {
      debugPrint('❌ [TrainingPauseResumeService] Failed to resume training: $e');
      
      rethrow; // Let caller handle the error
    }
  }

  /// Turn notifications back on and tell the device to stream again.
  /// Throws [TrainingStreamRestartFailed] when a step fails.
  ///
  /// The device's services are read again first: after a reconnect the old
  /// ones belong to a closed link. This also gives the link a moment to
  /// settle, which the device needs after a pause.
  Future<void> _restartStream(
      String deviceId, void Function(List<int>) handleTrainingData) async {
    try {
      await _bleManager.initializeBleTestingController(deviceId);
      await _bleManager.enableDataStreamNotifications(handleTrainingData);
      await _bleManager.sendStartCommand();
    } catch (e) {
      throw TrainingStreamRestartFailed(e);
    }
  }

  static TrainingModeState _resumedPatch(TrainingModeState live) =>
      live.copyWith(
        isBackgroundPaused: false,
        backgroundTime: null,
        errorMessage: null,
      );

  /// Check if background pause duration exceeds limit
  bool isBackgroundDurationTooLong(TrainingModeState state) {
    if (!state.isBackgroundPaused || state.backgroundTime == null) {
      return false;
    }
    
    final duration = DateTime.now().difference(state.backgroundTime!);
    return duration.inMinutes > maxPullPauseLimit.inMinutes;
  }

  /// Pause structured training when app goes to background
  Future<TrainingStatePatch> pauseStructuredTraining(TrainingModeState state) async {
    debugPrint('⏸️ [TrainingPauseResumeService] pauseStructuredTraining() called - trainingType: ${state.trainingType}, isTrainingActive: ${state.isTrainingActive}');

    if (state.trainingType != 'structured_training' || !state.isTrainingActive) {
      debugPrint('⚠️ [TrainingPauseResumeService] pauseStructuredTraining() only works for active structured training');
      return (TrainingModeState live) => live;
    }

    if (state.isBackgroundPaused) {
      debugPrint('⚠️ [TrainingPauseResumeService] Structured training already paused');
      return (TrainingModeState live) => live;
    }

    try {
      debugPrint('⏸️ [TrainingPauseResumeService] Starting pause operations for structured training...');
      // Send stop command to device
      await _bleManager.sendStopCommand();

      // Get current data index
      final currentIndex = _hfDataService.currentIndex;

      // Pause HF data service
      _hfDataService.pauseAt(currentIndex);

      // CRITICAL: Stop per-rep collection and discard partial data
      // When backgrounding mid-rep, we want to discard the incomplete attempt
      _hfDataService.resetForNextRep();

      final pausedAt = DateTime.now();
      debugPrint('⏸️ [TrainingPauseResumeService] Structured training paused at index $currentIndex');
      return (TrainingModeState live) => live.copyWith(
            isBackgroundPaused: true,
            backgroundTime: pausedAt,
          );
    } catch (e) {
      debugPrint('❌ [TrainingPauseResumeService] Failed to pause structured training: $e');
      return (TrainingModeState live) => live.copyWith(
          errorMessage: 'Failed to pause structured training: $e');
    }
  }

  /// Resume structured training when app returns from background
  Future<TrainingStatePatch> resumeStructuredTraining(
    TrainingModeState state,
    String deviceId,
    void Function(List<int>) handleTrainingData,
    dynamic ref,
  ) async {
    if (state.trainingType != 'structured_training' || !state.isBackgroundPaused) {
      // Restarting nothing would report a resume with no stream
      throw StateError(
          'No paused structured session to resume (type: ${state.trainingType})');
    }

    try {
      // Check timeout (10 minutes for structured training)
      if (state.backgroundTime != null) {
        final backgroundDuration = DateTime.now().difference(state.backgroundTime!);
        if (backgroundDuration >= structuredPauseLimit) {
          debugPrint('⏰ [TrainingPauseResumeService] Background duration too long (${backgroundDuration.inMinutes}min), not resuming');
          throw const TrainingPauseExpired(structuredPauseLimit);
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

      // Re-enable data stream notifications and send start command
      debugPrint('🔄 [TrainingPauseResumeService] Re-establishing BLE data stream...');
      await _restartStream(deviceId, handleTrainingData);
      debugPrint('🔄 [TrainingPauseResumeService] BLE data stream restored');

      // NOTE: resetForNextRep() is called during PAUSE (line 147), not here
      // The page will call startRepDataCollection() when user pulls above 2kg

      debugPrint('▶️ [TrainingPauseResumeService] Structured training resumed with fresh data collection');
      return _resumedPatch;
    } catch (e) {
      debugPrint('❌ [TrainingPauseResumeService] Failed to resume structured training: $e');

      // Stay paused: the stream did not restart, so the session must not run
      rethrow;
    }
  }
}