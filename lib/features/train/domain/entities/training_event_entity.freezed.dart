// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_event_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrainingEventEntity {
  int get eventId => throw _privateConstructorUsedError;
  int get sampleIndex => throw _privateConstructorUsedError;
  int? get payload => throw _privateConstructorUsedError;
  DateTime get timestamp => throw _privateConstructorUsedError;

  /// Create a copy of TrainingEventEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingEventEntityCopyWith<TrainingEventEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingEventEntityCopyWith<$Res> {
  factory $TrainingEventEntityCopyWith(
          TrainingEventEntity value, $Res Function(TrainingEventEntity) then) =
      _$TrainingEventEntityCopyWithImpl<$Res, TrainingEventEntity>;
  @useResult
  $Res call({int eventId, int sampleIndex, int? payload, DateTime timestamp});
}

/// @nodoc
class _$TrainingEventEntityCopyWithImpl<$Res, $Val extends TrainingEventEntity>
    implements $TrainingEventEntityCopyWith<$Res> {
  _$TrainingEventEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingEventEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? eventId = null,
    Object? sampleIndex = null,
    Object? payload = freezed,
    Object? timestamp = null,
  }) {
    return _then(_value.copyWith(
      eventId: null == eventId
          ? _value.eventId
          : eventId // ignore: cast_nullable_to_non_nullable
              as int,
      sampleIndex: null == sampleIndex
          ? _value.sampleIndex
          : sampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
      payload: freezed == payload
          ? _value.payload
          : payload // ignore: cast_nullable_to_non_nullable
              as int?,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingEventEntityImplCopyWith<$Res>
    implements $TrainingEventEntityCopyWith<$Res> {
  factory _$$TrainingEventEntityImplCopyWith(_$TrainingEventEntityImpl value,
          $Res Function(_$TrainingEventEntityImpl) then) =
      __$$TrainingEventEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int eventId, int sampleIndex, int? payload, DateTime timestamp});
}

/// @nodoc
class __$$TrainingEventEntityImplCopyWithImpl<$Res>
    extends _$TrainingEventEntityCopyWithImpl<$Res, _$TrainingEventEntityImpl>
    implements _$$TrainingEventEntityImplCopyWith<$Res> {
  __$$TrainingEventEntityImplCopyWithImpl(_$TrainingEventEntityImpl _value,
      $Res Function(_$TrainingEventEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingEventEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? eventId = null,
    Object? sampleIndex = null,
    Object? payload = freezed,
    Object? timestamp = null,
  }) {
    return _then(_$TrainingEventEntityImpl(
      eventId: null == eventId
          ? _value.eventId
          : eventId // ignore: cast_nullable_to_non_nullable
              as int,
      sampleIndex: null == sampleIndex
          ? _value.sampleIndex
          : sampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
      payload: freezed == payload
          ? _value.payload
          : payload // ignore: cast_nullable_to_non_nullable
              as int?,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$TrainingEventEntityImpl implements _TrainingEventEntity {
  const _$TrainingEventEntityImpl(
      {required this.eventId,
      required this.sampleIndex,
      this.payload,
      required this.timestamp});

  @override
  final int eventId;
  @override
  final int sampleIndex;
  @override
  final int? payload;
  @override
  final DateTime timestamp;

  @override
  String toString() {
    return 'TrainingEventEntity(eventId: $eventId, sampleIndex: $sampleIndex, payload: $payload, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingEventEntityImpl &&
            (identical(other.eventId, eventId) || other.eventId == eventId) &&
            (identical(other.sampleIndex, sampleIndex) ||
                other.sampleIndex == sampleIndex) &&
            (identical(other.payload, payload) || other.payload == payload) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, eventId, sampleIndex, payload, timestamp);

  /// Create a copy of TrainingEventEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingEventEntityImplCopyWith<_$TrainingEventEntityImpl> get copyWith =>
      __$$TrainingEventEntityImplCopyWithImpl<_$TrainingEventEntityImpl>(
          this, _$identity);
}

abstract class _TrainingEventEntity implements TrainingEventEntity {
  const factory _TrainingEventEntity(
      {required final int eventId,
      required final int sampleIndex,
      final int? payload,
      required final DateTime timestamp}) = _$TrainingEventEntityImpl;

  @override
  int get eventId;
  @override
  int get sampleIndex;
  @override
  int? get payload;
  @override
  DateTime get timestamp;

  /// Create a copy of TrainingEventEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingEventEntityImplCopyWith<_$TrainingEventEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TrainingEventTypeEntity {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  bool get requiresPayload => throw _privateConstructorUsedError;
  int? get minPayload => throw _privateConstructorUsedError;
  int? get maxPayload => throw _privateConstructorUsedError;
  TrainingEventCategory get category => throw _privateConstructorUsedError;

  /// Create a copy of TrainingEventTypeEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingEventTypeEntityCopyWith<TrainingEventTypeEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingEventTypeEntityCopyWith<$Res> {
  factory $TrainingEventTypeEntityCopyWith(TrainingEventTypeEntity value,
          $Res Function(TrainingEventTypeEntity) then) =
      _$TrainingEventTypeEntityCopyWithImpl<$Res, TrainingEventTypeEntity>;
  @useResult
  $Res call(
      {int id,
      String name,
      String description,
      bool requiresPayload,
      int? minPayload,
      int? maxPayload,
      TrainingEventCategory category});
}

/// @nodoc
class _$TrainingEventTypeEntityCopyWithImpl<$Res,
        $Val extends TrainingEventTypeEntity>
    implements $TrainingEventTypeEntityCopyWith<$Res> {
  _$TrainingEventTypeEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingEventTypeEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? requiresPayload = null,
    Object? minPayload = freezed,
    Object? maxPayload = freezed,
    Object? category = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      requiresPayload: null == requiresPayload
          ? _value.requiresPayload
          : requiresPayload // ignore: cast_nullable_to_non_nullable
              as bool,
      minPayload: freezed == minPayload
          ? _value.minPayload
          : minPayload // ignore: cast_nullable_to_non_nullable
              as int?,
      maxPayload: freezed == maxPayload
          ? _value.maxPayload
          : maxPayload // ignore: cast_nullable_to_non_nullable
              as int?,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as TrainingEventCategory,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingEventTypeEntityImplCopyWith<$Res>
    implements $TrainingEventTypeEntityCopyWith<$Res> {
  factory _$$TrainingEventTypeEntityImplCopyWith(
          _$TrainingEventTypeEntityImpl value,
          $Res Function(_$TrainingEventTypeEntityImpl) then) =
      __$$TrainingEventTypeEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      String description,
      bool requiresPayload,
      int? minPayload,
      int? maxPayload,
      TrainingEventCategory category});
}

/// @nodoc
class __$$TrainingEventTypeEntityImplCopyWithImpl<$Res>
    extends _$TrainingEventTypeEntityCopyWithImpl<$Res,
        _$TrainingEventTypeEntityImpl>
    implements _$$TrainingEventTypeEntityImplCopyWith<$Res> {
  __$$TrainingEventTypeEntityImplCopyWithImpl(
      _$TrainingEventTypeEntityImpl _value,
      $Res Function(_$TrainingEventTypeEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingEventTypeEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? requiresPayload = null,
    Object? minPayload = freezed,
    Object? maxPayload = freezed,
    Object? category = null,
  }) {
    return _then(_$TrainingEventTypeEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      requiresPayload: null == requiresPayload
          ? _value.requiresPayload
          : requiresPayload // ignore: cast_nullable_to_non_nullable
              as bool,
      minPayload: freezed == minPayload
          ? _value.minPayload
          : minPayload // ignore: cast_nullable_to_non_nullable
              as int?,
      maxPayload: freezed == maxPayload
          ? _value.maxPayload
          : maxPayload // ignore: cast_nullable_to_non_nullable
              as int?,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as TrainingEventCategory,
    ));
  }
}

/// @nodoc

class _$TrainingEventTypeEntityImpl implements _TrainingEventTypeEntity {
  const _$TrainingEventTypeEntityImpl(
      {required this.id,
      required this.name,
      required this.description,
      required this.requiresPayload,
      this.minPayload,
      this.maxPayload,
      required this.category});

  @override
  final int id;
  @override
  final String name;
  @override
  final String description;
  @override
  final bool requiresPayload;
  @override
  final int? minPayload;
  @override
  final int? maxPayload;
  @override
  final TrainingEventCategory category;

  @override
  String toString() {
    return 'TrainingEventTypeEntity(id: $id, name: $name, description: $description, requiresPayload: $requiresPayload, minPayload: $minPayload, maxPayload: $maxPayload, category: $category)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingEventTypeEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.requiresPayload, requiresPayload) ||
                other.requiresPayload == requiresPayload) &&
            (identical(other.minPayload, minPayload) ||
                other.minPayload == minPayload) &&
            (identical(other.maxPayload, maxPayload) ||
                other.maxPayload == maxPayload) &&
            (identical(other.category, category) ||
                other.category == category));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, name, description,
      requiresPayload, minPayload, maxPayload, category);

  /// Create a copy of TrainingEventTypeEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingEventTypeEntityImplCopyWith<_$TrainingEventTypeEntityImpl>
      get copyWith => __$$TrainingEventTypeEntityImplCopyWithImpl<
          _$TrainingEventTypeEntityImpl>(this, _$identity);
}

abstract class _TrainingEventTypeEntity implements TrainingEventTypeEntity {
  const factory _TrainingEventTypeEntity(
          {required final int id,
          required final String name,
          required final String description,
          required final bool requiresPayload,
          final int? minPayload,
          final int? maxPayload,
          required final TrainingEventCategory category}) =
      _$TrainingEventTypeEntityImpl;

  @override
  int get id;
  @override
  String get name;
  @override
  String get description;
  @override
  bool get requiresPayload;
  @override
  int? get minPayload;
  @override
  int? get maxPayload;
  @override
  TrainingEventCategory get category;

  /// Create a copy of TrainingEventTypeEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingEventTypeEntityImplCopyWith<_$TrainingEventTypeEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
