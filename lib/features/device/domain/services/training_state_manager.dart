import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import 'training_data_handler.dart';
import 'training_lifecycle_service.dart';

/// Turns each packet from the device into the next [TrainingModeState]:
/// creates the session lazily, updates it, records high-frequency samples
/// and asks for automatic hand switches.
class TrainingStateManager {
  /// Force a max_pull or playground session must pass before it is created.
  static const double lazySessionThresholdKg = 5.0;

  /// Gesture events kept for the UI.
  static const int recentGestureEventLimit = 20;

  final TrainingDataHandler _dataHandler;
  final TrainingLifecycleService _lifecycleService;
  final HighFrequencyDataCollectionService _hfDataService;

  TrainingStateManager({
    required TrainingDataHandler dataHandler,
    required TrainingLifecycleService lifecycleService,
    required HighFrequencyDataCollectionService hfDataService,
  }) : _dataHandler = dataHandler,
       _lifecycleService = lifecycleService,
       _hfDataService = hfDataService;

  /// Process one packet. Calls [onPerformAutomaticHandSwitch] when a gesture
  /// asks max_pull to switch hands.
  TrainingModeState processTrainingData({
    required List<int> data,
    required TrainingModeState state,
    required void Function() onPerformAutomaticHandSwitch,
  }) {
    var updatedState = _createLazySessionIfNeeded(data, state);
    final previousSession = updatedState.currentSession;

    final result = _dataHandler.processTrainingData(
      data,
      previousSession,
      updatedState.isTrainingActive,
      // The previous packet's gesture, for edge detection
      updatedState.currentGestureState,
      updatedState.selectedHand,
      trainingType: updatedState.trainingType,
      pendingTareOffset: updatedState.pendingTareOffset,
    );

    if (result == null) return updatedState;

    final (processedSession, hallSensorState) = result;
    final now = DateTime.now();

    if (processedSession == null) {
      // No session yet (max pull and playground start without one): the
      // reading still reaches the state, so it can be shown and tared
      return updatedState.copyWith(
        currentHallSensorState: hallSensorState,
        recentDataBuffer: _dataHandler.getRecentDataBuffer(),
        lastDataReceived: now,
      );
    }

    _recordHighFrequencySample(processedSession, updatedState);

    // The counter, not the list: the list drops events older than ten
    // minutes in the same step it adds one, so its length stops growing
    final gestureEventsAdded = processedSession.totalGestureEvents >
        (previousSession?.totalGestureEvents ?? 0);

    // Handle automatic hand switching for max pull training
    if (gestureEventsAdded &&
        updatedState.isAutoSwitchingEnabled &&
        updatedState.trainingType == 'max_pull') {
      onPerformAutomaticHandSwitch();
    }

    final session = updateHandMaxValues(processedSession, updatedState.selectedHand);

    return updatedState.copyWith(
      currentSession: session,
      lastGestureState: updatedState.currentGestureState,
      currentGestureState: session.currentGestureState,
      currentHallSensorState: hallSensorState,
      recentGestureEvents: gestureEventsAdded
          ? _withGestureEvent(updatedState.recentGestureEvents, now)
          : updatedState.recentGestureEvents,
      recentDataBuffer: _dataHandler.getRecentDataBuffer(),
      lastDataReceived: now,
      currentLeftVoltage: session.currentLeftVoltage,
      currentRightVoltage: session.currentRightVoltage,
      hallTriggered: session.hallTriggered,
    );
  }

  /// max_pull and playground start without a session; create it when the
  /// user first pulls above [lazySessionThresholdKg].
  TrainingModeState _createLazySessionIfNeeded(List<int> data, TrainingModeState state) {
    final deviceId = state.lazySessionDeviceId;
    if (state.currentSession != null ||
        deviceId == null ||
        state.lazySessionCorrelationId == null ||
        (state.trainingType != 'max_pull' && state.trainingType != 'playground')) {
      return state;
    }

    // The reading as shown: a tare taken before the session counts
    final raw = _dataHandler.extractForceValue(data);
    if (raw == null) return state;
    final force = raw - state.pendingTareOffset;
    if (force <= lazySessionThresholdKg) return state;

    debugPrint('🚀 [TrainingStateManager] Creating lazy session - user started training with ${force.toStringAsFixed(2)}kg force');
    final session = _lifecycleService
        .createSession(deviceId)
        .copyWith(tareOffset: state.pendingTareOffset);
    debugPrint('✅ [TrainingStateManager] Lazy session created successfully: ${session.sessionId}');

    return state.copyWith(
      currentSession: session,
      lazySessionDeviceId: null,
      lazySessionCorrelationId: null,
      pendingTareOffset: 0.0,
    );
  }

  /// Add the sample to high-frequency collection (max pull and structured
  /// training, only while training is active).
  void _recordHighFrequencySample(TrainingSessionEntity session, TrainingModeState state) {
    if (state.trainingType != 'max_pull' && state.trainingType != 'structured_training') {
      return;
    }

    if (!state.isTrainingActive) {
      debugPrint('🚫 [TrainingStateManager] Skipping HF data collection - training inactive (${session.currentValue.toStringAsFixed(1)}kg, trainingType: ${state.trainingType})');
      return;
    }

    final eventsGenerated = _hfDataService.addDataPoint(
      session.currentValue,
      state.selectedHand,
    );
    if (eventsGenerated > 0) {
      debugPrint('🎯 [TrainingStateManager] Generated $eventsGenerated events for sample');
    }
  }

  List<DateTime> _withGestureEvent(List<DateTime> events, DateTime timestamp) {
    final updated = [...events, timestamp];
    if (updated.length > recentGestureEventLimit) {
      updated.removeAt(0);
    }
    return updated;
  }

  /// Update L/R max values based on selected hand and current value
  TrainingSessionEntity updateHandMaxValues(
    TrainingSessionEntity session,
    HandSelection selectedHand,
  ) {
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

  /// Get automatic hand switch result
  HandSelection getNextHandForAutoSwitch(HandSelection currentHand) {
    switch (currentHand) {
      case HandSelection.left:
        return HandSelection.right;
      case HandSelection.right:
        return HandSelection.left;
      case HandSelection.none:
        // If no hand is selected, start with right hand (matching current default)
        return HandSelection.right;
    }
  }
}
