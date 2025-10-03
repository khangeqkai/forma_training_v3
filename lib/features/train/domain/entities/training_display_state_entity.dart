import 'package:freezed_annotation/freezed_annotation.dart';

part 'training_display_state_entity.freezed.dart';

/// Represents the different states that can be displayed during training
enum TrainingDisplayState {
  /// Show "PULL" text to prompt user to start
  pull,
  
  /// Show active force reading with units (xxx.x KG/LBS)
  activeReading,
  
  /// Show taring in progress (TARING...)
  taring,
  
  /// Show hold countdown for structured training (HOLD XXX)
  hold,
  
  /// Show rest timer countdown
  restTimer,
  
  /// Show recovery period countdown
  recovery,
  
  /// Show maximum value achieved
  maxAchieved,
  
  /// Show completion state
  completed,
}

/// Represents the data payload for different display states
@freezed
class TrainingDisplayData with _$TrainingDisplayData {
  const factory TrainingDisplayData({
    /// Force value in kg (always metric in domain layer)
    double? forceValue,
    
    /// Time remaining in seconds
    int? timeRemaining,
    
    /// Maximum value achieved in kg
    double? maxValue,
    
    /// Custom message to display
    String? customMessage,
    
    /// Additional metadata
    Map<String, dynamic>? metadata,
  }) = _TrainingDisplayData;
}

/// Entity representing the current training display state with its data
@freezed
class TrainingDisplayEntity with _$TrainingDisplayEntity {
  const TrainingDisplayEntity._();
  
  const factory TrainingDisplayEntity({
    required TrainingDisplayState state,
    required TrainingDisplayData data,
    @Default(Duration(milliseconds: 1000)) Duration transitionDuration,
    DateTime? stateChangedAt,
  }) = _TrainingDisplayEntity;
  
  /// Check if this display state should show units
  bool get shouldShowUnits => switch (state) {
    TrainingDisplayState.activeReading => true,
    TrainingDisplayState.maxAchieved => true,
    TrainingDisplayState.taring => false,
    TrainingDisplayState.pull => false,
    TrainingDisplayState.hold => false,
    TrainingDisplayState.restTimer => false,
    TrainingDisplayState.recovery => false,
    TrainingDisplayState.completed => false,
  };
  
  /// Get the primary value to display (in kg)
  double? get displayValue => data.forceValue ?? data.maxValue;
  
  /// Get the time value to display (in seconds)
  int? get timeValue => data.timeRemaining;
}