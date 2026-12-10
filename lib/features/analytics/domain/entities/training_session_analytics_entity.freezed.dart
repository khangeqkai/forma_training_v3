// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_session_analytics_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrainingSessionAnalyticsEntity {
  String get id => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  TrainingProfileSnapshot get trainingProfileSnapshot =>
      throw _privateConstructorUsedError;
  String get sessionRating => throw _privateConstructorUsedError;
  DeviceSnapshot? get deviceSnapshot => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  ClimbingMetricsSnapshot? get climbingMetricsSnapshot =>
      throw _privateConstructorUsedError;
  List<List<int>> get completionMap => throw _privateConstructorUsedError;
  double get actualDurationSeconds => throw _privateConstructorUsedError;
  bool get allRepsCompleted => throw _privateConstructorUsedError;
  DateTime get startedAt => throw _privateConstructorUsedError;
  DateTime get completedAt => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Create a copy of TrainingSessionAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingSessionAnalyticsEntityCopyWith<TrainingSessionAnalyticsEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingSessionAnalyticsEntityCopyWith<$Res> {
  factory $TrainingSessionAnalyticsEntityCopyWith(
          TrainingSessionAnalyticsEntity value,
          $Res Function(TrainingSessionAnalyticsEntity) then) =
      _$TrainingSessionAnalyticsEntityCopyWithImpl<$Res,
          TrainingSessionAnalyticsEntity>;
  @useResult
  $Res call(
      {String id,
      String userId,
      TrainingProfileSnapshot trainingProfileSnapshot,
      String sessionRating,
      DeviceSnapshot? deviceSnapshot,
      String? notes,
      ClimbingMetricsSnapshot? climbingMetricsSnapshot,
      List<List<int>> completionMap,
      double actualDurationSeconds,
      bool allRepsCompleted,
      DateTime startedAt,
      DateTime completedAt,
      DateTime createdAt});

  $TrainingProfileSnapshotCopyWith<$Res> get trainingProfileSnapshot;
  $DeviceSnapshotCopyWith<$Res>? get deviceSnapshot;
  $ClimbingMetricsSnapshotCopyWith<$Res>? get climbingMetricsSnapshot;
}

/// @nodoc
class _$TrainingSessionAnalyticsEntityCopyWithImpl<$Res,
        $Val extends TrainingSessionAnalyticsEntity>
    implements $TrainingSessionAnalyticsEntityCopyWith<$Res> {
  _$TrainingSessionAnalyticsEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingSessionAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? trainingProfileSnapshot = null,
    Object? sessionRating = null,
    Object? deviceSnapshot = freezed,
    Object? notes = freezed,
    Object? climbingMetricsSnapshot = freezed,
    Object? completionMap = null,
    Object? actualDurationSeconds = null,
    Object? allRepsCompleted = null,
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
      trainingProfileSnapshot: null == trainingProfileSnapshot
          ? _value.trainingProfileSnapshot
          : trainingProfileSnapshot // ignore: cast_nullable_to_non_nullable
              as TrainingProfileSnapshot,
      sessionRating: null == sessionRating
          ? _value.sessionRating
          : sessionRating // ignore: cast_nullable_to_non_nullable
              as String,
      deviceSnapshot: freezed == deviceSnapshot
          ? _value.deviceSnapshot
          : deviceSnapshot // ignore: cast_nullable_to_non_nullable
              as DeviceSnapshot?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      climbingMetricsSnapshot: freezed == climbingMetricsSnapshot
          ? _value.climbingMetricsSnapshot
          : climbingMetricsSnapshot // ignore: cast_nullable_to_non_nullable
              as ClimbingMetricsSnapshot?,
      completionMap: null == completionMap
          ? _value.completionMap
          : completionMap // ignore: cast_nullable_to_non_nullable
              as List<List<int>>,
      actualDurationSeconds: null == actualDurationSeconds
          ? _value.actualDurationSeconds
          : actualDurationSeconds // ignore: cast_nullable_to_non_nullable
              as double,
      allRepsCompleted: null == allRepsCompleted
          ? _value.allRepsCompleted
          : allRepsCompleted // ignore: cast_nullable_to_non_nullable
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

  /// Create a copy of TrainingSessionAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrainingProfileSnapshotCopyWith<$Res> get trainingProfileSnapshot {
    return $TrainingProfileSnapshotCopyWith<$Res>(
        _value.trainingProfileSnapshot, (value) {
      return _then(_value.copyWith(trainingProfileSnapshot: value) as $Val);
    });
  }

  /// Create a copy of TrainingSessionAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $DeviceSnapshotCopyWith<$Res>? get deviceSnapshot {
    if (_value.deviceSnapshot == null) {
      return null;
    }

    return $DeviceSnapshotCopyWith<$Res>(_value.deviceSnapshot!, (value) {
      return _then(_value.copyWith(deviceSnapshot: value) as $Val);
    });
  }

  /// Create a copy of TrainingSessionAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ClimbingMetricsSnapshotCopyWith<$Res>? get climbingMetricsSnapshot {
    if (_value.climbingMetricsSnapshot == null) {
      return null;
    }

    return $ClimbingMetricsSnapshotCopyWith<$Res>(
        _value.climbingMetricsSnapshot!, (value) {
      return _then(_value.copyWith(climbingMetricsSnapshot: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TrainingSessionAnalyticsEntityImplCopyWith<$Res>
    implements $TrainingSessionAnalyticsEntityCopyWith<$Res> {
  factory _$$TrainingSessionAnalyticsEntityImplCopyWith(
          _$TrainingSessionAnalyticsEntityImpl value,
          $Res Function(_$TrainingSessionAnalyticsEntityImpl) then) =
      __$$TrainingSessionAnalyticsEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String userId,
      TrainingProfileSnapshot trainingProfileSnapshot,
      String sessionRating,
      DeviceSnapshot? deviceSnapshot,
      String? notes,
      ClimbingMetricsSnapshot? climbingMetricsSnapshot,
      List<List<int>> completionMap,
      double actualDurationSeconds,
      bool allRepsCompleted,
      DateTime startedAt,
      DateTime completedAt,
      DateTime createdAt});

  @override
  $TrainingProfileSnapshotCopyWith<$Res> get trainingProfileSnapshot;
  @override
  $DeviceSnapshotCopyWith<$Res>? get deviceSnapshot;
  @override
  $ClimbingMetricsSnapshotCopyWith<$Res>? get climbingMetricsSnapshot;
}

/// @nodoc
class __$$TrainingSessionAnalyticsEntityImplCopyWithImpl<$Res>
    extends _$TrainingSessionAnalyticsEntityCopyWithImpl<$Res,
        _$TrainingSessionAnalyticsEntityImpl>
    implements _$$TrainingSessionAnalyticsEntityImplCopyWith<$Res> {
  __$$TrainingSessionAnalyticsEntityImplCopyWithImpl(
      _$TrainingSessionAnalyticsEntityImpl _value,
      $Res Function(_$TrainingSessionAnalyticsEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingSessionAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? trainingProfileSnapshot = null,
    Object? sessionRating = null,
    Object? deviceSnapshot = freezed,
    Object? notes = freezed,
    Object? climbingMetricsSnapshot = freezed,
    Object? completionMap = null,
    Object? actualDurationSeconds = null,
    Object? allRepsCompleted = null,
    Object? startedAt = null,
    Object? completedAt = null,
    Object? createdAt = null,
  }) {
    return _then(_$TrainingSessionAnalyticsEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      trainingProfileSnapshot: null == trainingProfileSnapshot
          ? _value.trainingProfileSnapshot
          : trainingProfileSnapshot // ignore: cast_nullable_to_non_nullable
              as TrainingProfileSnapshot,
      sessionRating: null == sessionRating
          ? _value.sessionRating
          : sessionRating // ignore: cast_nullable_to_non_nullable
              as String,
      deviceSnapshot: freezed == deviceSnapshot
          ? _value.deviceSnapshot
          : deviceSnapshot // ignore: cast_nullable_to_non_nullable
              as DeviceSnapshot?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      climbingMetricsSnapshot: freezed == climbingMetricsSnapshot
          ? _value.climbingMetricsSnapshot
          : climbingMetricsSnapshot // ignore: cast_nullable_to_non_nullable
              as ClimbingMetricsSnapshot?,
      completionMap: null == completionMap
          ? _value._completionMap
          : completionMap // ignore: cast_nullable_to_non_nullable
              as List<List<int>>,
      actualDurationSeconds: null == actualDurationSeconds
          ? _value.actualDurationSeconds
          : actualDurationSeconds // ignore: cast_nullable_to_non_nullable
              as double,
      allRepsCompleted: null == allRepsCompleted
          ? _value.allRepsCompleted
          : allRepsCompleted // ignore: cast_nullable_to_non_nullable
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

class _$TrainingSessionAnalyticsEntityImpl
    extends _TrainingSessionAnalyticsEntity {
  const _$TrainingSessionAnalyticsEntityImpl(
      {required this.id,
      required this.userId,
      required this.trainingProfileSnapshot,
      required this.sessionRating,
      this.deviceSnapshot,
      this.notes,
      this.climbingMetricsSnapshot,
      required final List<List<int>> completionMap,
      required this.actualDurationSeconds,
      required this.allRepsCompleted,
      required this.startedAt,
      required this.completedAt,
      required this.createdAt})
      : _completionMap = completionMap,
        super._();

  @override
  final String id;
  @override
  final String userId;
  @override
  final TrainingProfileSnapshot trainingProfileSnapshot;
  @override
  final String sessionRating;
  @override
  final DeviceSnapshot? deviceSnapshot;
  @override
  final String? notes;
  @override
  final ClimbingMetricsSnapshot? climbingMetricsSnapshot;
  final List<List<int>> _completionMap;
  @override
  List<List<int>> get completionMap {
    if (_completionMap is EqualUnmodifiableListView) return _completionMap;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_completionMap);
  }

  @override
  final double actualDurationSeconds;
  @override
  final bool allRepsCompleted;
  @override
  final DateTime startedAt;
  @override
  final DateTime completedAt;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'TrainingSessionAnalyticsEntity(id: $id, userId: $userId, trainingProfileSnapshot: $trainingProfileSnapshot, sessionRating: $sessionRating, deviceSnapshot: $deviceSnapshot, notes: $notes, climbingMetricsSnapshot: $climbingMetricsSnapshot, completionMap: $completionMap, actualDurationSeconds: $actualDurationSeconds, allRepsCompleted: $allRepsCompleted, startedAt: $startedAt, completedAt: $completedAt, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingSessionAnalyticsEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(
                    other.trainingProfileSnapshot, trainingProfileSnapshot) ||
                other.trainingProfileSnapshot == trainingProfileSnapshot) &&
            (identical(other.sessionRating, sessionRating) ||
                other.sessionRating == sessionRating) &&
            (identical(other.deviceSnapshot, deviceSnapshot) ||
                other.deviceSnapshot == deviceSnapshot) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(
                    other.climbingMetricsSnapshot, climbingMetricsSnapshot) ||
                other.climbingMetricsSnapshot == climbingMetricsSnapshot) &&
            const DeepCollectionEquality()
                .equals(other._completionMap, _completionMap) &&
            (identical(other.actualDurationSeconds, actualDurationSeconds) ||
                other.actualDurationSeconds == actualDurationSeconds) &&
            (identical(other.allRepsCompleted, allRepsCompleted) ||
                other.allRepsCompleted == allRepsCompleted) &&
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
      trainingProfileSnapshot,
      sessionRating,
      deviceSnapshot,
      notes,
      climbingMetricsSnapshot,
      const DeepCollectionEquality().hash(_completionMap),
      actualDurationSeconds,
      allRepsCompleted,
      startedAt,
      completedAt,
      createdAt);

  /// Create a copy of TrainingSessionAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingSessionAnalyticsEntityImplCopyWith<
          _$TrainingSessionAnalyticsEntityImpl>
      get copyWith => __$$TrainingSessionAnalyticsEntityImplCopyWithImpl<
          _$TrainingSessionAnalyticsEntityImpl>(this, _$identity);
}

abstract class _TrainingSessionAnalyticsEntity
    extends TrainingSessionAnalyticsEntity {
  const factory _TrainingSessionAnalyticsEntity(
          {required final String id,
          required final String userId,
          required final TrainingProfileSnapshot trainingProfileSnapshot,
          required final String sessionRating,
          final DeviceSnapshot? deviceSnapshot,
          final String? notes,
          final ClimbingMetricsSnapshot? climbingMetricsSnapshot,
          required final List<List<int>> completionMap,
          required final double actualDurationSeconds,
          required final bool allRepsCompleted,
          required final DateTime startedAt,
          required final DateTime completedAt,
          required final DateTime createdAt}) =
      _$TrainingSessionAnalyticsEntityImpl;
  const _TrainingSessionAnalyticsEntity._() : super._();

  @override
  String get id;
  @override
  String get userId;
  @override
  TrainingProfileSnapshot get trainingProfileSnapshot;
  @override
  String get sessionRating;
  @override
  DeviceSnapshot? get deviceSnapshot;
  @override
  String? get notes;
  @override
  ClimbingMetricsSnapshot? get climbingMetricsSnapshot;
  @override
  List<List<int>> get completionMap;
  @override
  double get actualDurationSeconds;
  @override
  bool get allRepsCompleted;
  @override
  DateTime get startedAt;
  @override
  DateTime get completedAt;
  @override
  DateTime get createdAt;

  /// Create a copy of TrainingSessionAnalyticsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingSessionAnalyticsEntityImplCopyWith<
          _$TrainingSessionAnalyticsEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TrainingProfileSnapshot {
  /// Id of the training profile the session ran ('i' in JSON). Null only
  /// for sessions saved before the id was written.
  String? get profileId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError; // 'n' in JSON
  String get deviceId => throw _privateConstructorUsedError; // 'd' in JSON
  String get targetPowerMode =>
      throw _privateConstructorUsedError; // 'm' in JSON
  List<SetSnapshot> get sets => throw _privateConstructorUsedError;

  /// Create a copy of TrainingProfileSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingProfileSnapshotCopyWith<TrainingProfileSnapshot> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingProfileSnapshotCopyWith<$Res> {
  factory $TrainingProfileSnapshotCopyWith(TrainingProfileSnapshot value,
          $Res Function(TrainingProfileSnapshot) then) =
      _$TrainingProfileSnapshotCopyWithImpl<$Res, TrainingProfileSnapshot>;
  @useResult
  $Res call(
      {String? profileId,
      String name,
      String deviceId,
      String targetPowerMode,
      List<SetSnapshot> sets});
}

/// @nodoc
class _$TrainingProfileSnapshotCopyWithImpl<$Res,
        $Val extends TrainingProfileSnapshot>
    implements $TrainingProfileSnapshotCopyWith<$Res> {
  _$TrainingProfileSnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingProfileSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? profileId = freezed,
    Object? name = null,
    Object? deviceId = null,
    Object? targetPowerMode = null,
    Object? sets = null,
  }) {
    return _then(_value.copyWith(
      profileId: freezed == profileId
          ? _value.profileId
          : profileId // ignore: cast_nullable_to_non_nullable
              as String?,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      targetPowerMode: null == targetPowerMode
          ? _value.targetPowerMode
          : targetPowerMode // ignore: cast_nullable_to_non_nullable
              as String,
      sets: null == sets
          ? _value.sets
          : sets // ignore: cast_nullable_to_non_nullable
              as List<SetSnapshot>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingProfileSnapshotImplCopyWith<$Res>
    implements $TrainingProfileSnapshotCopyWith<$Res> {
  factory _$$TrainingProfileSnapshotImplCopyWith(
          _$TrainingProfileSnapshotImpl value,
          $Res Function(_$TrainingProfileSnapshotImpl) then) =
      __$$TrainingProfileSnapshotImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? profileId,
      String name,
      String deviceId,
      String targetPowerMode,
      List<SetSnapshot> sets});
}

/// @nodoc
class __$$TrainingProfileSnapshotImplCopyWithImpl<$Res>
    extends _$TrainingProfileSnapshotCopyWithImpl<$Res,
        _$TrainingProfileSnapshotImpl>
    implements _$$TrainingProfileSnapshotImplCopyWith<$Res> {
  __$$TrainingProfileSnapshotImplCopyWithImpl(
      _$TrainingProfileSnapshotImpl _value,
      $Res Function(_$TrainingProfileSnapshotImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingProfileSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? profileId = freezed,
    Object? name = null,
    Object? deviceId = null,
    Object? targetPowerMode = null,
    Object? sets = null,
  }) {
    return _then(_$TrainingProfileSnapshotImpl(
      profileId: freezed == profileId
          ? _value.profileId
          : profileId // ignore: cast_nullable_to_non_nullable
              as String?,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      targetPowerMode: null == targetPowerMode
          ? _value.targetPowerMode
          : targetPowerMode // ignore: cast_nullable_to_non_nullable
              as String,
      sets: null == sets
          ? _value._sets
          : sets // ignore: cast_nullable_to_non_nullable
              as List<SetSnapshot>,
    ));
  }
}

/// @nodoc

class _$TrainingProfileSnapshotImpl implements _TrainingProfileSnapshot {
  const _$TrainingProfileSnapshotImpl(
      {this.profileId,
      required this.name,
      required this.deviceId,
      required this.targetPowerMode,
      required final List<SetSnapshot> sets})
      : _sets = sets;

  /// Id of the training profile the session ran ('i' in JSON). Null only
  /// for sessions saved before the id was written.
  @override
  final String? profileId;
  @override
  final String name;
// 'n' in JSON
  @override
  final String deviceId;
// 'd' in JSON
  @override
  final String targetPowerMode;
// 'm' in JSON
  final List<SetSnapshot> _sets;
// 'm' in JSON
  @override
  List<SetSnapshot> get sets {
    if (_sets is EqualUnmodifiableListView) return _sets;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sets);
  }

  @override
  String toString() {
    return 'TrainingProfileSnapshot(profileId: $profileId, name: $name, deviceId: $deviceId, targetPowerMode: $targetPowerMode, sets: $sets)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingProfileSnapshotImpl &&
            (identical(other.profileId, profileId) ||
                other.profileId == profileId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.targetPowerMode, targetPowerMode) ||
                other.targetPowerMode == targetPowerMode) &&
            const DeepCollectionEquality().equals(other._sets, _sets));
  }

  @override
  int get hashCode => Object.hash(runtimeType, profileId, name, deviceId,
      targetPowerMode, const DeepCollectionEquality().hash(_sets));

  /// Create a copy of TrainingProfileSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingProfileSnapshotImplCopyWith<_$TrainingProfileSnapshotImpl>
      get copyWith => __$$TrainingProfileSnapshotImplCopyWithImpl<
          _$TrainingProfileSnapshotImpl>(this, _$identity);
}

abstract class _TrainingProfileSnapshot implements TrainingProfileSnapshot {
  const factory _TrainingProfileSnapshot(
      {final String? profileId,
      required final String name,
      required final String deviceId,
      required final String targetPowerMode,
      required final List<SetSnapshot> sets}) = _$TrainingProfileSnapshotImpl;

  /// Id of the training profile the session ran ('i' in JSON). Null only
  /// for sessions saved before the id was written.
  @override
  String? get profileId;
  @override
  String get name; // 'n' in JSON
  @override
  String get deviceId; // 'd' in JSON
  @override
  String get targetPowerMode; // 'm' in JSON
  @override
  List<SetSnapshot> get sets;

  /// Create a copy of TrainingProfileSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingProfileSnapshotImplCopyWith<_$TrainingProfileSnapshotImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$SetSnapshot {
  String get id => throw _privateConstructorUsedError;
  String? get name => throw _privateConstructorUsedError;
  List<RepSnapshot> get repetitions => throw _privateConstructorUsedError;
  int get orderIndex => throw _privateConstructorUsedError;

  /// Create a copy of SetSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SetSnapshotCopyWith<SetSnapshot> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SetSnapshotCopyWith<$Res> {
  factory $SetSnapshotCopyWith(
          SetSnapshot value, $Res Function(SetSnapshot) then) =
      _$SetSnapshotCopyWithImpl<$Res, SetSnapshot>;
  @useResult
  $Res call(
      {String id, String? name, List<RepSnapshot> repetitions, int orderIndex});
}

/// @nodoc
class _$SetSnapshotCopyWithImpl<$Res, $Val extends SetSnapshot>
    implements $SetSnapshotCopyWith<$Res> {
  _$SetSnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SetSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = freezed,
    Object? repetitions = null,
    Object? orderIndex = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      repetitions: null == repetitions
          ? _value.repetitions
          : repetitions // ignore: cast_nullable_to_non_nullable
              as List<RepSnapshot>,
      orderIndex: null == orderIndex
          ? _value.orderIndex
          : orderIndex // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SetSnapshotImplCopyWith<$Res>
    implements $SetSnapshotCopyWith<$Res> {
  factory _$$SetSnapshotImplCopyWith(
          _$SetSnapshotImpl value, $Res Function(_$SetSnapshotImpl) then) =
      __$$SetSnapshotImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id, String? name, List<RepSnapshot> repetitions, int orderIndex});
}

/// @nodoc
class __$$SetSnapshotImplCopyWithImpl<$Res>
    extends _$SetSnapshotCopyWithImpl<$Res, _$SetSnapshotImpl>
    implements _$$SetSnapshotImplCopyWith<$Res> {
  __$$SetSnapshotImplCopyWithImpl(
      _$SetSnapshotImpl _value, $Res Function(_$SetSnapshotImpl) _then)
      : super(_value, _then);

  /// Create a copy of SetSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = freezed,
    Object? repetitions = null,
    Object? orderIndex = null,
  }) {
    return _then(_$SetSnapshotImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      repetitions: null == repetitions
          ? _value._repetitions
          : repetitions // ignore: cast_nullable_to_non_nullable
              as List<RepSnapshot>,
      orderIndex: null == orderIndex
          ? _value.orderIndex
          : orderIndex // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$SetSnapshotImpl implements _SetSnapshot {
  const _$SetSnapshotImpl(
      {required this.id,
      this.name,
      required final List<RepSnapshot> repetitions,
      required this.orderIndex})
      : _repetitions = repetitions;

  @override
  final String id;
  @override
  final String? name;
  final List<RepSnapshot> _repetitions;
  @override
  List<RepSnapshot> get repetitions {
    if (_repetitions is EqualUnmodifiableListView) return _repetitions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_repetitions);
  }

  @override
  final int orderIndex;

  @override
  String toString() {
    return 'SetSnapshot(id: $id, name: $name, repetitions: $repetitions, orderIndex: $orderIndex)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SetSnapshotImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            const DeepCollectionEquality()
                .equals(other._repetitions, _repetitions) &&
            (identical(other.orderIndex, orderIndex) ||
                other.orderIndex == orderIndex));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, name,
      const DeepCollectionEquality().hash(_repetitions), orderIndex);

  /// Create a copy of SetSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SetSnapshotImplCopyWith<_$SetSnapshotImpl> get copyWith =>
      __$$SetSnapshotImplCopyWithImpl<_$SetSnapshotImpl>(this, _$identity);
}

abstract class _SetSnapshot implements SetSnapshot {
  const factory _SetSnapshot(
      {required final String id,
      final String? name,
      required final List<RepSnapshot> repetitions,
      required final int orderIndex}) = _$SetSnapshotImpl;

  @override
  String get id;
  @override
  String? get name;
  @override
  List<RepSnapshot> get repetitions;
  @override
  int get orderIndex;

  /// Create a copy of SetSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SetSnapshotImplCopyWith<_$SetSnapshotImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$RepSnapshot {
  String get id => throw _privateConstructorUsedError;
  String get type =>
      throw _privateConstructorUsedError; // 'left', 'right', 'rest'
  int get durationSeconds => throw _privateConstructorUsedError;
  double? get targetLoad => throw _privateConstructorUsedError;

  /// Create a copy of RepSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RepSnapshotCopyWith<RepSnapshot> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RepSnapshotCopyWith<$Res> {
  factory $RepSnapshotCopyWith(
          RepSnapshot value, $Res Function(RepSnapshot) then) =
      _$RepSnapshotCopyWithImpl<$Res, RepSnapshot>;
  @useResult
  $Res call({String id, String type, int durationSeconds, double? targetLoad});
}

/// @nodoc
class _$RepSnapshotCopyWithImpl<$Res, $Val extends RepSnapshot>
    implements $RepSnapshotCopyWith<$Res> {
  _$RepSnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RepSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? durationSeconds = null,
    Object? targetLoad = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      durationSeconds: null == durationSeconds
          ? _value.durationSeconds
          : durationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      targetLoad: freezed == targetLoad
          ? _value.targetLoad
          : targetLoad // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RepSnapshotImplCopyWith<$Res>
    implements $RepSnapshotCopyWith<$Res> {
  factory _$$RepSnapshotImplCopyWith(
          _$RepSnapshotImpl value, $Res Function(_$RepSnapshotImpl) then) =
      __$$RepSnapshotImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, String type, int durationSeconds, double? targetLoad});
}

/// @nodoc
class __$$RepSnapshotImplCopyWithImpl<$Res>
    extends _$RepSnapshotCopyWithImpl<$Res, _$RepSnapshotImpl>
    implements _$$RepSnapshotImplCopyWith<$Res> {
  __$$RepSnapshotImplCopyWithImpl(
      _$RepSnapshotImpl _value, $Res Function(_$RepSnapshotImpl) _then)
      : super(_value, _then);

  /// Create a copy of RepSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? durationSeconds = null,
    Object? targetLoad = freezed,
  }) {
    return _then(_$RepSnapshotImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      durationSeconds: null == durationSeconds
          ? _value.durationSeconds
          : durationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      targetLoad: freezed == targetLoad
          ? _value.targetLoad
          : targetLoad // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc

class _$RepSnapshotImpl implements _RepSnapshot {
  const _$RepSnapshotImpl(
      {required this.id,
      required this.type,
      required this.durationSeconds,
      this.targetLoad});

  @override
  final String id;
  @override
  final String type;
// 'left', 'right', 'rest'
  @override
  final int durationSeconds;
  @override
  final double? targetLoad;

  @override
  String toString() {
    return 'RepSnapshot(id: $id, type: $type, durationSeconds: $durationSeconds, targetLoad: $targetLoad)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RepSnapshotImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.targetLoad, targetLoad) ||
                other.targetLoad == targetLoad));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, id, type, durationSeconds, targetLoad);

  /// Create a copy of RepSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RepSnapshotImplCopyWith<_$RepSnapshotImpl> get copyWith =>
      __$$RepSnapshotImplCopyWithImpl<_$RepSnapshotImpl>(this, _$identity);
}

abstract class _RepSnapshot implements RepSnapshot {
  const factory _RepSnapshot(
      {required final String id,
      required final String type,
      required final int durationSeconds,
      final double? targetLoad}) = _$RepSnapshotImpl;

  @override
  String get id;
  @override
  String get type; // 'left', 'right', 'rest'
  @override
  int get durationSeconds;
  @override
  double? get targetLoad;

  /// Create a copy of RepSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RepSnapshotImplCopyWith<_$RepSnapshotImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DeviceSnapshot {
  String get deviceId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  double get sizeMm => throw _privateConstructorUsedError;
  String get colorHex => throw _privateConstructorUsedError;
  double? get maxLeftKg =>
      throw _privateConstructorUsedError; // Max pull left hand at time of training (v2+)
  double? get maxRightKg => throw _privateConstructorUsedError;

  /// Create a copy of DeviceSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DeviceSnapshotCopyWith<DeviceSnapshot> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DeviceSnapshotCopyWith<$Res> {
  factory $DeviceSnapshotCopyWith(
          DeviceSnapshot value, $Res Function(DeviceSnapshot) then) =
      _$DeviceSnapshotCopyWithImpl<$Res, DeviceSnapshot>;
  @useResult
  $Res call(
      {String deviceId,
      String name,
      double sizeMm,
      String colorHex,
      double? maxLeftKg,
      double? maxRightKg});
}

/// @nodoc
class _$DeviceSnapshotCopyWithImpl<$Res, $Val extends DeviceSnapshot>
    implements $DeviceSnapshotCopyWith<$Res> {
  _$DeviceSnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DeviceSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? name = null,
    Object? sizeMm = null,
    Object? colorHex = null,
    Object? maxLeftKg = freezed,
    Object? maxRightKg = freezed,
  }) {
    return _then(_value.copyWith(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      sizeMm: null == sizeMm
          ? _value.sizeMm
          : sizeMm // ignore: cast_nullable_to_non_nullable
              as double,
      colorHex: null == colorHex
          ? _value.colorHex
          : colorHex // ignore: cast_nullable_to_non_nullable
              as String,
      maxLeftKg: freezed == maxLeftKg
          ? _value.maxLeftKg
          : maxLeftKg // ignore: cast_nullable_to_non_nullable
              as double?,
      maxRightKg: freezed == maxRightKg
          ? _value.maxRightKg
          : maxRightKg // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DeviceSnapshotImplCopyWith<$Res>
    implements $DeviceSnapshotCopyWith<$Res> {
  factory _$$DeviceSnapshotImplCopyWith(_$DeviceSnapshotImpl value,
          $Res Function(_$DeviceSnapshotImpl) then) =
      __$$DeviceSnapshotImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String deviceId,
      String name,
      double sizeMm,
      String colorHex,
      double? maxLeftKg,
      double? maxRightKg});
}

/// @nodoc
class __$$DeviceSnapshotImplCopyWithImpl<$Res>
    extends _$DeviceSnapshotCopyWithImpl<$Res, _$DeviceSnapshotImpl>
    implements _$$DeviceSnapshotImplCopyWith<$Res> {
  __$$DeviceSnapshotImplCopyWithImpl(
      _$DeviceSnapshotImpl _value, $Res Function(_$DeviceSnapshotImpl) _then)
      : super(_value, _then);

  /// Create a copy of DeviceSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? name = null,
    Object? sizeMm = null,
    Object? colorHex = null,
    Object? maxLeftKg = freezed,
    Object? maxRightKg = freezed,
  }) {
    return _then(_$DeviceSnapshotImpl(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      sizeMm: null == sizeMm
          ? _value.sizeMm
          : sizeMm // ignore: cast_nullable_to_non_nullable
              as double,
      colorHex: null == colorHex
          ? _value.colorHex
          : colorHex // ignore: cast_nullable_to_non_nullable
              as String,
      maxLeftKg: freezed == maxLeftKg
          ? _value.maxLeftKg
          : maxLeftKg // ignore: cast_nullable_to_non_nullable
              as double?,
      maxRightKg: freezed == maxRightKg
          ? _value.maxRightKg
          : maxRightKg // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc

class _$DeviceSnapshotImpl implements _DeviceSnapshot {
  const _$DeviceSnapshotImpl(
      {required this.deviceId,
      required this.name,
      required this.sizeMm,
      required this.colorHex,
      this.maxLeftKg,
      this.maxRightKg});

  @override
  final String deviceId;
  @override
  final String name;
  @override
  final double sizeMm;
  @override
  final String colorHex;
  @override
  final double? maxLeftKg;
// Max pull left hand at time of training (v2+)
  @override
  final double? maxRightKg;

  @override
  String toString() {
    return 'DeviceSnapshot(deviceId: $deviceId, name: $name, sizeMm: $sizeMm, colorHex: $colorHex, maxLeftKg: $maxLeftKg, maxRightKg: $maxRightKg)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DeviceSnapshotImpl &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.sizeMm, sizeMm) || other.sizeMm == sizeMm) &&
            (identical(other.colorHex, colorHex) ||
                other.colorHex == colorHex) &&
            (identical(other.maxLeftKg, maxLeftKg) ||
                other.maxLeftKg == maxLeftKg) &&
            (identical(other.maxRightKg, maxRightKg) ||
                other.maxRightKg == maxRightKg));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, deviceId, name, sizeMm, colorHex, maxLeftKg, maxRightKg);

  /// Create a copy of DeviceSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DeviceSnapshotImplCopyWith<_$DeviceSnapshotImpl> get copyWith =>
      __$$DeviceSnapshotImplCopyWithImpl<_$DeviceSnapshotImpl>(
          this, _$identity);
}

abstract class _DeviceSnapshot implements DeviceSnapshot {
  const factory _DeviceSnapshot(
      {required final String deviceId,
      required final String name,
      required final double sizeMm,
      required final String colorHex,
      final double? maxLeftKg,
      final double? maxRightKg}) = _$DeviceSnapshotImpl;

  @override
  String get deviceId;
  @override
  String get name;
  @override
  double get sizeMm;
  @override
  String get colorHex;
  @override
  double? get maxLeftKg; // Max pull left hand at time of training (v2+)
  @override
  double? get maxRightKg;

  /// Create a copy of DeviceSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DeviceSnapshotImplCopyWith<_$DeviceSnapshotImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$ClimbingMetricsSnapshot {
  double? get weightKg => throw _privateConstructorUsedError;
  String? get boulderingScale => throw _privateConstructorUsedError;
  String? get boulderingGrade => throw _privateConstructorUsedError;
  String? get sportClimbingScale => throw _privateConstructorUsedError;
  String? get sportClimbingGrade => throw _privateConstructorUsedError;

  /// Create a copy of ClimbingMetricsSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ClimbingMetricsSnapshotCopyWith<ClimbingMetricsSnapshot> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClimbingMetricsSnapshotCopyWith<$Res> {
  factory $ClimbingMetricsSnapshotCopyWith(ClimbingMetricsSnapshot value,
          $Res Function(ClimbingMetricsSnapshot) then) =
      _$ClimbingMetricsSnapshotCopyWithImpl<$Res, ClimbingMetricsSnapshot>;
  @useResult
  $Res call(
      {double? weightKg,
      String? boulderingScale,
      String? boulderingGrade,
      String? sportClimbingScale,
      String? sportClimbingGrade});
}

/// @nodoc
class _$ClimbingMetricsSnapshotCopyWithImpl<$Res,
        $Val extends ClimbingMetricsSnapshot>
    implements $ClimbingMetricsSnapshotCopyWith<$Res> {
  _$ClimbingMetricsSnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ClimbingMetricsSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? weightKg = freezed,
    Object? boulderingScale = freezed,
    Object? boulderingGrade = freezed,
    Object? sportClimbingScale = freezed,
    Object? sportClimbingGrade = freezed,
  }) {
    return _then(_value.copyWith(
      weightKg: freezed == weightKg
          ? _value.weightKg
          : weightKg // ignore: cast_nullable_to_non_nullable
              as double?,
      boulderingScale: freezed == boulderingScale
          ? _value.boulderingScale
          : boulderingScale // ignore: cast_nullable_to_non_nullable
              as String?,
      boulderingGrade: freezed == boulderingGrade
          ? _value.boulderingGrade
          : boulderingGrade // ignore: cast_nullable_to_non_nullable
              as String?,
      sportClimbingScale: freezed == sportClimbingScale
          ? _value.sportClimbingScale
          : sportClimbingScale // ignore: cast_nullable_to_non_nullable
              as String?,
      sportClimbingGrade: freezed == sportClimbingGrade
          ? _value.sportClimbingGrade
          : sportClimbingGrade // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ClimbingMetricsSnapshotImplCopyWith<$Res>
    implements $ClimbingMetricsSnapshotCopyWith<$Res> {
  factory _$$ClimbingMetricsSnapshotImplCopyWith(
          _$ClimbingMetricsSnapshotImpl value,
          $Res Function(_$ClimbingMetricsSnapshotImpl) then) =
      __$$ClimbingMetricsSnapshotImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {double? weightKg,
      String? boulderingScale,
      String? boulderingGrade,
      String? sportClimbingScale,
      String? sportClimbingGrade});
}

/// @nodoc
class __$$ClimbingMetricsSnapshotImplCopyWithImpl<$Res>
    extends _$ClimbingMetricsSnapshotCopyWithImpl<$Res,
        _$ClimbingMetricsSnapshotImpl>
    implements _$$ClimbingMetricsSnapshotImplCopyWith<$Res> {
  __$$ClimbingMetricsSnapshotImplCopyWithImpl(
      _$ClimbingMetricsSnapshotImpl _value,
      $Res Function(_$ClimbingMetricsSnapshotImpl) _then)
      : super(_value, _then);

  /// Create a copy of ClimbingMetricsSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? weightKg = freezed,
    Object? boulderingScale = freezed,
    Object? boulderingGrade = freezed,
    Object? sportClimbingScale = freezed,
    Object? sportClimbingGrade = freezed,
  }) {
    return _then(_$ClimbingMetricsSnapshotImpl(
      weightKg: freezed == weightKg
          ? _value.weightKg
          : weightKg // ignore: cast_nullable_to_non_nullable
              as double?,
      boulderingScale: freezed == boulderingScale
          ? _value.boulderingScale
          : boulderingScale // ignore: cast_nullable_to_non_nullable
              as String?,
      boulderingGrade: freezed == boulderingGrade
          ? _value.boulderingGrade
          : boulderingGrade // ignore: cast_nullable_to_non_nullable
              as String?,
      sportClimbingScale: freezed == sportClimbingScale
          ? _value.sportClimbingScale
          : sportClimbingScale // ignore: cast_nullable_to_non_nullable
              as String?,
      sportClimbingGrade: freezed == sportClimbingGrade
          ? _value.sportClimbingGrade
          : sportClimbingGrade // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ClimbingMetricsSnapshotImpl implements _ClimbingMetricsSnapshot {
  const _$ClimbingMetricsSnapshotImpl(
      {this.weightKg,
      this.boulderingScale,
      this.boulderingGrade,
      this.sportClimbingScale,
      this.sportClimbingGrade});

  @override
  final double? weightKg;
  @override
  final String? boulderingScale;
  @override
  final String? boulderingGrade;
  @override
  final String? sportClimbingScale;
  @override
  final String? sportClimbingGrade;

  @override
  String toString() {
    return 'ClimbingMetricsSnapshot(weightKg: $weightKg, boulderingScale: $boulderingScale, boulderingGrade: $boulderingGrade, sportClimbingScale: $sportClimbingScale, sportClimbingGrade: $sportClimbingGrade)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClimbingMetricsSnapshotImpl &&
            (identical(other.weightKg, weightKg) ||
                other.weightKg == weightKg) &&
            (identical(other.boulderingScale, boulderingScale) ||
                other.boulderingScale == boulderingScale) &&
            (identical(other.boulderingGrade, boulderingGrade) ||
                other.boulderingGrade == boulderingGrade) &&
            (identical(other.sportClimbingScale, sportClimbingScale) ||
                other.sportClimbingScale == sportClimbingScale) &&
            (identical(other.sportClimbingGrade, sportClimbingGrade) ||
                other.sportClimbingGrade == sportClimbingGrade));
  }

  @override
  int get hashCode => Object.hash(runtimeType, weightKg, boulderingScale,
      boulderingGrade, sportClimbingScale, sportClimbingGrade);

  /// Create a copy of ClimbingMetricsSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ClimbingMetricsSnapshotImplCopyWith<_$ClimbingMetricsSnapshotImpl>
      get copyWith => __$$ClimbingMetricsSnapshotImplCopyWithImpl<
          _$ClimbingMetricsSnapshotImpl>(this, _$identity);
}

abstract class _ClimbingMetricsSnapshot implements ClimbingMetricsSnapshot {
  const factory _ClimbingMetricsSnapshot(
      {final double? weightKg,
      final String? boulderingScale,
      final String? boulderingGrade,
      final String? sportClimbingScale,
      final String? sportClimbingGrade}) = _$ClimbingMetricsSnapshotImpl;

  @override
  double? get weightKg;
  @override
  String? get boulderingScale;
  @override
  String? get boulderingGrade;
  @override
  String? get sportClimbingScale;
  @override
  String? get sportClimbingGrade;

  /// Create a copy of ClimbingMetricsSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ClimbingMetricsSnapshotImplCopyWith<_$ClimbingMetricsSnapshotImpl>
      get copyWith => throw _privateConstructorUsedError;
}
