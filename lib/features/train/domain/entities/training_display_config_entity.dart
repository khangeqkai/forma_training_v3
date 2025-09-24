import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';
import 'training_display_state_entity.dart';

part 'training_display_config_entity.freezed.dart';

/// Defines the visual style for a specific display state
@freezed
class DisplayStyleEntity with _$DisplayStyleEntity {
  const factory DisplayStyleEntity({
    /// Background color for the container
    Color? backgroundColor,
    
    /// Text color
    Color? textColor,
    
    /// Font size multiplier (relative to base size)
    @Default(1.0) double fontSizeMultiplier,
    
    /// Whether to show units for this state
    @Default(true) bool showUnits,
    
    /// Border gradient colors
    List<Color>? borderGradient,
    
    /// Animation duration for transitions
    @Default(Duration(milliseconds: 1000)) Duration animationDuration,
    
    /// Animation curve
    @Default(Curves.easeInOut) Curve animationCurve,
    
    /// Whether this state supports threshold effects
    @Default(false) bool supportsThresholdEffects,
  }) = _DisplayStyleEntity;
}

/// Configuration for training display behavior per training mode
@freezed
class TrainingDisplayConfigEntity with _$TrainingDisplayConfigEntity {
  const TrainingDisplayConfigEntity._();
  
  const factory TrainingDisplayConfigEntity({
    /// Training mode identifier
    required String trainingMode,
    
    /// States that are enabled for this training mode
    required Set<TrainingDisplayState> enabledStates,
    
    /// Style configuration for each state
    required Map<TrainingDisplayState, DisplayStyleEntity> stateStyles,
    
    /// Default transition duration
    @Default(Duration(milliseconds: 1000)) Duration defaultTransitionDuration,
    
    /// Whether threshold effects are globally enabled for this mode
    @Default(true) bool enableThresholdEffects,
    
    /// Threshold value to trigger state changes (in kg)
    @Default(0.5) double thresholdValue,
    
    /// Whether to show animated transitions
    @Default(true) bool enableAnimations,
  }) = _TrainingDisplayConfigEntity;
  
  /// Create configuration for max pull training mode
  factory TrainingDisplayConfigEntity.maxPull() {
    return const TrainingDisplayConfigEntity(
      trainingMode: 'max_pull',
      enabledStates: {
        TrainingDisplayState.pull,
        TrainingDisplayState.activeReading,
        TrainingDisplayState.taring,
        TrainingDisplayState.maxAchieved,
      },
      stateStyles: {
        TrainingDisplayState.pull: DisplayStyleEntity(),
        TrainingDisplayState.activeReading: DisplayStyleEntity(),
        TrainingDisplayState.taring: DisplayStyleEntity(
          animationDuration: Duration(milliseconds: 500),
        ),
        TrainingDisplayState.maxAchieved: DisplayStyleEntity(),
      },
    );
  }
  
  /// Create configuration for sustainable force training mode
  factory TrainingDisplayConfigEntity.sustainableForce() {
    return const TrainingDisplayConfigEntity(
      trainingMode: 'sustainable_force',
      enabledStates: {
        TrainingDisplayState.pull,
        TrainingDisplayState.activeReading,
        TrainingDisplayState.taring,
        TrainingDisplayState.maxAchieved,
      },
      stateStyles: {
        TrainingDisplayState.pull: DisplayStyleEntity(),
        TrainingDisplayState.activeReading: DisplayStyleEntity(),
        TrainingDisplayState.taring: DisplayStyleEntity(
          animationDuration: Duration(milliseconds: 500),
        ),
        TrainingDisplayState.maxAchieved: DisplayStyleEntity(),
      },
    );
  }

  /// Create configuration for playground training mode
  factory TrainingDisplayConfigEntity.playground() {
    return const TrainingDisplayConfigEntity(
      trainingMode: 'playground',
      enabledStates: {
        TrainingDisplayState.pull,
        TrainingDisplayState.activeReading,
        TrainingDisplayState.taring,
      },
      stateStyles: {
        TrainingDisplayState.pull: DisplayStyleEntity(),
        TrainingDisplayState.activeReading: DisplayStyleEntity(),
        TrainingDisplayState.taring: DisplayStyleEntity(
          animationDuration: Duration(milliseconds: 500),
        ),
      },
    );
  }
  
  /// Create configuration for endurance training mode
  factory TrainingDisplayConfigEntity.endurance() {
    return const TrainingDisplayConfigEntity(
      trainingMode: 'endurance',
      enabledStates: {
        TrainingDisplayState.pull,
        TrainingDisplayState.activeReading,
        TrainingDisplayState.hold,
      },
      stateStyles: {
        TrainingDisplayState.pull: DisplayStyleEntity(),
        TrainingDisplayState.activeReading: DisplayStyleEntity(),
        TrainingDisplayState.hold: DisplayStyleEntity(),
      },
    );
  }
  
  /// Check if a state is enabled for this training mode
  bool isStateEnabled(TrainingDisplayState state) {
    return enabledStates.contains(state);
  }
  
  /// Get style for a specific state, or return default if not configured
  DisplayStyleEntity getStyleForState(TrainingDisplayState state) {
    return stateStyles[state] ?? const DisplayStyleEntity();
  }
}