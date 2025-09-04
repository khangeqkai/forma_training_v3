import '../entities/training_display_state_entity.dart';
import '../entities/training_display_config_entity.dart';

/// Use case for determining the appropriate training display state based on current conditions
class DetermineTrainingDisplayStateUseCase {
  /// Determine the display state based on training conditions
  TrainingDisplayEntity call({
    required TrainingDisplayConfigEntity config,
    double? currentValue,
    double? maxValue,
    int? timeRemaining,
    bool hasReachedThreshold = false,
    TrainingDisplayState? forceState,
  }) {
    // If a specific state is forced, use it (if enabled for this mode)
    if (forceState != null && config.isStateEnabled(forceState)) {
      return _createEntityForState(
        forceState,
        currentValue: currentValue,
        maxValue: maxValue,
        timeRemaining: timeRemaining,
      );
    }
    
    // Determine state based on conditions
    final state = _determineState(
      config: config,
      currentValue: currentValue,
      hasReachedThreshold: hasReachedThreshold,
      timeRemaining: timeRemaining,
    );
    
    return _createEntityForState(
      state,
      currentValue: currentValue,
      maxValue: maxValue,
      timeRemaining: timeRemaining,
    );
  }
  
  TrainingDisplayState _determineState({
    required TrainingDisplayConfigEntity config,
    double? currentValue,
    bool hasReachedThreshold = false,
    int? timeRemaining,
  }) {
    // Priority order for state determination:
    
    // 1. If we have a rest timer and it's enabled
    if (timeRemaining != null && 
        timeRemaining > 0 && 
        config.isStateEnabled(TrainingDisplayState.restTimer)) {
      return TrainingDisplayState.restTimer;
    }
    
    // 2. If we have reached threshold and have a current value
    if (hasReachedThreshold && 
        currentValue != null && 
        config.isStateEnabled(TrainingDisplayState.activeReading)) {
      return TrainingDisplayState.activeReading;
    }
    
    // 3. Default to pull state if enabled
    if (config.isStateEnabled(TrainingDisplayState.pull)) {
      return TrainingDisplayState.pull;
    }
    
    // 4. Fallback to first enabled state
    return config.enabledStates.first;
  }
  
  TrainingDisplayEntity _createEntityForState(
    TrainingDisplayState state, {
    double? currentValue,
    double? maxValue,
    int? timeRemaining,
  }) {
    final data = switch (state) {
      TrainingDisplayState.pull => const TrainingDisplayData(),
      TrainingDisplayState.activeReading => TrainingDisplayData(
        forceValue: currentValue ?? 0.0,
      ),
      TrainingDisplayState.taring => const TrainingDisplayData(),
      TrainingDisplayState.hold => TrainingDisplayData(
        timeRemaining: timeRemaining ?? 0,
      ),
      TrainingDisplayState.restTimer => TrainingDisplayData(
        timeRemaining: timeRemaining ?? 0,
      ),
      TrainingDisplayState.recovery => TrainingDisplayData(
        timeRemaining: timeRemaining ?? 0,
      ),
      TrainingDisplayState.maxAchieved => TrainingDisplayData(
        maxValue: maxValue ?? 0.0,
      ),
      TrainingDisplayState.completed => const TrainingDisplayData(),
    };
    
    return TrainingDisplayEntity(
      state: state,
      data: data,
      stateChangedAt: DateTime.now(),
    );
  }
}