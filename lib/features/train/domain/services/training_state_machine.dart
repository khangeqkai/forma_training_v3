import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';
import '../entities/training_event_entity.dart';
import '../../../device/domain/entities/training_session_entity.dart';

part 'training_state_machine.freezed.dart';

/// Training session states for the universal state machine
enum TrainingSessionState {
  idle,
  setActive,
  repActive,
  pulling,
  restManual,
  restAuto,
  sessionPaused,
}

/// State transition result with events to generate
@freezed
class StateTransitionResult with _$StateTransitionResult {
  const factory StateTransitionResult({
    required TrainingSessionState newState,
    required List<TrainingEventEntity> eventsToGenerate,
    @Default(false) bool shouldSwitchHand,
    String? stateMessage,
  }) = _StateTransitionResult;
}

/// Current state context for decision making
@freezed
class TrainingStateContext with _$TrainingStateContext {
  const factory TrainingStateContext({
    required String trainingMode,
    required double currentForce,
    required double previousForce,
    required HandSelection currentHand,
    required int currentSampleIndex,
    required DateTime timestamp,
    @Default(false) bool isManualRest,
    @Default(false) bool isAppPaused,
    @Default(5.0) double forceThreshold,
    @Default(Duration(seconds: 1)) Duration restDetectionDuration,
  }) = _TrainingStateContext;
}

/// Universal training state machine for all training modes
class TrainingStateMachine {
  TrainingSessionState _currentState = TrainingSessionState.idle;
  DateTime? _lastStateChangeTime;
  DateTime? _lastForceAboveThreshold;
  DateTime? _restStartTime;
  double _lastSignificantForce = 0.0;
  
  /// Get current state
  TrainingSessionState get currentState => _currentState;
  
  /// Get time since last state change
  Duration? get timeSinceLastStateChange {
    if (_lastStateChangeTime == null) return null;
    return DateTime.now().difference(_lastStateChangeTime!);
  }
  
  /// Process new data and determine state transitions
  StateTransitionResult processData(TrainingStateContext context) {
    final events = <TrainingEventEntity>[];
    TrainingSessionState newState = _currentState;
    bool shouldSwitchHand = false;
    String? stateMessage;
    
    // Handle app lifecycle events first
    if (context.isAppPaused && _currentState != TrainingSessionState.sessionPaused) {
      newState = TrainingSessionState.sessionPaused;
      events.add(_createEvent(100, context.currentSampleIndex, context.timestamp)); // SESSION_PAUSE
      stateMessage = 'Session paused - app backgrounded';
    } else if (!context.isAppPaused && _currentState == TrainingSessionState.sessionPaused) {
      // Resume to previous state (simplified to idle for now)
      newState = TrainingSessionState.idle;
      events.add(_createEvent(101, context.currentSampleIndex, context.timestamp)); // SESSION_RESUME
      
      // Add REST_DURATION event if pause was significant
      final pauseDuration = timeSinceLastStateChange;
      if (pauseDuration != null && pauseDuration.inSeconds >= 1) {
        events.add(_createEvent(102, context.currentSampleIndex, context.timestamp, 
            payload: pauseDuration.inSeconds.clamp(1, 7200)));
      }
      stateMessage = 'Session resumed';
    }
    
    // Skip force-based transitions if paused
    if (newState == TrainingSessionState.sessionPaused) {
      return _createTransitionResult(newState, events, shouldSwitchHand, stateMessage);
    }
    
    // Force-based state machine logic
    switch (_currentState) {
      case TrainingSessionState.idle:
        final idleResult = _handleIdleState(context);
        newState = idleResult.newState;
        events.addAll(idleResult.eventsToGenerate);
        shouldSwitchHand = idleResult.shouldSwitchHand;
        stateMessage = idleResult.stateMessage;
        break;
        
      case TrainingSessionState.setActive:
        final setActiveResult = _handleSetActiveState(context);
        newState = setActiveResult.newState;
        events.addAll(setActiveResult.eventsToGenerate);
        shouldSwitchHand = setActiveResult.shouldSwitchHand;
        stateMessage = setActiveResult.stateMessage;
        break;
        
      case TrainingSessionState.repActive:
        final repActiveResult = _handleRepActiveState(context);
        newState = repActiveResult.newState;
        events.addAll(repActiveResult.eventsToGenerate);
        shouldSwitchHand = repActiveResult.shouldSwitchHand;
        stateMessage = repActiveResult.stateMessage;
        break;
        
      case TrainingSessionState.pulling:
        final pullingResult = _handlePullingState(context);
        newState = pullingResult.newState;
        events.addAll(pullingResult.eventsToGenerate);
        shouldSwitchHand = pullingResult.shouldSwitchHand;
        stateMessage = pullingResult.stateMessage;
        break;
        
      case TrainingSessionState.restManual:
        final restResult = _handleRestState(context, isManual: true);
        newState = restResult.newState;
        events.addAll(restResult.eventsToGenerate);
        shouldSwitchHand = restResult.shouldSwitchHand;
        stateMessage = restResult.stateMessage;
        break;
        
      case TrainingSessionState.restAuto:
        final restResult = _handleRestState(context, isManual: false);
        newState = restResult.newState;
        events.addAll(restResult.eventsToGenerate);
        shouldSwitchHand = restResult.shouldSwitchHand;
        stateMessage = restResult.stateMessage;
        break;
        
      case TrainingSessionState.sessionPaused:
        // Already handled above
        break;
    }
    
    // Update state if changed
    if (newState != _currentState) {
      _updateState(newState, context.timestamp);
    }
    
    return _createTransitionResult(newState, events, shouldSwitchHand, stateMessage);
  }
  
  /// Handle IDLE state transitions
  StateTransitionResult _handleIdleState(TrainingStateContext context) {
    final events = <TrainingEventEntity>[];
    TrainingSessionState newState = TrainingSessionState.idle;
    
    // Check for force threshold crossing
    if (context.currentForce > context.forceThreshold && 
        context.currentHand != HandSelection.none) {
      
      if (context.trainingMode.toLowerCase() == 'max_pull') {
        // Max pull mode: Go directly to pulling state
        newState = TrainingSessionState.pulling;
        events.add(_createEvent(4, context.currentSampleIndex, context.timestamp)); // PULL_START
        _lastSignificantForce = context.currentForce;
      } else {
        // Endurance mode: Start with set, then rep
        newState = TrainingSessionState.setActive;
        events.add(_createEvent(1, context.currentSampleIndex, context.timestamp)); // SET_START
        
        // Immediately transition to rep active
        newState = TrainingSessionState.repActive;
        events.add(_createEvent(2, context.currentSampleIndex, context.timestamp)); // REP_START
        _lastSignificantForce = context.currentForce;
      }
    }
    
    return StateTransitionResult(
      newState: newState,
      eventsToGenerate: events,
    );
  }
  
  /// Handle SET_ACTIVE state transitions
  StateTransitionResult _handleSetActiveState(TrainingStateContext context) {
    final events = <TrainingEventEntity>[];
    TrainingSessionState newState = TrainingSessionState.setActive;
    
    // Check for rep start
    if (context.currentForce > context.forceThreshold && 
        context.currentHand != HandSelection.none) {
      newState = TrainingSessionState.repActive;
      events.add(_createEvent(2, context.currentSampleIndex, context.timestamp)); // REP_START
      _lastSignificantForce = context.currentForce;
    }
    // Check for manual rest
    else if (context.isManualRest) {
      newState = TrainingSessionState.restManual;
      events.add(_createEvent(6, context.currentSampleIndex, context.timestamp)); // REST_START
      _restStartTime = context.timestamp;
    }
    
    return StateTransitionResult(
      newState: newState,
      eventsToGenerate: events,
    );
  }
  
  /// Handle REP_ACTIVE state transitions  
  StateTransitionResult _handleRepActiveState(TrainingStateContext context) {
    final events = <TrainingEventEntity>[];
    TrainingSessionState newState = TrainingSessionState.repActive;
    bool shouldSwitchHand = false;
    
    // Track maximum force during rep
    if (context.currentForce > _lastSignificantForce) {
      _lastSignificantForce = context.currentForce;
    }
    
    // Check for rep completion (force drops significantly)
    final forceDropThreshold = context.forceThreshold * 0.5; // 2.5kg if threshold is 5kg
    if (context.previousForce > context.forceThreshold && 
        context.currentForce < forceDropThreshold) {
      
      // Determine if rep was successful based on peak force achieved
      if (_lastSignificantForce > context.forceThreshold * 1.5) { // Good effort threshold
        newState = TrainingSessionState.setActive;
        events.add(_createEvent(3, context.currentSampleIndex, context.timestamp)); // REP_COMPLETE
      } else {
        newState = TrainingSessionState.setActive;
        events.add(_createEvent(9, context.currentSampleIndex, context.timestamp)); // REP_FAILED
      }
      
      // For max pull mode, switch hands automatically after each attempt
      if (context.trainingMode.toLowerCase() == 'max_pull') {
        shouldSwitchHand = true;
        final newHand = context.currentHand == HandSelection.left ? HandSelectionPayload.right : HandSelectionPayload.left;
        events.add(_createEvent(8, context.currentSampleIndex, context.timestamp, payload: newHand)); // HAND_SWITCH
      }
    }
    // Check for automatic rest detection (force below threshold for duration)
    else if (context.currentForce < context.forceThreshold) {
      _lastForceAboveThreshold ??= context.timestamp;
      
      if (context.timestamp.difference(_lastForceAboveThreshold!) > context.restDetectionDuration) {
        newState = TrainingSessionState.restAuto;
        _restStartTime = _lastForceAboveThreshold!;
        // Note: We don't generate REST_START for auto rest, just transition
      }
    } else {
      // Force is above threshold, reset auto rest detection
      _lastForceAboveThreshold = null;
    }
    
    return StateTransitionResult(
      newState: newState,
      eventsToGenerate: events,
      shouldSwitchHand: shouldSwitchHand,
    );
  }
  
  /// Handle PULLING state transitions (max pull mode)
  StateTransitionResult _handlePullingState(TrainingStateContext context) {
    final events = <TrainingEventEntity>[];
    TrainingSessionState newState = TrainingSessionState.pulling;
    bool shouldSwitchHand = false;
    
    // Track maximum force during pull
    if (context.currentForce > _lastSignificantForce) {
      _lastSignificantForce = context.currentForce;
    }
    
    // Check for pull completion (force drops significantly)
    final forceDropThreshold = context.forceThreshold * 0.5;
    if (context.previousForce > context.forceThreshold && 
        context.currentForce < forceDropThreshold) {
      
      newState = TrainingSessionState.idle;
      
      // Determine if pull was successful
      if (_lastSignificantForce > context.forceThreshold * 1.5) {
        events.add(_createEvent(10, context.currentSampleIndex, context.timestamp)); // PULL_COMPLETE
      } else {
        events.add(_createEvent(11, context.currentSampleIndex, context.timestamp)); // PULL_FAILED
      }
      
      // Auto-switch hands in max pull mode
      shouldSwitchHand = true;
      final newHand = context.currentHand == HandSelection.left ? HandSelectionPayload.right : HandSelectionPayload.left;
      events.add(_createEvent(8, context.currentSampleIndex, context.timestamp, payload: newHand)); // HAND_SWITCH
    }
    
    return StateTransitionResult(
      newState: newState,
      eventsToGenerate: events,
      shouldSwitchHand: shouldSwitchHand,
    );
  }
  
  /// Handle REST states (manual and automatic)
  StateTransitionResult _handleRestState(TrainingStateContext context, {required bool isManual}) {
    final events = <TrainingEventEntity>[];
    TrainingSessionState newState = isManual ? TrainingSessionState.restManual : TrainingSessionState.restAuto;
    
    // Check for rest end (return to activity)
    if (context.currentForce > context.forceThreshold && 
        context.currentHand != HandSelection.none) {
      
      // Calculate rest duration
      if (_restStartTime != null) {
        final restDuration = context.timestamp.difference(_restStartTime!);
        if (restDuration.inSeconds >= 1) {
          events.add(_createEvent(102, context.currentSampleIndex, context.timestamp, 
              payload: restDuration.inSeconds.clamp(1, 7200))); // REST_DURATION
        }
      }
      
      if (isManual) {
        events.add(_createEvent(7, context.currentSampleIndex, context.timestamp)); // REST_END
      }
      
      // Return to appropriate active state
      if (context.trainingMode.toLowerCase() == 'max_pull') {
        newState = TrainingSessionState.pulling;
        events.add(_createEvent(4, context.currentSampleIndex, context.timestamp)); // PULL_START
      } else {
        newState = TrainingSessionState.repActive;
        events.add(_createEvent(2, context.currentSampleIndex, context.timestamp)); // REP_START
      }
      
      _lastSignificantForce = context.currentForce;
      _restStartTime = null;
    }
    
    return StateTransitionResult(
      newState: newState,
      eventsToGenerate: events,
    );
  }
  
  /// Update internal state
  void _updateState(TrainingSessionState newState, DateTime timestamp) {
    _currentState = newState;
    _lastStateChangeTime = timestamp;
    
    if (newState == TrainingSessionState.idle) {
      _lastSignificantForce = 0.0;
      _lastForceAboveThreshold = null;
      _restStartTime = null;
    }
  }
  
  /// Create a training event
  TrainingEventEntity _createEvent(int eventId, int sampleIndex, DateTime timestamp, {int? payload}) {
    return TrainingEventEntity(
      eventId: eventId,
      sampleIndex: sampleIndex,
      payload: payload,
      timestamp: timestamp,
    );
  }
  
  /// Create state transition result
  StateTransitionResult _createTransitionResult(
    TrainingSessionState newState,
    List<TrainingEventEntity> events,
    bool shouldSwitchHand,
    String? stateMessage,
  ) {
    return StateTransitionResult(
      newState: newState,
      eventsToGenerate: events,
      shouldSwitchHand: shouldSwitchHand,
      stateMessage: stateMessage,
    );
  }
  
  /// Reset state machine for new session
  void reset() {
    _currentState = TrainingSessionState.idle;
    _lastStateChangeTime = null;
    _lastForceAboveThreshold = null;
    _restStartTime = null;
    _lastSignificantForce = 0.0;
  }
  
  /// Get human-readable state name
  String get stateDisplayName {
    switch (_currentState) {
      case TrainingSessionState.idle:
        return 'Ready';
      case TrainingSessionState.setActive:
        return 'Set Active';
      case TrainingSessionState.repActive:
        return 'Rep Active';
      case TrainingSessionState.pulling:
        return 'Pulling';
      case TrainingSessionState.restManual:
        return 'Manual Rest';
      case TrainingSessionState.restAuto:
        return 'Auto Rest';
      case TrainingSessionState.sessionPaused:
        return 'Paused';
    }
  }
  
  /// Check if state machine is in an active training state
  bool get isActivelyTraining {
    return [
      TrainingSessionState.repActive,
      TrainingSessionState.pulling,
      TrainingSessionState.setActive,
    ].contains(_currentState);
  }
  
  /// Check if state machine is in a rest state
  bool get isResting {
    return [
      TrainingSessionState.restManual,
      TrainingSessionState.restAuto,
    ].contains(_currentState);
  }
}