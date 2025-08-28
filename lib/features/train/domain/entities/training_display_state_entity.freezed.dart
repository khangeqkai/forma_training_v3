// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_display_state_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrainingDisplayData {
  /// Force value in kg (always metric in domain layer)
  double? get forceValue => throw _privateConstructorUsedError;

  /// Time remaining in seconds
  int? get timeRemaining => throw _privateConstructorUsedError;

  /// Maximum value achieved in kg
  double? get maxValue => throw _privateConstructorUsedError;

  /// Custom message to display
  String? get customMessage => throw _privateConstructorUsedError;

  /// Additional metadata
  Map<String, dynamic>? get metadata => throw _privateConstructorUsedError;

  /// Create a copy of TrainingDisplayData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingDisplayDataCopyWith<TrainingDisplayData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingDisplayDataCopyWith<$Res> {
  factory $TrainingDisplayDataCopyWith(
          TrainingDisplayData value, $Res Function(TrainingDisplayData) then) =
      _$TrainingDisplayDataCopyWithImpl<$Res, TrainingDisplayData>;
  @useResult
  $Res call(
      {double? forceValue,
      int? timeRemaining,
      double? maxValue,
      String? customMessage,
      Map<String, dynamic>? metadata});
}

/// @nodoc
class _$TrainingDisplayDataCopyWithImpl<$Res, $Val extends TrainingDisplayData>
    implements $TrainingDisplayDataCopyWith<$Res> {
  _$TrainingDisplayDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingDisplayData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? forceValue = freezed,
    Object? timeRemaining = freezed,
    Object? maxValue = freezed,
    Object? customMessage = freezed,
    Object? metadata = freezed,
  }) {
    return _then(_value.copyWith(
      forceValue: freezed == forceValue
          ? _value.forceValue
          : forceValue // ignore: cast_nullable_to_non_nullable
              as double?,
      timeRemaining: freezed == timeRemaining
          ? _value.timeRemaining
          : timeRemaining // ignore: cast_nullable_to_non_nullable
              as int?,
      maxValue: freezed == maxValue
          ? _value.maxValue
          : maxValue // ignore: cast_nullable_to_non_nullable
              as double?,
      customMessage: freezed == customMessage
          ? _value.customMessage
          : customMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      metadata: freezed == metadata
          ? _value.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingDisplayDataImplCopyWith<$Res>
    implements $TrainingDisplayDataCopyWith<$Res> {
  factory _$$TrainingDisplayDataImplCopyWith(_$TrainingDisplayDataImpl value,
          $Res Function(_$TrainingDisplayDataImpl) then) =
      __$$TrainingDisplayDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {double? forceValue,
      int? timeRemaining,
      double? maxValue,
      String? customMessage,
      Map<String, dynamic>? metadata});
}

/// @nodoc
class __$$TrainingDisplayDataImplCopyWithImpl<$Res>
    extends _$TrainingDisplayDataCopyWithImpl<$Res, _$TrainingDisplayDataImpl>
    implements _$$TrainingDisplayDataImplCopyWith<$Res> {
  __$$TrainingDisplayDataImplCopyWithImpl(_$TrainingDisplayDataImpl _value,
      $Res Function(_$TrainingDisplayDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingDisplayData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? forceValue = freezed,
    Object? timeRemaining = freezed,
    Object? maxValue = freezed,
    Object? customMessage = freezed,
    Object? metadata = freezed,
  }) {
    return _then(_$TrainingDisplayDataImpl(
      forceValue: freezed == forceValue
          ? _value.forceValue
          : forceValue // ignore: cast_nullable_to_non_nullable
              as double?,
      timeRemaining: freezed == timeRemaining
          ? _value.timeRemaining
          : timeRemaining // ignore: cast_nullable_to_non_nullable
              as int?,
      maxValue: freezed == maxValue
          ? _value.maxValue
          : maxValue // ignore: cast_nullable_to_non_nullable
              as double?,
      customMessage: freezed == customMessage
          ? _value.customMessage
          : customMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      metadata: freezed == metadata
          ? _value._metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// @nodoc

class _$TrainingDisplayDataImpl implements _TrainingDisplayData {
  const _$TrainingDisplayDataImpl(
      {this.forceValue,
      this.timeRemaining,
      this.maxValue,
      this.customMessage,
      final Map<String, dynamic>? metadata})
      : _metadata = metadata;

  /// Force value in kg (always metric in domain layer)
  @override
  final double? forceValue;

  /// Time remaining in seconds
  @override
  final int? timeRemaining;

  /// Maximum value achieved in kg
  @override
  final double? maxValue;

  /// Custom message to display
  @override
  final String? customMessage;

  /// Additional metadata
  final Map<String, dynamic>? _metadata;

  /// Additional metadata
  @override
  Map<String, dynamic>? get metadata {
    final value = _metadata;
    if (value == null) return null;
    if (_metadata is EqualUnmodifiableMapView) return _metadata;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'TrainingDisplayData(forceValue: $forceValue, timeRemaining: $timeRemaining, maxValue: $maxValue, customMessage: $customMessage, metadata: $metadata)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingDisplayDataImpl &&
            (identical(other.forceValue, forceValue) ||
                other.forceValue == forceValue) &&
            (identical(other.timeRemaining, timeRemaining) ||
                other.timeRemaining == timeRemaining) &&
            (identical(other.maxValue, maxValue) ||
                other.maxValue == maxValue) &&
            (identical(other.customMessage, customMessage) ||
                other.customMessage == customMessage) &&
            const DeepCollectionEquality().equals(other._metadata, _metadata));
  }

  @override
  int get hashCode => Object.hash(runtimeType, forceValue, timeRemaining,
      maxValue, customMessage, const DeepCollectionEquality().hash(_metadata));

  /// Create a copy of TrainingDisplayData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingDisplayDataImplCopyWith<_$TrainingDisplayDataImpl> get copyWith =>
      __$$TrainingDisplayDataImplCopyWithImpl<_$TrainingDisplayDataImpl>(
          this, _$identity);
}

abstract class _TrainingDisplayData implements TrainingDisplayData {
  const factory _TrainingDisplayData(
      {final double? forceValue,
      final int? timeRemaining,
      final double? maxValue,
      final String? customMessage,
      final Map<String, dynamic>? metadata}) = _$TrainingDisplayDataImpl;

  /// Force value in kg (always metric in domain layer)
  @override
  double? get forceValue;

  /// Time remaining in seconds
  @override
  int? get timeRemaining;

  /// Maximum value achieved in kg
  @override
  double? get maxValue;

  /// Custom message to display
  @override
  String? get customMessage;

  /// Additional metadata
  @override
  Map<String, dynamic>? get metadata;

  /// Create a copy of TrainingDisplayData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingDisplayDataImplCopyWith<_$TrainingDisplayDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TrainingDisplayEntity {
  TrainingDisplayState get state => throw _privateConstructorUsedError;
  TrainingDisplayData get data => throw _privateConstructorUsedError;
  Duration get transitionDuration => throw _privateConstructorUsedError;
  DateTime? get stateChangedAt => throw _privateConstructorUsedError;

  /// Create a copy of TrainingDisplayEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingDisplayEntityCopyWith<TrainingDisplayEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingDisplayEntityCopyWith<$Res> {
  factory $TrainingDisplayEntityCopyWith(TrainingDisplayEntity value,
          $Res Function(TrainingDisplayEntity) then) =
      _$TrainingDisplayEntityCopyWithImpl<$Res, TrainingDisplayEntity>;
  @useResult
  $Res call(
      {TrainingDisplayState state,
      TrainingDisplayData data,
      Duration transitionDuration,
      DateTime? stateChangedAt});

  $TrainingDisplayDataCopyWith<$Res> get data;
}

/// @nodoc
class _$TrainingDisplayEntityCopyWithImpl<$Res,
        $Val extends TrainingDisplayEntity>
    implements $TrainingDisplayEntityCopyWith<$Res> {
  _$TrainingDisplayEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingDisplayEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? state = null,
    Object? data = null,
    Object? transitionDuration = null,
    Object? stateChangedAt = freezed,
  }) {
    return _then(_value.copyWith(
      state: null == state
          ? _value.state
          : state // ignore: cast_nullable_to_non_nullable
              as TrainingDisplayState,
      data: null == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as TrainingDisplayData,
      transitionDuration: null == transitionDuration
          ? _value.transitionDuration
          : transitionDuration // ignore: cast_nullable_to_non_nullable
              as Duration,
      stateChangedAt: freezed == stateChangedAt
          ? _value.stateChangedAt
          : stateChangedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }

  /// Create a copy of TrainingDisplayEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrainingDisplayDataCopyWith<$Res> get data {
    return $TrainingDisplayDataCopyWith<$Res>(_value.data, (value) {
      return _then(_value.copyWith(data: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TrainingDisplayEntityImplCopyWith<$Res>
    implements $TrainingDisplayEntityCopyWith<$Res> {
  factory _$$TrainingDisplayEntityImplCopyWith(
          _$TrainingDisplayEntityImpl value,
          $Res Function(_$TrainingDisplayEntityImpl) then) =
      __$$TrainingDisplayEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {TrainingDisplayState state,
      TrainingDisplayData data,
      Duration transitionDuration,
      DateTime? stateChangedAt});

  @override
  $TrainingDisplayDataCopyWith<$Res> get data;
}

/// @nodoc
class __$$TrainingDisplayEntityImplCopyWithImpl<$Res>
    extends _$TrainingDisplayEntityCopyWithImpl<$Res,
        _$TrainingDisplayEntityImpl>
    implements _$$TrainingDisplayEntityImplCopyWith<$Res> {
  __$$TrainingDisplayEntityImplCopyWithImpl(_$TrainingDisplayEntityImpl _value,
      $Res Function(_$TrainingDisplayEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingDisplayEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? state = null,
    Object? data = null,
    Object? transitionDuration = null,
    Object? stateChangedAt = freezed,
  }) {
    return _then(_$TrainingDisplayEntityImpl(
      state: null == state
          ? _value.state
          : state // ignore: cast_nullable_to_non_nullable
              as TrainingDisplayState,
      data: null == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as TrainingDisplayData,
      transitionDuration: null == transitionDuration
          ? _value.transitionDuration
          : transitionDuration // ignore: cast_nullable_to_non_nullable
              as Duration,
      stateChangedAt: freezed == stateChangedAt
          ? _value.stateChangedAt
          : stateChangedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$TrainingDisplayEntityImpl extends _TrainingDisplayEntity {
  const _$TrainingDisplayEntityImpl(
      {required this.state,
      required this.data,
      this.transitionDuration = const Duration(milliseconds: 1000),
      this.stateChangedAt})
      : super._();

  @override
  final TrainingDisplayState state;
  @override
  final TrainingDisplayData data;
  @override
  @JsonKey()
  final Duration transitionDuration;
  @override
  final DateTime? stateChangedAt;

  @override
  String toString() {
    return 'TrainingDisplayEntity(state: $state, data: $data, transitionDuration: $transitionDuration, stateChangedAt: $stateChangedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingDisplayEntityImpl &&
            (identical(other.state, state) || other.state == state) &&
            (identical(other.data, data) || other.data == data) &&
            (identical(other.transitionDuration, transitionDuration) ||
                other.transitionDuration == transitionDuration) &&
            (identical(other.stateChangedAt, stateChangedAt) ||
                other.stateChangedAt == stateChangedAt));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, state, data, transitionDuration, stateChangedAt);

  /// Create a copy of TrainingDisplayEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingDisplayEntityImplCopyWith<_$TrainingDisplayEntityImpl>
      get copyWith => __$$TrainingDisplayEntityImplCopyWithImpl<
          _$TrainingDisplayEntityImpl>(this, _$identity);
}

abstract class _TrainingDisplayEntity extends TrainingDisplayEntity {
  const factory _TrainingDisplayEntity(
      {required final TrainingDisplayState state,
      required final TrainingDisplayData data,
      final Duration transitionDuration,
      final DateTime? stateChangedAt}) = _$TrainingDisplayEntityImpl;
  const _TrainingDisplayEntity._() : super._();

  @override
  TrainingDisplayState get state;
  @override
  TrainingDisplayData get data;
  @override
  Duration get transitionDuration;
  @override
  DateTime? get stateChangedAt;

  /// Create a copy of TrainingDisplayEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingDisplayEntityImplCopyWith<_$TrainingDisplayEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
