// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'temporal_training_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TemporalTrainingEvent {
  int get sampleIndex => throw _privateConstructorUsedError;
  TrainingEventType get eventType => throw _privateConstructorUsedError;
  int? get payload => throw _privateConstructorUsedError;

  /// Create a copy of TemporalTrainingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TemporalTrainingEventCopyWith<TemporalTrainingEvent> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TemporalTrainingEventCopyWith<$Res> {
  factory $TemporalTrainingEventCopyWith(TemporalTrainingEvent value,
          $Res Function(TemporalTrainingEvent) then) =
      _$TemporalTrainingEventCopyWithImpl<$Res, TemporalTrainingEvent>;
  @useResult
  $Res call({int sampleIndex, TrainingEventType eventType, int? payload});
}

/// @nodoc
class _$TemporalTrainingEventCopyWithImpl<$Res,
        $Val extends TemporalTrainingEvent>
    implements $TemporalTrainingEventCopyWith<$Res> {
  _$TemporalTrainingEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TemporalTrainingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sampleIndex = null,
    Object? eventType = null,
    Object? payload = freezed,
  }) {
    return _then(_value.copyWith(
      sampleIndex: null == sampleIndex
          ? _value.sampleIndex
          : sampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
      eventType: null == eventType
          ? _value.eventType
          : eventType // ignore: cast_nullable_to_non_nullable
              as TrainingEventType,
      payload: freezed == payload
          ? _value.payload
          : payload // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TemporalTrainingEventImplCopyWith<$Res>
    implements $TemporalTrainingEventCopyWith<$Res> {
  factory _$$TemporalTrainingEventImplCopyWith(
          _$TemporalTrainingEventImpl value,
          $Res Function(_$TemporalTrainingEventImpl) then) =
      __$$TemporalTrainingEventImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int sampleIndex, TrainingEventType eventType, int? payload});
}

/// @nodoc
class __$$TemporalTrainingEventImplCopyWithImpl<$Res>
    extends _$TemporalTrainingEventCopyWithImpl<$Res,
        _$TemporalTrainingEventImpl>
    implements _$$TemporalTrainingEventImplCopyWith<$Res> {
  __$$TemporalTrainingEventImplCopyWithImpl(_$TemporalTrainingEventImpl _value,
      $Res Function(_$TemporalTrainingEventImpl) _then)
      : super(_value, _then);

  /// Create a copy of TemporalTrainingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sampleIndex = null,
    Object? eventType = null,
    Object? payload = freezed,
  }) {
    return _then(_$TemporalTrainingEventImpl(
      sampleIndex: null == sampleIndex
          ? _value.sampleIndex
          : sampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
      eventType: null == eventType
          ? _value.eventType
          : eventType // ignore: cast_nullable_to_non_nullable
              as TrainingEventType,
      payload: freezed == payload
          ? _value.payload
          : payload // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class _$TemporalTrainingEventImpl implements _TemporalTrainingEvent {
  const _$TemporalTrainingEventImpl(
      {required this.sampleIndex, required this.eventType, this.payload});

  @override
  final int sampleIndex;
  @override
  final TrainingEventType eventType;
  @override
  final int? payload;

  @override
  String toString() {
    return 'TemporalTrainingEvent(sampleIndex: $sampleIndex, eventType: $eventType, payload: $payload)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TemporalTrainingEventImpl &&
            (identical(other.sampleIndex, sampleIndex) ||
                other.sampleIndex == sampleIndex) &&
            (identical(other.eventType, eventType) ||
                other.eventType == eventType) &&
            (identical(other.payload, payload) || other.payload == payload));
  }

  @override
  int get hashCode => Object.hash(runtimeType, sampleIndex, eventType, payload);

  /// Create a copy of TemporalTrainingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TemporalTrainingEventImplCopyWith<_$TemporalTrainingEventImpl>
      get copyWith => __$$TemporalTrainingEventImplCopyWithImpl<
          _$TemporalTrainingEventImpl>(this, _$identity);
}

abstract class _TemporalTrainingEvent implements TemporalTrainingEvent {
  const factory _TemporalTrainingEvent(
      {required final int sampleIndex,
      required final TrainingEventType eventType,
      final int? payload}) = _$TemporalTrainingEventImpl;

  @override
  int get sampleIndex;
  @override
  TrainingEventType get eventType;
  @override
  int? get payload;

  /// Create a copy of TemporalTrainingEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TemporalTrainingEventImplCopyWith<_$TemporalTrainingEventImpl>
      get copyWith => throw _privateConstructorUsedError;
}
