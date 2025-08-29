import 'package:freezed_annotation/freezed_annotation.dart';
import 'training_event_entity.dart';

part 'event_based_training_timeline_entity.freezed.dart';

/// Enhanced training timeline with events and force data
@freezed
class EventBasedTrainingTimeline with _$EventBasedTrainingTimeline {
  const factory EventBasedTrainingTimeline({
    required DateTime sessionStartTime,
    required List<TimelinePoint> timelinePoints,
    required int totalEvents,
    required int totalSamples,
    required Duration sessionDuration,
  }) = _EventBasedTrainingTimeline;
}

/// Individual timeline point with force and events at specific sample
@freezed
class TimelinePoint with _$TimelinePoint {
  const factory TimelinePoint({
    required DateTime timestamp,
    required double force,
    required List<TrainingEventEntity> events,
    required int sampleIndex,
  }) = _TimelinePoint;
}