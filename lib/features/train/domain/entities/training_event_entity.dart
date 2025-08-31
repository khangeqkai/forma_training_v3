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

/// Event registry for endurance training mode
class TrainingEventRegistry {
  static const Map<int, TrainingEventTypeEntity> _events = {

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

  /// Get events specific to endurance mode
  static List<int> getEnduranceEventIds() {
    return [12, 13, 14, 15, 16, 17]; // Only endurance-specific events actually used
  }

  /// Check if event is valid for training mode
  static bool isValidForMode(int eventId, String trainingMode) {
    switch (trainingMode.toLowerCase()) {
      case 'endurance':
        return getEnduranceEventIds().contains(eventId);
      default:
        // Only endurance mode uses events
        return false;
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