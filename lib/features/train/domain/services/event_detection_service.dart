import 'package:flutter/foundation.dart';
import '../entities/training_event_entity.dart';
import 'training_state_machine.dart';
import '../../../device/domain/entities/training_session_entity.dart';

/// Service for automatic event detection during training sessions
/// Integrates with the training state machine to generate events based on force data and app state
class EventDetectionService {
  final TrainingStateMachine _stateMachine = TrainingStateMachine();
  
  // Configuration parameters
  double _forceThreshold = 5.0; // kg
  Duration _restDetectionDuration = const Duration(seconds: 1);
  
  // Previous data point for delta calculations
  double _previousForce = 0.0;
  HandSelection _previousHand = HandSelection.none;
  int _currentSampleIndex = 0;
  
  // App lifecycle state tracking
  bool _isAppPaused = false;
  
  /// Initialize the event detection service for a training session
  void initialize({
    required String trainingMode,
    double forceThreshold = 5.0,
    Duration restDetectionDuration = const Duration(seconds: 1),
  }) {
    _forceThreshold = forceThreshold;
    _restDetectionDuration = restDetectionDuration;
    _stateMachine.reset();
    _previousForce = 0.0;
    _previousHand = HandSelection.none;
    _currentSampleIndex = 0;
    _isAppPaused = false;
    
    debugPrint('🎯 [EventDetection] Initialized for $trainingMode mode, threshold: ${forceThreshold}kg');
  }
  
  /// Process new force data and detect events
  /// Returns list of events to be recorded for this data point
  List<TrainingEventEntity> processForceData({
    required double force,
    required HandSelection hand,
    required String trainingMode,
    required DateTime timestamp,
    bool isManualRest = false,
  }) {
    // Create state context
    final context = TrainingStateContext(
      trainingMode: trainingMode,
      currentForce: force,
      previousForce: _previousForce,
      currentHand: hand,
      currentSampleIndex: _currentSampleIndex,
      timestamp: timestamp,
      isManualRest: isManualRest,
      isAppPaused: _isAppPaused,
      forceThreshold: _forceThreshold,
      restDetectionDuration: _restDetectionDuration,
    );
    
    // Generate initial hand selection event on first data point
    final extraEvents = <TrainingEventEntity>[];
    if (_currentSampleIndex == 0 && hand != HandSelection.none) {
      final payload = switch (hand) {
        HandSelection.left => 0,
        HandSelection.right => 1,
        HandSelection.none => -1, // This case shouldn't happen due to the check above
      };
      
      if (payload >= 0) {
        extraEvents.add(TrainingEventEntity(
          eventId: 8, // HAND_SWITCH
          sampleIndex: _currentSampleIndex,
          payload: payload,
          timestamp: timestamp,
        ));
        debugPrint('🤲 [EventDetection] Generated initial hand selection: ${hand.name}');
      }
    }
    
    // Process through state machine
    final result = _stateMachine.processData(context);
    
    // Update tracking variables
    _previousForce = force;
    _previousHand = hand;
    _currentSampleIndex++;
    
    // Log state changes for debugging
    if (result.eventsToGenerate.isNotEmpty) {
      final eventNames = result.eventsToGenerate
          .map((e) => TrainingEventRegistry.getEventType(e.eventId)?.name ?? 'Unknown')
          .join(', ');
      debugPrint('🔥 [EventDetection] Generated events: $eventNames (State: ${_stateMachine.stateDisplayName})');
    }
    
    // Combine initial events with state machine events
    final allEvents = [...extraEvents, ...result.eventsToGenerate];
    return allEvents;
  }
  
  /// Handle hand selection changes
  /// Returns HAND_SWITCH event if hand actually changed
  List<TrainingEventEntity> processHandChange({
    required HandSelection newHand,
    required DateTime timestamp,
  }) {
    if (newHand != _previousHand && newHand != HandSelection.none) {
      final payload = switch (newHand) {
        HandSelection.left => HandSelectionPayload.left,
        HandSelection.right => HandSelectionPayload.right,
        HandSelection.none => HandSelectionPayload.none,
      };
      
      debugPrint('👋 [EventDetection] Hand switch detected: ${_previousHand.name} → ${newHand.name}');
      
      return [
        TrainingEventEntity(
          eventId: 8, // HAND_SWITCH
          sampleIndex: _currentSampleIndex,
          payload: payload,
          timestamp: timestamp,
        )
      ];
    }
    
    return [];
  }
  
  /// Handle manual rest start/end
  List<TrainingEventEntity> processManualRest({
    required bool isStartingRest,
    required DateTime timestamp,
  }) {
    if (isStartingRest) {
      debugPrint('😴 [EventDetection] Manual rest started');
      return [
        TrainingEventEntity(
          eventId: 6, // REST_START
          sampleIndex: _currentSampleIndex,
          timestamp: timestamp,
        )
      ];
    } else {
      debugPrint('⚡ [EventDetection] Manual rest ended');
      return [
        TrainingEventEntity(
          eventId: 7, // REST_END
          sampleIndex: _currentSampleIndex,
          timestamp: timestamp,
        )
      ];
    }
  }
  
  /// Handle app lifecycle changes
  List<TrainingEventEntity> processAppLifecycleChange({
    required String lifecycleState,
    required DateTime timestamp,
  }) {
    final events = <TrainingEventEntity>[];
    
    switch (lifecycleState.toLowerCase()) {
      case 'paused':
      case 'inactive':
      case 'detached':
        if (!_isAppPaused) {
          _isAppPaused = true;
          events.add(TrainingEventEntity(
            eventId: 100, // SESSION_PAUSE
            sampleIndex: _currentSampleIndex,
            timestamp: timestamp,
          ));
          debugPrint('⏸️ [EventDetection] Session paused - app lifecycle: $lifecycleState');
        }
        break;
        
      case 'resumed':
        if (_isAppPaused) {
          _isAppPaused = false;
          events.add(TrainingEventEntity(
            eventId: 101, // SESSION_RESUME
            sampleIndex: _currentSampleIndex,
            timestamp: timestamp,
          ));
          debugPrint('▶️ [EventDetection] Session resumed - app active');
        }
        break;
        
      case 'hidden':
        // Handle if needed for specific platforms
        break;
    }
    
    return events;
  }
  
  /// Handle BLE connection state changes
  List<TrainingEventEntity> processBleConnectionChange({
    required bool isConnected,
    required DateTime timestamp,
  }) {
    final events = <TrainingEventEntity>[];
    
    if (!isConnected && !_isAppPaused) {
      // BLE disconnected during active session
      _isAppPaused = true;
      events.add(TrainingEventEntity(
        eventId: 100, // SESSION_PAUSE
        sampleIndex: _currentSampleIndex,
        timestamp: timestamp,
      ));
      debugPrint('📡❌ [EventDetection] Session paused - BLE disconnected');
    } else if (isConnected && _isAppPaused) {
      // BLE reconnected
      _isAppPaused = false;
      events.add(TrainingEventEntity(
        eventId: 101, // SESSION_RESUME
        sampleIndex: _currentSampleIndex,
        timestamp: timestamp,
      ));
      debugPrint('📡✅ [EventDetection] Session resumed - BLE reconnected');
    }
    
    return events;
  }
  
  /// Force completion of current set (endurance mode)
  List<TrainingEventEntity> forceSetCompletion({
    required DateTime timestamp,
  }) {
    debugPrint('🏁 [EventDetection] Force set completion');
    return [
      TrainingEventEntity(
        eventId: 5, // SET_COMPLETE
        sampleIndex: _currentSampleIndex,
        timestamp: timestamp,
      )
    ];
  }
  
  /// Force completion of current rep (endurance mode)
  List<TrainingEventEntity> forceRepCompletion({
    required DateTime timestamp,
    required bool successful,
  }) {
    final eventId = successful ? 3 : 9; // REP_COMPLETE or REP_FAILED
    final eventName = successful ? 'REP_COMPLETE' : 'REP_FAILED';
    
    debugPrint('🎯 [EventDetection] Force rep completion: $eventName');
    return [
      TrainingEventEntity(
        eventId: eventId,
        sampleIndex: _currentSampleIndex,
        timestamp: timestamp,
      )
    ];
  }
  
  /// Get current state machine information
  TrainingStateInfo get currentStateInfo {
    return TrainingStateInfo(
      state: _stateMachine.currentState,
      stateDisplayName: _stateMachine.stateDisplayName,
      isActivelyTraining: _stateMachine.isActivelyTraining,
      isResting: _stateMachine.isResting,
      timeSinceLastStateChange: _stateMachine.timeSinceLastStateChange,
      currentSampleIndex: _currentSampleIndex,
    );
  }
  
  /// Update configuration during session
  void updateConfiguration({
    double? forceThreshold,
    Duration? restDetectionDuration,
  }) {
    if (forceThreshold != null) {
      _forceThreshold = forceThreshold;
      debugPrint('⚙️ [EventDetection] Updated force threshold: ${forceThreshold}kg');
    }
    
    if (restDetectionDuration != null) {
      _restDetectionDuration = restDetectionDuration;
      debugPrint('⚙️ [EventDetection] Updated rest detection duration: ${restDetectionDuration.inSeconds}s');
    }
  }
  
  /// Reset for new session
  void reset() {
    _stateMachine.reset();
    _previousForce = 0.0;
    _previousHand = HandSelection.none;
    _currentSampleIndex = 0;
    _isAppPaused = false;
    debugPrint('🔄 [EventDetection] Service reset for new session');
  }
  
  /// Get statistics for debugging
  Map<String, dynamic> getStatistics() {
    return {
      'currentState': _stateMachine.currentState.name,
      'stateDisplayName': _stateMachine.stateDisplayName,
      'isActivelyTraining': _stateMachine.isActivelyTraining,
      'isResting': _stateMachine.isResting,
      'currentSampleIndex': _currentSampleIndex,
      'forceThreshold': _forceThreshold,
      'restDetectionDuration': _restDetectionDuration.inSeconds,
      'isAppPaused': _isAppPaused,
      'timeSinceLastStateChange': _stateMachine.timeSinceLastStateChange?.inSeconds,
    };
  }
}

/// Information about current training state
class TrainingStateInfo {
  final TrainingSessionState state;
  final String stateDisplayName;
  final bool isActivelyTraining;
  final bool isResting;
  final Duration? timeSinceLastStateChange;
  final int currentSampleIndex;
  
  const TrainingStateInfo({
    required this.state,
    required this.stateDisplayName,
    required this.isActivelyTraining,
    required this.isResting,
    required this.timeSinceLastStateChange,
    required this.currentSampleIndex,
  });
  
  /// Convert to map for debugging
  Map<String, dynamic> toMap() {
    return {
      'state': state.name,
      'stateDisplayName': stateDisplayName,
      'isActivelyTraining': isActivelyTraining,
      'isResting': isResting,
      'timeSinceLastStateChange': timeSinceLastStateChange?.inSeconds,
      'currentSampleIndex': currentSampleIndex,
    };
  }
}