import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import 'training_data_handler.dart';
import 'training_session_controller.dart';
/// Current training state for processing
class TrainingStateData {
  final TrainingSessionEntity? currentSession;
  final bool isTrainingActive;
  final int lastGestureState;
  final HandSelection selectedHand;
  final String trainingType;
  final List<DateTime> recentGestureEvents;
  final double? currentLeftVoltage;
  final double? currentRightVoltage;
  final bool hallTriggered;
  final bool isAutoSwitchingEnabled;
  final List<double> recentDataBuffer;
  final bool ignoreForceData;

  const TrainingStateData({
    required this.currentSession,
    required this.isTrainingActive,
    required this.lastGestureState,
    required this.selectedHand,
    required this.trainingType,
    required this.recentGestureEvents,
    required this.currentLeftVoltage,
    required this.currentRightVoltage,
    required this.hallTriggered,
    required this.isAutoSwitchingEnabled,
    required this.recentDataBuffer,
    required this.ignoreForceData,
  });
}

/// Service for managing training state updates and data processing
class TrainingStateManager {
  final TrainingDataHandler _dataHandler;
  final TrainingSessionController _sessionController;
  final HighFrequencyDataCollectionService _hfDataService;
  final List<DateTime> _bleDataTimes = []; // ULTRA DEBUG: Track BLE input frequency
  
  TrainingStateManager({
    required TrainingDataHandler dataHandler,
    required TrainingSessionController sessionController,
    required HighFrequencyDataCollectionService hfDataService,
  }) : _dataHandler = dataHandler,
       _sessionController = sessionController,
       _hfDataService = hfDataService;

  /// Process incoming training data and return updated state components
  ({
    TrainingSessionEntity? currentSession,
    int currentHallSensorState,
    List<DateTime> recentGestureEvents,
    List<double> recentDataBuffer,
    DateTime lastDataReceived,
    double? currentLeftVoltage,
    double? currentRightVoltage,
    bool hallTriggered,
    bool shouldSwitchHand,
  })? handleTrainingData({
    required List<int> data,
    required TrainingStateData currentState,
  }) {
    // ULTRA DEBUG: Track raw BLE data frequency at the source
    _bleDataTimes.add(DateTime.now());
    while (_bleDataTimes.length > 60) {
      _bleDataTimes.removeAt(0);
    }
    
    if (_bleDataTimes.length == 60) {
      final duration = DateTime.now().difference(_bleDataTimes.first).inMilliseconds;
      final rawRate = (59 * 1000.0 / duration);
      debugPrint('🔥 [TrainingStateManager] RAW BLE CALL RATE: ${rawRate.toStringAsFixed(1)}Hz');
    }
    final result = _dataHandler.processTrainingData(
      data,
      currentState.currentSession,
      currentState.isTrainingActive,
      currentState.lastGestureState,
      currentState.selectedHand,
      ignoreForceData: currentState.ignoreForceData,
    );

    if (result == null) return null;

    final (updatedSession, hallSensorState) = result;
    bool shouldSwitchHand = false;
    
    if (updatedSession != null) {
      // Add to high-frequency data collection with event detection (only when training is active)
      if (currentState.isTrainingActive && 
          (currentState.trainingType == 'max_pull' || currentState.trainingType == 'endurance')) {
        
        // ULTRA DEBUG: Track BLE data input rate
        _bleDataTimes.add(DateTime.now());
        while (_bleDataTimes.length > 60) {
          _bleDataTimes.removeAt(0);
        }
        
        final eventsGenerated = _hfDataService.addDataPoint(
          updatedSession.currentValue, 
          currentState.selectedHand,
        );
        
        // Log BLE data rate every 60 samples
        if (_bleDataTimes.length == 60) {
          final duration = DateTime.now().difference(_bleDataTimes.first).inMilliseconds;
          final bleRate = (59 * 1000.0 / duration);
          debugPrint('📡 [TrainingStateManager] BLE INPUT RATE: ${bleRate.toStringAsFixed(1)}Hz');
        }
        
        // Log event generation for debugging
        if (eventsGenerated > 0) {
          debugPrint('🎯 [TrainingStateManager] Generated $eventsGenerated events for sample');
        }
      } else if (!currentState.isTrainingActive && 
                 (currentState.trainingType == 'max_pull' || currentState.trainingType == 'endurance')) {
        // Debug: Log when we skip data collection due to inactive training
        debugPrint('🚫 [TrainingStateManager] Skipping HF data collection - training inactive (${updatedSession.currentValue.toStringAsFixed(1)}kg)');
      }
      
      // Check if gesture events were added to the session
      final gestureEventsAdded = updatedSession.gestureEventTimes.length > 
          (currentState.currentSession?.gestureEventTimes.length ?? 0);
          
      final recentGestureEvents = _sessionController.updateRecentGestureEvents(
        currentState.recentGestureEvents,
        gestureEventsAdded,
        DateTime.now(),
      );

      // Handle automatic hand switching for max pull training
      if (gestureEventsAdded && 
          currentState.isAutoSwitchingEnabled && 
          currentState.trainingType == 'max_pull') {
        shouldSwitchHand = true;
      }

      // Update L/R max values based on selected hand
      final finalSession = updateHandMaxValues(updatedSession, currentState.selectedHand);

      // Update chart buffer immediately with latest data
      final recentData = _dataHandler.getRecentDataBuffer();
      
      return (
        currentSession: finalSession,
        currentHallSensorState: hallSensorState,
        recentGestureEvents: recentGestureEvents,
        recentDataBuffer: recentData,
        lastDataReceived: DateTime.now(),
        currentLeftVoltage: finalSession.currentLeftVoltage,
        currentRightVoltage: finalSession.currentRightVoltage,
        hallTriggered: finalSession.hallTriggered,
        shouldSwitchHand: shouldSwitchHand,
      );
    } else {
      // Even if no session update, still update hall sensor state
      return (
        currentSession: null,
        currentHallSensorState: hallSensorState,
        recentGestureEvents: currentState.recentGestureEvents,
        recentDataBuffer: currentState.recentDataBuffer,
        lastDataReceived: DateTime.now(),
        currentLeftVoltage: currentState.currentLeftVoltage,
        currentRightVoltage: currentState.currentRightVoltage,
        hallTriggered: currentState.hallTriggered,
        shouldSwitchHand: false,
      );
    }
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