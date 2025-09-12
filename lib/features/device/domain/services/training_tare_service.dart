import 'dart:async';
import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import 'training_lifecycle_service.dart';

class TrainingTareService {
  final TrainingLifecycleService _lifecycleService;

  TrainingTareService({
    required TrainingLifecycleService lifecycleService,
  }) : _lifecycleService = lifecycleService;

  /// Perform tare calibration during training
  Future<TrainingTareResult> performTareCalibration(TrainingModeState state) async {
    if (!state.isTrainingActive || (state.trainingType != 'max_pull' && state.trainingType != 'playground' && state.trainingType != 'endurance')) {
      throw Exception('Tare only available during active training');
    }

    final currentSession = state.currentSession;
    if (currentSession == null || currentSession.isTareInProgress) {
      return TrainingTareResult(
        session: currentSession,
        errorMessage: null,
      );
    }

    try {
      // Set tare in progress state
      final updatedSession = currentSession.copyWith(isTareInProgress: true);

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
      
      debugPrint('🎯 [TrainingTareService] Tare calibration completed - new cumulative offset: ${newTareOffset}kg (was ${currentSession.tareOffset}kg, added ${currentSession.currentValue}kg)');
      
      return TrainingTareResult(
        session: tareCompletedSession,
        errorMessage: null,
      );
    } catch (e) {
      // Reset tare in progress state on error
      final errorSession = currentSession.copyWith(isTareInProgress: false);
      debugPrint('❌ [TrainingTareService] Tare calibration failed: $e');
      
      return TrainingTareResult(
        session: errorSession,
        errorMessage: 'Tare calibration failed: $e',
      );
    }
  }

  /// Initialize minimal training mode for taring purposes (before actual training starts)
  Future<TrainingModeState> initializeForTaring(
    TrainingModeState state,
    String deviceId,
    void Function(List<int>) handleTrainingData,
    dynamic ref,
  ) async {
    if (state.isTrainingActive || state.isStarting) {
      return state; // Already active or starting
    }

    try {
      final startingState = state.copyWith(
        isStarting: true, 
        errorMessage: null,
        trainingType: 'taring', // Special mode for taring
      );

      // Start minimal training mode just for readings
      final result = await _lifecycleService.startTrainingMode(
        deviceId: deviceId,
        trainingType: 'taring',
        ref: ref,
        onDataReceived: handleTrainingData,
      );

      final completedState = startingState.copyWith(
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

      debugPrint('🎯 [TrainingTareService] Initialized for taring - ready to receive force readings');
      return completedState;
    } catch (e) {
      final errorState = state.copyWith(
        isStarting: false,
        isTrainingActive: false,
        errorMessage: 'Failed to initialize for taring: $e',
      );
      debugPrint('❌ [TrainingTareService] Failed to initialize for taring: $e');
      rethrow;
    }
  }

  /// Perform tare calibration before training officially starts
  Future<TrainingTareResult> performPreTrainingTare(TrainingModeState state) async {
    if (!state.isTrainingActive || state.trainingType != 'taring') {
      throw Exception('Pre-training tare only available during taring mode');
    }

    final currentSession = state.currentSession;
    if (currentSession == null || currentSession.isTareInProgress) {
      return TrainingTareResult(
        session: currentSession,
        errorMessage: null,
      );
    }

    try {
      // Set tare in progress state
      final updatedSession = currentSession.copyWith(isTareInProgress: true);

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
      
      debugPrint('🎯 [TrainingTareService] Pre-training tare completed - offset: ${tareOffset}kg will be applied to all future readings');
      
      return TrainingTareResult(
        session: tareCompletedSession,
        errorMessage: null,
      );
    } catch (e) {
      // Reset tare in progress state on error
      final errorSession = currentSession.copyWith(isTareInProgress: false);
      debugPrint('❌ [TrainingTareService] Pre-training tare failed: $e');
      
      return TrainingTareResult(
        session: errorSession,
        errorMessage: 'Pre-training tare failed: $e',
      );
    }
  }

  /// Get current force reading for display in taring dialog
  double getCurrentForceReading(TrainingModeState state) {
    return state.currentSession?.currentValue ?? 0.0;
  }

  /// Get the current tare offset
  double getCurrentTareOffset(TrainingModeState state) {
    return state.currentSession?.tareOffset ?? 0.0;
  }

  /// Check if currently in taring mode
  bool isInTaringMode(TrainingModeState state) {
    return state.trainingType == 'taring' && state.isTrainingActive;
  }
}

class TrainingTareResult {
  final TrainingSessionEntity? session;
  final String? errorMessage;

  TrainingTareResult({
    required this.session,
    required this.errorMessage,
  });
}