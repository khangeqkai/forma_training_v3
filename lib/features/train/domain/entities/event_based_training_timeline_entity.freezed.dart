// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_based_training_timeline_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$EventBasedTrainingTimeline {
  DateTime get sessionStartTime => throw _privateConstructorUsedError;
  List<TimelinePoint> get timelinePoints => throw _privateConstructorUsedError;
  int get totalEvents => throw _privateConstructorUsedError;
  int get totalSamples => throw _privateConstructorUsedError;
  Duration get sessionDuration => throw _privateConstructorUsedError;

  /// Create a copy of EventBasedTrainingTimeline
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EventBasedTrainingTimelineCopyWith<EventBasedTrainingTimeline>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EventBasedTrainingTimelineCopyWith<$Res> {
  factory $EventBasedTrainingTimelineCopyWith(EventBasedTrainingTimeline value,
          $Res Function(EventBasedTrainingTimeline) then) =
      _$EventBasedTrainingTimelineCopyWithImpl<$Res,
          EventBasedTrainingTimeline>;
  @useResult
  $Res call(
      {DateTime sessionStartTime,
      List<TimelinePoint> timelinePoints,
      int totalEvents,
      int totalSamples,
      Duration sessionDuration});
}

/// @nodoc
class _$EventBasedTrainingTimelineCopyWithImpl<$Res,
        $Val extends EventBasedTrainingTimeline>
    implements $EventBasedTrainingTimelineCopyWith<$Res> {
  _$EventBasedTrainingTimelineCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EventBasedTrainingTimeline
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionStartTime = null,
    Object? timelinePoints = null,
    Object? totalEvents = null,
    Object? totalSamples = null,
    Object? sessionDuration = null,
  }) {
    return _then(_value.copyWith(
      sessionStartTime: null == sessionStartTime
          ? _value.sessionStartTime
          : sessionStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      timelinePoints: null == timelinePoints
          ? _value.timelinePoints
          : timelinePoints // ignore: cast_nullable_to_non_nullable
              as List<TimelinePoint>,
      totalEvents: null == totalEvents
          ? _value.totalEvents
          : totalEvents // ignore: cast_nullable_to_non_nullable
              as int,
      totalSamples: null == totalSamples
          ? _value.totalSamples
          : totalSamples // ignore: cast_nullable_to_non_nullable
              as int,
      sessionDuration: null == sessionDuration
          ? _value.sessionDuration
          : sessionDuration // ignore: cast_nullable_to_non_nullable
              as Duration,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EventBasedTrainingTimelineImplCopyWith<$Res>
    implements $EventBasedTrainingTimelineCopyWith<$Res> {
  factory _$$EventBasedTrainingTimelineImplCopyWith(
          _$EventBasedTrainingTimelineImpl value,
          $Res Function(_$EventBasedTrainingTimelineImpl) then) =
      __$$EventBasedTrainingTimelineImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {DateTime sessionStartTime,
      List<TimelinePoint> timelinePoints,
      int totalEvents,
      int totalSamples,
      Duration sessionDuration});
}

/// @nodoc
class __$$EventBasedTrainingTimelineImplCopyWithImpl<$Res>
    extends _$EventBasedTrainingTimelineCopyWithImpl<$Res,
        _$EventBasedTrainingTimelineImpl>
    implements _$$EventBasedTrainingTimelineImplCopyWith<$Res> {
  __$$EventBasedTrainingTimelineImplCopyWithImpl(
      _$EventBasedTrainingTimelineImpl _value,
      $Res Function(_$EventBasedTrainingTimelineImpl) _then)
      : super(_value, _then);

  /// Create a copy of EventBasedTrainingTimeline
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionStartTime = null,
    Object? timelinePoints = null,
    Object? totalEvents = null,
    Object? totalSamples = null,
    Object? sessionDuration = null,
  }) {
    return _then(_$EventBasedTrainingTimelineImpl(
      sessionStartTime: null == sessionStartTime
          ? _value.sessionStartTime
          : sessionStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      timelinePoints: null == timelinePoints
          ? _value._timelinePoints
          : timelinePoints // ignore: cast_nullable_to_non_nullable
              as List<TimelinePoint>,
      totalEvents: null == totalEvents
          ? _value.totalEvents
          : totalEvents // ignore: cast_nullable_to_non_nullable
              as int,
      totalSamples: null == totalSamples
          ? _value.totalSamples
          : totalSamples // ignore: cast_nullable_to_non_nullable
              as int,
      sessionDuration: null == sessionDuration
          ? _value.sessionDuration
          : sessionDuration // ignore: cast_nullable_to_non_nullable
              as Duration,
    ));
  }
}

/// @nodoc

class _$EventBasedTrainingTimelineImpl implements _EventBasedTrainingTimeline {
  const _$EventBasedTrainingTimelineImpl(
      {required this.sessionStartTime,
      required final List<TimelinePoint> timelinePoints,
      required this.totalEvents,
      required this.totalSamples,
      required this.sessionDuration})
      : _timelinePoints = timelinePoints;

  @override
  final DateTime sessionStartTime;
  final List<TimelinePoint> _timelinePoints;
  @override
  List<TimelinePoint> get timelinePoints {
    if (_timelinePoints is EqualUnmodifiableListView) return _timelinePoints;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_timelinePoints);
  }

  @override
  final int totalEvents;
  @override
  final int totalSamples;
  @override
  final Duration sessionDuration;

  @override
  String toString() {
    return 'EventBasedTrainingTimeline(sessionStartTime: $sessionStartTime, timelinePoints: $timelinePoints, totalEvents: $totalEvents, totalSamples: $totalSamples, sessionDuration: $sessionDuration)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EventBasedTrainingTimelineImpl &&
            (identical(other.sessionStartTime, sessionStartTime) ||
                other.sessionStartTime == sessionStartTime) &&
            const DeepCollectionEquality()
                .equals(other._timelinePoints, _timelinePoints) &&
            (identical(other.totalEvents, totalEvents) ||
                other.totalEvents == totalEvents) &&
            (identical(other.totalSamples, totalSamples) ||
                other.totalSamples == totalSamples) &&
            (identical(other.sessionDuration, sessionDuration) ||
                other.sessionDuration == sessionDuration));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      sessionStartTime,
      const DeepCollectionEquality().hash(_timelinePoints),
      totalEvents,
      totalSamples,
      sessionDuration);

  /// Create a copy of EventBasedTrainingTimeline
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EventBasedTrainingTimelineImplCopyWith<_$EventBasedTrainingTimelineImpl>
      get copyWith => __$$EventBasedTrainingTimelineImplCopyWithImpl<
          _$EventBasedTrainingTimelineImpl>(this, _$identity);
}

abstract class _EventBasedTrainingTimeline
    implements EventBasedTrainingTimeline {
  const factory _EventBasedTrainingTimeline(
          {required final DateTime sessionStartTime,
          required final List<TimelinePoint> timelinePoints,
          required final int totalEvents,
          required final int totalSamples,
          required final Duration sessionDuration}) =
      _$EventBasedTrainingTimelineImpl;

  @override
  DateTime get sessionStartTime;
  @override
  List<TimelinePoint> get timelinePoints;
  @override
  int get totalEvents;
  @override
  int get totalSamples;
  @override
  Duration get sessionDuration;

  /// Create a copy of EventBasedTrainingTimeline
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EventBasedTrainingTimelineImplCopyWith<_$EventBasedTrainingTimelineImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TimelinePoint {
  DateTime get timestamp => throw _privateConstructorUsedError;
  double get force => throw _privateConstructorUsedError;
  List<TrainingEventEntity> get events => throw _privateConstructorUsedError;
  int get sampleIndex => throw _privateConstructorUsedError;

  /// Create a copy of TimelinePoint
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TimelinePointCopyWith<TimelinePoint> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TimelinePointCopyWith<$Res> {
  factory $TimelinePointCopyWith(
          TimelinePoint value, $Res Function(TimelinePoint) then) =
      _$TimelinePointCopyWithImpl<$Res, TimelinePoint>;
  @useResult
  $Res call(
      {DateTime timestamp,
      double force,
      List<TrainingEventEntity> events,
      int sampleIndex});
}

/// @nodoc
class _$TimelinePointCopyWithImpl<$Res, $Val extends TimelinePoint>
    implements $TimelinePointCopyWith<$Res> {
  _$TimelinePointCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TimelinePoint
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? timestamp = null,
    Object? force = null,
    Object? events = null,
    Object? sampleIndex = null,
  }) {
    return _then(_value.copyWith(
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      force: null == force
          ? _value.force
          : force // ignore: cast_nullable_to_non_nullable
              as double,
      events: null == events
          ? _value.events
          : events // ignore: cast_nullable_to_non_nullable
              as List<TrainingEventEntity>,
      sampleIndex: null == sampleIndex
          ? _value.sampleIndex
          : sampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TimelinePointImplCopyWith<$Res>
    implements $TimelinePointCopyWith<$Res> {
  factory _$$TimelinePointImplCopyWith(
          _$TimelinePointImpl value, $Res Function(_$TimelinePointImpl) then) =
      __$$TimelinePointImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {DateTime timestamp,
      double force,
      List<TrainingEventEntity> events,
      int sampleIndex});
}

/// @nodoc
class __$$TimelinePointImplCopyWithImpl<$Res>
    extends _$TimelinePointCopyWithImpl<$Res, _$TimelinePointImpl>
    implements _$$TimelinePointImplCopyWith<$Res> {
  __$$TimelinePointImplCopyWithImpl(
      _$TimelinePointImpl _value, $Res Function(_$TimelinePointImpl) _then)
      : super(_value, _then);

  /// Create a copy of TimelinePoint
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? timestamp = null,
    Object? force = null,
    Object? events = null,
    Object? sampleIndex = null,
  }) {
    return _then(_$TimelinePointImpl(
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      force: null == force
          ? _value.force
          : force // ignore: cast_nullable_to_non_nullable
              as double,
      events: null == events
          ? _value._events
          : events // ignore: cast_nullable_to_non_nullable
              as List<TrainingEventEntity>,
      sampleIndex: null == sampleIndex
          ? _value.sampleIndex
          : sampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$TimelinePointImpl implements _TimelinePoint {
  const _$TimelinePointImpl(
      {required this.timestamp,
      required this.force,
      required final List<TrainingEventEntity> events,
      required this.sampleIndex})
      : _events = events;

  @override
  final DateTime timestamp;
  @override
  final double force;
  final List<TrainingEventEntity> _events;
  @override
  List<TrainingEventEntity> get events {
    if (_events is EqualUnmodifiableListView) return _events;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_events);
  }

  @override
  final int sampleIndex;

  @override
  String toString() {
    return 'TimelinePoint(timestamp: $timestamp, force: $force, events: $events, sampleIndex: $sampleIndex)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TimelinePointImpl &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.force, force) || other.force == force) &&
            const DeepCollectionEquality().equals(other._events, _events) &&
            (identical(other.sampleIndex, sampleIndex) ||
                other.sampleIndex == sampleIndex));
  }

  @override
  int get hashCode => Object.hash(runtimeType, timestamp, force,
      const DeepCollectionEquality().hash(_events), sampleIndex);

  /// Create a copy of TimelinePoint
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TimelinePointImplCopyWith<_$TimelinePointImpl> get copyWith =>
      __$$TimelinePointImplCopyWithImpl<_$TimelinePointImpl>(this, _$identity);
}

abstract class _TimelinePoint implements TimelinePoint {
  const factory _TimelinePoint(
      {required final DateTime timestamp,
      required final double force,
      required final List<TrainingEventEntity> events,
      required final int sampleIndex}) = _$TimelinePointImpl;

  @override
  DateTime get timestamp;
  @override
  double get force;
  @override
  List<TrainingEventEntity> get events;
  @override
  int get sampleIndex;

  /// Create a copy of TimelinePoint
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TimelinePointImplCopyWith<_$TimelinePointImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
