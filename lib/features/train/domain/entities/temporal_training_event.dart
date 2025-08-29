import 'package:freezed_annotation/freezed_annotation.dart';

part 'temporal_training_event.freezed.dart';

/// Temporal training event for dual-stream compression
/// Based on Event-Based Dual-Stream Compression Algorithm
@freezed
class TemporalTrainingEvent with _$TemporalTrainingEvent {
  const factory TemporalTrainingEvent({
    required int sampleIndex,
    required TrainingEventType eventType,
    int? payload,
  }) = _TemporalTrainingEvent;
}

/// Training event registry with compression-optimized IDs
/// IDs 1-99: Core training events
/// IDs 100-199: System/app lifecycle events  
/// IDs 200-299: Rest interaction events
enum TrainingEventType {
  // Core Training Events (1-99)
  setStart(1, false), // Begin new set
  repStart(2, false), // Begin rep attempt
  repComplete(3, false), // Successful rep
  setComplete(5, false), // Finish current set
  handSwitch(8, true), // 0=left, 1=right, 2=both
  repFailed(9, true), // 0=grace expired, 1=user skipped
  
  // System Events (100-199)
  sessionPause(100, false), // App background/BLE paused
  sessionResume(101, false), // App foreground/BLE resumed
  restDuration(102, true), // Actual duration in seconds
  
  // Rest Interaction Events (200-299)
  skipDuringRestReps(200, false), // Skip "LH IN X" countdown
  skipDuringRestSets(201, false); // Skip "Rest X" countdown
  
  const TrainingEventType(this.id, this.requiresPayload);
  
  final int id;
  final bool requiresPayload;
  
  /// Get event type by registry ID
  static TrainingEventType? fromId(int id) {
    for (final eventType in TrainingEventType.values) {
      if (eventType.id == id) return eventType;
    }
    return null;
  }
}

/// Event validation utilities
class TemporalEventValidator {
  /// Validate event data consistency
  static bool validateEvent(TemporalTrainingEvent event) {
    // Check payload requirement consistency
    if (event.eventType.requiresPayload && event.payload == null) {
      return false;
    }
    if (!event.eventType.requiresPayload && event.payload != null) {
      return false;
    }
    
    // Validate payload ranges
    if (event.payload != null) {
      switch (event.eventType) {
        case TrainingEventType.handSwitch:
          return event.payload! >= 0 && event.payload! <= 2;
        case TrainingEventType.repFailed:
          return event.payload! >= 0 && event.payload! <= 1;
        case TrainingEventType.restDuration:
          return event.payload! >= 0 && event.payload! <= 7200; // Max 2 hours
        default:
          break;
      }
    }
    
    return true;
  }
  
  /// Check if sample index is valid
  static bool validateSampleIndex(int sampleIndex, int totalSamples) {
    return sampleIndex >= 0 && sampleIndex < totalSamples;
  }
}