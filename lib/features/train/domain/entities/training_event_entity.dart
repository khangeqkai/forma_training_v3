import 'package:freezed_annotation/freezed_annotation.dart';

part 'training_event_entity.freezed.dart';

/// Universal training event entity for event-based compression algorithm
@freezed
class TrainingEventEntity with _$TrainingEventEntity {
  const factory TrainingEventEntity({
    required int eventId,
    required int sampleIndex,
    int? payload,
    required DateTime timestamp,
  }) = _TrainingEventEntity;
}

/// Training event type definition with registry information
@freezed
class TrainingEventTypeEntity with _$TrainingEventTypeEntity {
  const factory TrainingEventTypeEntity({
    required int id,
    required String name,
    required String description,
    required bool requiresPayload,
    int? minPayload,
    int? maxPayload,
    required TrainingEventCategory category,
  }) = _TrainingEventTypeEntity;
}

/// Event categories for organizational purposes
enum TrainingEventCategory {
  coreTraining,
  systemLifecycle,
  deviceSpecific,
  analytics,
}

/// Universal event registry for all training modes
class TrainingEventRegistry {
  static const Map<int, TrainingEventTypeEntity> _events = {
    // Core Training Events (1-99)
    1: TrainingEventTypeEntity(
      id: 1,
      name: 'SET_START',
      description: 'User began a new set',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    2: TrainingEventTypeEntity(
      id: 2,
      name: 'REP_START',
      description: 'Began a repetition',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    3: TrainingEventTypeEntity(
      id: 3,
      name: 'REP_COMPLETE',
      description: 'Successfully completed a rep',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    4: TrainingEventTypeEntity(
      id: 4,
      name: 'PULL_START',
      description: 'Force crosses threshold, pull attempt begins (max pull mode)',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    5: TrainingEventTypeEntity(
      id: 5,
      name: 'SET_COMPLETE',
      description: 'Finished the current set',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    6: TrainingEventTypeEntity(
      id: 6,
      name: 'REST_START',
      description: 'User paused between reps (manual)',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    7: TrainingEventTypeEntity(
      id: 7,
      name: 'REST_END',
      description: 'User resumed after manual rest',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    8: TrainingEventTypeEntity(
      id: 8,
      name: 'HAND_SWITCH',
      description: 'Switched hands during training',
      requiresPayload: true,
      minPayload: 0,
      maxPayload: 2,
      category: TrainingEventCategory.coreTraining,
    ),
    9: TrainingEventTypeEntity(
      id: 9,
      name: 'REP_FAILED',
      description: 'Failed to complete a rep',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    10: TrainingEventTypeEntity(
      id: 10,
      name: 'PULL_COMPLETE',
      description: 'Successful max pull achieved (max pull mode)',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    11: TrainingEventTypeEntity(
      id: 11,
      name: 'PULL_FAILED',
      description: 'Pull attempt failed (max pull mode)',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),

    // Endurance Training Specific Events (12-19)
    12: TrainingEventTypeEntity(
      id: 12,
      name: 'ENDURANCE_REP_START',
      description: 'User entered target zone - endurance rep started',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    13: TrainingEventTypeEntity(
      id: 13,
      name: 'ENDURANCE_REP_SUCCESS',
      description: 'Endurance rep successfully completed (hold duration reached)',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    14: TrainingEventTypeEntity(
      id: 14,
      name: 'ENDURANCE_REP_FAILED',
      description: 'Endurance rep failed - user released below 5kg after failure',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    15: TrainingEventTypeEntity(
      id: 15,
      name: 'ENDURANCE_REP_SKIP',
      description: 'Rep skipped during active pull/hold phase',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    16: TrainingEventTypeEntity(
      id: 16,
      name: 'ENDURANCE_REP_REST_SKIP',
      description: 'Rep rest skipped (RH/LH IN X seconds)',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),
    17: TrainingEventTypeEntity(
      id: 17,
      name: 'ENDURANCE_SET_REST_SKIP',
      description: 'Set rest skipped (REST X seconds)',
      requiresPayload: false,
      category: TrainingEventCategory.coreTraining,
    ),

    // System Events (100-199)
    100: TrainingEventTypeEntity(
      id: 100,
      name: 'SESSION_PAUSE',
      description: 'App went to background, BLE paused',
      requiresPayload: false,
      category: TrainingEventCategory.systemLifecycle,
    ),
    101: TrainingEventTypeEntity(
      id: 101,
      name: 'SESSION_RESUME',
      description: 'App returned to foreground',
      requiresPayload: false,
      category: TrainingEventCategory.systemLifecycle,
    ),
    102: TrainingEventTypeEntity(
      id: 102,
      name: 'REST_DURATION',
      description: 'Duration of rest in seconds',
      requiresPayload: true,
      minPayload: 1,
      maxPayload: 7200, // Max 2 hours
      category: TrainingEventCategory.systemLifecycle,
    ),

    // Future: Device Events (200-299)
    // Future: Analytics Events (300-399)
  };

  /// Get event type by ID
  static TrainingEventTypeEntity? getEventType(int eventId) {
    return _events[eventId];
  }

  /// Get all events in a category
  static List<TrainingEventTypeEntity> getEventsByCategory(TrainingEventCategory category) {
    return _events.values.where((event) => event.category == category).toList();
  }

  /// Get all core training events
  static List<TrainingEventTypeEntity> getCoreTrainingEvents() {
    return getEventsByCategory(TrainingEventCategory.coreTraining);
  }

  /// Get all system lifecycle events
  static List<TrainingEventTypeEntity> getSystemEvents() {
    return getEventsByCategory(TrainingEventCategory.systemLifecycle);
  }

  /// Validate event data
  static bool isValidEvent(int eventId, int? payload) {
    final eventType = getEventType(eventId);
    if (eventType == null) return false;

    // Check payload requirements
    if (eventType.requiresPayload) {
      if (payload == null) return false;
      
      // Check payload range
      if (eventType.minPayload != null && payload < eventType.minPayload!) {
        return false;
      }
      if (eventType.maxPayload != null && payload > eventType.maxPayload!) {
        return false;
      }
    } else {
      // Event should not have payload
      if (payload != null) return false;
    }

    return true;
  }

  /// Get events specific to max pull mode
  static List<int> getMaxPullEventIds() {
    return [4, 10, 11, 8, 100, 101, 102]; // PULL_START, PULL_COMPLETE, PULL_FAILED, HAND_SWITCH, lifecycle events
  }

  /// Get events specific to endurance mode
  static List<int> getEnduranceEventIds() {
    return [1, 2, 3, 5, 6, 7, 8, 9, 12, 13, 14, 15, 16, 17, 100, 101, 102]; // Full set/rep cycle + endurance-specific events + lifecycle events
  }

  /// Check if event is valid for training mode
  static bool isValidForMode(int eventId, String trainingMode) {
    switch (trainingMode.toLowerCase()) {
      case 'max_pull':
      case 'maxpull':
        return getMaxPullEventIds().contains(eventId);
      case 'endurance':
        return getEnduranceEventIds().contains(eventId);
      case 'playground':
        // Playground mode allows all core events for testing
        return eventId < 200;
      default:
        // Unknown modes get basic events
        return [8, 100, 101, 102].contains(eventId);
    }
  }
}

/// Hand selection payload values for HAND_SWITCH event
class HandSelectionPayload {
  static const int left = 0;
  static const int right = 1;
  static const int none = 2;

  static String payloadToString(int payload) {
    switch (payload) {
      case left:
        return 'left';
      case right:
        return 'right';
      case none:
        return 'none';
      default:
        return 'unknown';
    }
  }

  static int? stringToPayload(String hand) {
    switch (hand.toLowerCase()) {
      case 'left':
        return left;
      case 'right':
        return right;
      case 'none':
        return none;
      default:
        return null;
    }
  }
}