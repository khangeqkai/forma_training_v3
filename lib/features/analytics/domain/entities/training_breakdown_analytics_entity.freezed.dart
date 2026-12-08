// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_breakdown_analytics_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrainingBreakdownAnalyticsEntity {
  String get id => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  String get sessionId => throw _privateConstructorUsedError;
  int get setIndex => throw _privateConstructorUsedError;
  int get repIndex => throw _privateConstructorUsedError;
  String get repType => throw _privateConstructorUsedError; // 'work' or 'rest'
  double get actualDurationSeconds => throw _privateConstructorUsedError;
  double? get actualMaxForce =>
      throw _privateConstructorUsedError; // NULL for rest reps
  double? get actualAvgForce =>
      throw _privateConstructorUsedError; // NULL for rest reps
  double get timeAboveTargetSeconds => throw _privateConstructorUsedError;
  String get repOutcome =>
      throw _privateConstructorUsedError; // work: 'success'/'failed_low_force'/'skipped', rest: 'completed'/'skipped'
  Uint8List? get temporalBlobData =>
      throw _privateConstructorUsedError; // empty/null for rest reps
  /// True when the rep holds a force recording that could not be read
  /// (its stored text is not valid Base64). [temporalBlobData] is then
  /// null, but the rep did record force data.
  bool get temporalBlobUnreadable => throw _privateConstructorUsedError;
  DateTime get startedAt => throw _privateConstructorUsedError;
  DateTime get completedAt => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Create a copy of TrainingBreakdownAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingBreakdownAnalyticsEntityCopyWith<TrainingBreakdownAnalyticsEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingBreakdownAnalyticsEntityCopyWith<$Res> {
  factory $TrainingBreakdownAnalyticsEntityCopyWith(
          TrainingBreakdownAnalyticsEntity value,
          $Res Function(TrainingBreakdownAnalyticsEntity) then) =
      _$TrainingBreakdownAnalyticsEntityCopyWithImpl<$Res,
          TrainingBreakdownAnalyticsEntity>;
  @useResult
  $Res call(
      {String id,
      String userId,
      String sessionId,
      int setIndex,
      int repIndex,
      String repType,
      double actualDurationSeconds,
      double? actualMaxForce,
      double? actualAvgForce,
      double timeAboveTargetSeconds,
      String repOutcome,
      Uint8List? temporalBlobData,
      bool temporalBlobUnreadable,
      DateTime startedAt,
      DateTime completedAt,
      DateTime createdAt});
}

/// @nodoc
class _$TrainingBreakdownAnalyticsEntityCopyWithImpl<$Res,
        $Val extends TrainingBreakdownAnalyticsEntity>
    implements $TrainingBreakdownAnalyticsEntityCopyWith<$Res> {
  _$TrainingBreakdownAnalyticsEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingBreakdownAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? sessionId = null,
    Object? setIndex = null,
    Object? repIndex = null,
    Object? repType = null,
    Object? actualDurationSeconds = null,
    Object? actualMaxForce = freezed,
    Object? actualAvgForce = freezed,
    Object? timeAboveTargetSeconds = null,
    Object? repOutcome = null,
    Object? temporalBlobData = freezed,
    Object? temporalBlobUnreadable = null,
    Object? startedAt = null,
    Object? completedAt = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      setIndex: null == setIndex
          ? _value.setIndex
          : setIndex // ignore: cast_nullable_to_non_nullable
              as int,
      repIndex: null == repIndex
          ? _value.repIndex
          : repIndex // ignore: cast_nullable_to_non_nullable
              as int,
      repType: null == repType
          ? _value.repType
          : repType // ignore: cast_nullable_to_non_nullable
              as String,
      actualDurationSeconds: null == actualDurationSeconds
          ? _value.actualDurationSeconds
          : actualDurationSeconds // ignore: cast_nullable_to_non_nullable
              as double,
      actualMaxForce: freezed == actualMaxForce
          ? _value.actualMaxForce
          : actualMaxForce // ignore: cast_nullable_to_non_nullable
              as double?,
      actualAvgForce: freezed == actualAvgForce
          ? _value.actualAvgForce
          : actualAvgForce // ignore: cast_nullable_to_non_nullable
              as double?,
      timeAboveTargetSeconds: null == timeAboveTargetSeconds
          ? _value.timeAboveTargetSeconds
          : timeAboveTargetSeconds // ignore: cast_nullable_to_non_nullable
              as double,
      repOutcome: null == repOutcome
          ? _value.repOutcome
          : repOutcome // ignore: cast_nullable_to_non_nullable
              as String,
      temporalBlobData: freezed == temporalBlobData
          ? _value.temporalBlobData
          : temporalBlobData // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      temporalBlobUnreadable: null == temporalBlobUnreadable
          ? _value.temporalBlobUnreadable
          : temporalBlobUnreadable // ignore: cast_nullable_to_non_nullable
              as bool,
      startedAt: null == startedAt
          ? _value.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completedAt: null == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingBreakdownAnalyticsEntityImplCopyWith<$Res>
    implements $TrainingBreakdownAnalyticsEntityCopyWith<$Res> {
  factory _$$TrainingBreakdownAnalyticsEntityImplCopyWith(
          _$TrainingBreakdownAnalyticsEntityImpl value,
          $Res Function(_$TrainingBreakdownAnalyticsEntityImpl) then) =
      __$$TrainingBreakdownAnalyticsEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String userId,
      String sessionId,
      int setIndex,
      int repIndex,
      String repType,
      double actualDurationSeconds,
      double? actualMaxForce,
      double? actualAvgForce,
      double timeAboveTargetSeconds,
      String repOutcome,
      Uint8List? temporalBlobData,
      bool temporalBlobUnreadable,
      DateTime startedAt,
      DateTime completedAt,
      DateTime createdAt});
}

/// @nodoc
class __$$TrainingBreakdownAnalyticsEntityImplCopyWithImpl<$Res>
    extends _$TrainingBreakdownAnalyticsEntityCopyWithImpl<$Res,
        _$TrainingBreakdownAnalyticsEntityImpl>
    implements _$$TrainingBreakdownAnalyticsEntityImplCopyWith<$Res> {
  __$$TrainingBreakdownAnalyticsEntityImplCopyWithImpl(
      _$TrainingBreakdownAnalyticsEntityImpl _value,
      $Res Function(_$TrainingBreakdownAnalyticsEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingBreakdownAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? sessionId = null,
    Object? setIndex = null,
    Object? repIndex = null,
    Object? repType = null,
    Object? actualDurationSeconds = null,
    Object? actualMaxForce = freezed,
    Object? actualAvgForce = freezed,
    Object? timeAboveTargetSeconds = null,
    Object? repOutcome = null,
    Object? temporalBlobData = freezed,
    Object? temporalBlobUnreadable = null,
    Object? startedAt = null,
    Object? completedAt = null,
    Object? createdAt = null,
  }) {
    return _then(_$TrainingBreakdownAnalyticsEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      setIndex: null == setIndex
          ? _value.setIndex
          : setIndex // ignore: cast_nullable_to_non_nullable
              as int,
      repIndex: null == repIndex
          ? _value.repIndex
          : repIndex // ignore: cast_nullable_to_non_nullable
              as int,
      repType: null == repType
          ? _value.repType
          : repType // ignore: cast_nullable_to_non_nullable
              as String,
      actualDurationSeconds: null == actualDurationSeconds
          ? _value.actualDurationSeconds
          : actualDurationSeconds // ignore: cast_nullable_to_non_nullable
              as double,
      actualMaxForce: freezed == actualMaxForce
          ? _value.actualMaxForce
          : actualMaxForce // ignore: cast_nullable_to_non_nullable
              as double?,
      actualAvgForce: freezed == actualAvgForce
          ? _value.actualAvgForce
          : actualAvgForce // ignore: cast_nullable_to_non_nullable
              as double?,
      timeAboveTargetSeconds: null == timeAboveTargetSeconds
          ? _value.timeAboveTargetSeconds
          : timeAboveTargetSeconds // ignore: cast_nullable_to_non_nullable
              as double,
      repOutcome: null == repOutcome
          ? _value.repOutcome
          : repOutcome // ignore: cast_nullable_to_non_nullable
              as String,
      temporalBlobData: freezed == temporalBlobData
          ? _value.temporalBlobData
          : temporalBlobData // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      temporalBlobUnreadable: null == temporalBlobUnreadable
          ? _value.temporalBlobUnreadable
          : temporalBlobUnreadable // ignore: cast_nullable_to_non_nullable
              as bool,
      startedAt: null == startedAt
          ? _value.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completedAt: null == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$TrainingBreakdownAnalyticsEntityImpl
    extends _TrainingBreakdownAnalyticsEntity {
  const _$TrainingBreakdownAnalyticsEntityImpl(
      {required this.id,
      required this.userId,
      required this.sessionId,
      required this.setIndex,
      required this.repIndex,
      required this.repType,
      required this.actualDurationSeconds,
      this.actualMaxForce,
      this.actualAvgForce,
      required this.timeAboveTargetSeconds,
      required this.repOutcome,
      this.temporalBlobData,
      this.temporalBlobUnreadable = false,
      required this.startedAt,
      required this.completedAt,
      required this.createdAt})
      : super._();

  @override
  final String id;
  @override
  final String userId;
  @override
  final String sessionId;
  @override
  final int setIndex;
  @override
  final int repIndex;
  @override
  final String repType;
// 'work' or 'rest'
  @override
  final double actualDurationSeconds;
  @override
  final double? actualMaxForce;
// NULL for rest reps
  @override
  final double? actualAvgForce;
// NULL for rest reps
  @override
  final double timeAboveTargetSeconds;
  @override
  final String repOutcome;
// work: 'success'/'failed_low_force'/'skipped', rest: 'completed'/'skipped'
  @override
  final Uint8List? temporalBlobData;
// empty/null for rest reps
  /// True when the rep holds a force recording that could not be read
  /// (its stored text is not valid Base64). [temporalBlobData] is then
  /// null, but the rep did record force data.
  @override
  @JsonKey()
  final bool temporalBlobUnreadable;
  @override
  final DateTime startedAt;
  @override
  final DateTime completedAt;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'TrainingBreakdownAnalyticsEntity(id: $id, userId: $userId, sessionId: $sessionId, setIndex: $setIndex, repIndex: $repIndex, repType: $repType, actualDurationSeconds: $actualDurationSeconds, actualMaxForce: $actualMaxForce, actualAvgForce: $actualAvgForce, timeAboveTargetSeconds: $timeAboveTargetSeconds, repOutcome: $repOutcome, temporalBlobData: $temporalBlobData, temporalBlobUnreadable: $temporalBlobUnreadable, startedAt: $startedAt, completedAt: $completedAt, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingBreakdownAnalyticsEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.setIndex, setIndex) ||
                other.setIndex == setIndex) &&
            (identical(other.repIndex, repIndex) ||
                other.repIndex == repIndex) &&
            (identical(other.repType, repType) || other.repType == repType) &&
            (identical(other.actualDurationSeconds, actualDurationSeconds) ||
                other.actualDurationSeconds == actualDurationSeconds) &&
            (identical(other.actualMaxForce, actualMaxForce) ||
                other.actualMaxForce == actualMaxForce) &&
            (identical(other.actualAvgForce, actualAvgForce) ||
                other.actualAvgForce == actualAvgForce) &&
            (identical(other.timeAboveTargetSeconds, timeAboveTargetSeconds) ||
                other.timeAboveTargetSeconds == timeAboveTargetSeconds) &&
            (identical(other.repOutcome, repOutcome) ||
                other.repOutcome == repOutcome) &&
            const DeepCollectionEquality()
                .equals(other.temporalBlobData, temporalBlobData) &&
            (identical(other.temporalBlobUnreadable, temporalBlobUnreadable) ||
                other.temporalBlobUnreadable == temporalBlobUnreadable) &&
            (identical(other.startedAt, startedAt) ||
                other.startedAt == startedAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      sessionId,
      setIndex,
      repIndex,
      repType,
      actualDurationSeconds,
      actualMaxForce,
      actualAvgForce,
      timeAboveTargetSeconds,
      repOutcome,
      const DeepCollectionEquality().hash(temporalBlobData),
      temporalBlobUnreadable,
      startedAt,
      completedAt,
      createdAt);

  /// Create a copy of TrainingBreakdownAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingBreakdownAnalyticsEntityImplCopyWith<
          _$TrainingBreakdownAnalyticsEntityImpl>
      get copyWith => __$$TrainingBreakdownAnalyticsEntityImplCopyWithImpl<
          _$TrainingBreakdownAnalyticsEntityImpl>(this, _$identity);
}

abstract class _TrainingBreakdownAnalyticsEntity
    extends TrainingBreakdownAnalyticsEntity {
  const factory _TrainingBreakdownAnalyticsEntity(
          {required final String id,
          required final String userId,
          required final String sessionId,
          required final int setIndex,
          required final int repIndex,
          required final String repType,
          required final double actualDurationSeconds,
          final double? actualMaxForce,
          final double? actualAvgForce,
          required final double timeAboveTargetSeconds,
          required final String repOutcome,
          final Uint8List? temporalBlobData,
          final bool temporalBlobUnreadable,
          required final DateTime startedAt,
          required final DateTime completedAt,
          required final DateTime createdAt}) =
      _$TrainingBreakdownAnalyticsEntityImpl;
  const _TrainingBreakdownAnalyticsEntity._() : super._();

  @override
  String get id;
  @override
  String get userId;
  @override
  String get sessionId;
  @override
  int get setIndex;
  @override
  int get repIndex;
  @override
  String get repType; // 'work' or 'rest'
  @override
  double get actualDurationSeconds;
  @override
  double? get actualMaxForce; // NULL for rest reps
  @override
  double? get actualAvgForce; // NULL for rest reps
  @override
  double get timeAboveTargetSeconds;
  @override
  String
      get repOutcome; // work: 'success'/'failed_low_force'/'skipped', rest: 'completed'/'skipped'
  @override
  Uint8List? get temporalBlobData; // empty/null for rest reps
  /// True when the rep holds a force recording that could not be read
  /// (its stored text is not valid Base64). [temporalBlobData] is then
  /// null, but the rep did record force data.
  @override
  bool get temporalBlobUnreadable;
  @override
  DateTime get startedAt;
  @override
  DateTime get completedAt;
  @override
  DateTime get createdAt;

  /// Create a copy of TrainingBreakdownAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingBreakdownAnalyticsEntityImplCopyWith<
          _$TrainingBreakdownAnalyticsEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
