// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'endurance_session_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

EnduranceSessionModel _$EnduranceSessionModelFromJson(
    Map<String, dynamic> json) {
  return _EnduranceSessionModel.fromJson(json);
}

/// @nodoc
mixin _$EnduranceSessionModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  String get userId =>
      throw _privateConstructorUsedError; // Session-level essential fields (cannot be computed)
  @JsonKey(name: 'session_duration_seconds')
  int get sessionDurationSeconds => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_work_time_seconds')
  int get totalWorkTimeSeconds =>
      throw _privateConstructorUsedError; // Training effort totals (force-time integral per hand)
  @JsonKey(name: 'left_effort_total')
  double get leftEffortTotal => throw _privateConstructorUsedError;
  @JsonKey(name: 'right_effort_total')
  double get rightEffortTotal =>
      throw _privateConstructorUsedError; // Per-rep JSON data (detailed performance data separated by hand)
  @JsonKey(name: 'per_rep_json')
  Map<String, dynamic> get perRepJson =>
      throw _privateConstructorUsedError; // Snapshots for historical preservation (original data at session time)
  @JsonKey(name: 'endurance_profile_snapshot')
  Map<String, dynamic> get enduranceProfileSnapshot =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'device_snapshot')
  Map<String, dynamic> get deviceSnapshot => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_profile_snapshot')
  Map<String, dynamic> get userProfileSnapshot =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'max_pull_snapshot')
  Map<String, dynamic> get maxPullSnapshot =>
      throw _privateConstructorUsedError; // Temporal data blob (compressed 60Hz force data for entire session)
  @JsonKey(
      name: 'temporal_data_blob', includeFromJson: false, includeToJson: false)
  Uint8List? get temporalDataBlob =>
      throw _privateConstructorUsedError; // Timestamps
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this EnduranceSessionModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EnduranceSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EnduranceSessionModelCopyWith<EnduranceSessionModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EnduranceSessionModelCopyWith<$Res> {
  factory $EnduranceSessionModelCopyWith(EnduranceSessionModel value,
          $Res Function(EnduranceSessionModel) then) =
      _$EnduranceSessionModelCopyWithImpl<$Res, EnduranceSessionModel>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      @JsonKey(name: 'session_duration_seconds') int sessionDurationSeconds,
      @JsonKey(name: 'total_work_time_seconds') int totalWorkTimeSeconds,
      @JsonKey(name: 'left_effort_total') double leftEffortTotal,
      @JsonKey(name: 'right_effort_total') double rightEffortTotal,
      @JsonKey(name: 'per_rep_json') Map<String, dynamic> perRepJson,
      @JsonKey(name: 'endurance_profile_snapshot')
      Map<String, dynamic> enduranceProfileSnapshot,
      @JsonKey(name: 'device_snapshot') Map<String, dynamic> deviceSnapshot,
      @JsonKey(name: 'user_profile_snapshot')
      Map<String, dynamic> userProfileSnapshot,
      @JsonKey(name: 'max_pull_snapshot') Map<String, dynamic> maxPullSnapshot,
      @JsonKey(
          name: 'temporal_data_blob',
          includeFromJson: false,
          includeToJson: false)
      Uint8List? temporalDataBlob,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class _$EnduranceSessionModelCopyWithImpl<$Res,
        $Val extends EnduranceSessionModel>
    implements $EnduranceSessionModelCopyWith<$Res> {
  _$EnduranceSessionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EnduranceSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? sessionDurationSeconds = null,
    Object? totalWorkTimeSeconds = null,
    Object? leftEffortTotal = null,
    Object? rightEffortTotal = null,
    Object? perRepJson = null,
    Object? enduranceProfileSnapshot = null,
    Object? deviceSnapshot = null,
    Object? userProfileSnapshot = null,
    Object? maxPullSnapshot = null,
    Object? temporalDataBlob = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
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
      sessionDurationSeconds: null == sessionDurationSeconds
          ? _value.sessionDurationSeconds
          : sessionDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      totalWorkTimeSeconds: null == totalWorkTimeSeconds
          ? _value.totalWorkTimeSeconds
          : totalWorkTimeSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      leftEffortTotal: null == leftEffortTotal
          ? _value.leftEffortTotal
          : leftEffortTotal // ignore: cast_nullable_to_non_nullable
              as double,
      rightEffortTotal: null == rightEffortTotal
          ? _value.rightEffortTotal
          : rightEffortTotal // ignore: cast_nullable_to_non_nullable
              as double,
      perRepJson: null == perRepJson
          ? _value.perRepJson
          : perRepJson // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      enduranceProfileSnapshot: null == enduranceProfileSnapshot
          ? _value.enduranceProfileSnapshot
          : enduranceProfileSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      deviceSnapshot: null == deviceSnapshot
          ? _value.deviceSnapshot
          : deviceSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      userProfileSnapshot: null == userProfileSnapshot
          ? _value.userProfileSnapshot
          : userProfileSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      maxPullSnapshot: null == maxPullSnapshot
          ? _value.maxPullSnapshot
          : maxPullSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      temporalDataBlob: freezed == temporalDataBlob
          ? _value.temporalDataBlob
          : temporalDataBlob // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EnduranceSessionModelImplCopyWith<$Res>
    implements $EnduranceSessionModelCopyWith<$Res> {
  factory _$$EnduranceSessionModelImplCopyWith(
          _$EnduranceSessionModelImpl value,
          $Res Function(_$EnduranceSessionModelImpl) then) =
      __$$EnduranceSessionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      @JsonKey(name: 'session_duration_seconds') int sessionDurationSeconds,
      @JsonKey(name: 'total_work_time_seconds') int totalWorkTimeSeconds,
      @JsonKey(name: 'left_effort_total') double leftEffortTotal,
      @JsonKey(name: 'right_effort_total') double rightEffortTotal,
      @JsonKey(name: 'per_rep_json') Map<String, dynamic> perRepJson,
      @JsonKey(name: 'endurance_profile_snapshot')
      Map<String, dynamic> enduranceProfileSnapshot,
      @JsonKey(name: 'device_snapshot') Map<String, dynamic> deviceSnapshot,
      @JsonKey(name: 'user_profile_snapshot')
      Map<String, dynamic> userProfileSnapshot,
      @JsonKey(name: 'max_pull_snapshot') Map<String, dynamic> maxPullSnapshot,
      @JsonKey(
          name: 'temporal_data_blob',
          includeFromJson: false,
          includeToJson: false)
      Uint8List? temporalDataBlob,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class __$$EnduranceSessionModelImplCopyWithImpl<$Res>
    extends _$EnduranceSessionModelCopyWithImpl<$Res,
        _$EnduranceSessionModelImpl>
    implements _$$EnduranceSessionModelImplCopyWith<$Res> {
  __$$EnduranceSessionModelImplCopyWithImpl(_$EnduranceSessionModelImpl _value,
      $Res Function(_$EnduranceSessionModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of EnduranceSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? sessionDurationSeconds = null,
    Object? totalWorkTimeSeconds = null,
    Object? leftEffortTotal = null,
    Object? rightEffortTotal = null,
    Object? perRepJson = null,
    Object? enduranceProfileSnapshot = null,
    Object? deviceSnapshot = null,
    Object? userProfileSnapshot = null,
    Object? maxPullSnapshot = null,
    Object? temporalDataBlob = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$EnduranceSessionModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      sessionDurationSeconds: null == sessionDurationSeconds
          ? _value.sessionDurationSeconds
          : sessionDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      totalWorkTimeSeconds: null == totalWorkTimeSeconds
          ? _value.totalWorkTimeSeconds
          : totalWorkTimeSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      leftEffortTotal: null == leftEffortTotal
          ? _value.leftEffortTotal
          : leftEffortTotal // ignore: cast_nullable_to_non_nullable
              as double,
      rightEffortTotal: null == rightEffortTotal
          ? _value.rightEffortTotal
          : rightEffortTotal // ignore: cast_nullable_to_non_nullable
              as double,
      perRepJson: null == perRepJson
          ? _value._perRepJson
          : perRepJson // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      enduranceProfileSnapshot: null == enduranceProfileSnapshot
          ? _value._enduranceProfileSnapshot
          : enduranceProfileSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      deviceSnapshot: null == deviceSnapshot
          ? _value._deviceSnapshot
          : deviceSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      userProfileSnapshot: null == userProfileSnapshot
          ? _value._userProfileSnapshot
          : userProfileSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      maxPullSnapshot: null == maxPullSnapshot
          ? _value._maxPullSnapshot
          : maxPullSnapshot // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      temporalDataBlob: freezed == temporalDataBlob
          ? _value.temporalDataBlob
          : temporalDataBlob // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$EnduranceSessionModelImpl implements _EnduranceSessionModel {
  const _$EnduranceSessionModelImpl(
      {required this.id,
      @JsonKey(name: 'user_id') required this.userId,
      @JsonKey(name: 'session_duration_seconds')
      required this.sessionDurationSeconds,
      @JsonKey(name: 'total_work_time_seconds')
      required this.totalWorkTimeSeconds,
      @JsonKey(name: 'left_effort_total') required this.leftEffortTotal,
      @JsonKey(name: 'right_effort_total') required this.rightEffortTotal,
      @JsonKey(name: 'per_rep_json')
      required final Map<String, dynamic> perRepJson,
      @JsonKey(name: 'endurance_profile_snapshot')
      required final Map<String, dynamic> enduranceProfileSnapshot,
      @JsonKey(name: 'device_snapshot')
      required final Map<String, dynamic> deviceSnapshot,
      @JsonKey(name: 'user_profile_snapshot')
      required final Map<String, dynamic> userProfileSnapshot,
      @JsonKey(name: 'max_pull_snapshot')
      required final Map<String, dynamic> maxPullSnapshot,
      @JsonKey(
          name: 'temporal_data_blob',
          includeFromJson: false,
          includeToJson: false)
      this.temporalDataBlob,
      @JsonKey(name: 'created_at') required this.createdAt,
      @JsonKey(name: 'updated_at') required this.updatedAt})
      : _perRepJson = perRepJson,
        _enduranceProfileSnapshot = enduranceProfileSnapshot,
        _deviceSnapshot = deviceSnapshot,
        _userProfileSnapshot = userProfileSnapshot,
        _maxPullSnapshot = maxPullSnapshot;

  factory _$EnduranceSessionModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$EnduranceSessionModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'user_id')
  final String userId;
// Session-level essential fields (cannot be computed)
  @override
  @JsonKey(name: 'session_duration_seconds')
  final int sessionDurationSeconds;
  @override
  @JsonKey(name: 'total_work_time_seconds')
  final int totalWorkTimeSeconds;
// Training effort totals (force-time integral per hand)
  @override
  @JsonKey(name: 'left_effort_total')
  final double leftEffortTotal;
  @override
  @JsonKey(name: 'right_effort_total')
  final double rightEffortTotal;
// Per-rep JSON data (detailed performance data separated by hand)
  final Map<String, dynamic> _perRepJson;
// Per-rep JSON data (detailed performance data separated by hand)
  @override
  @JsonKey(name: 'per_rep_json')
  Map<String, dynamic> get perRepJson {
    if (_perRepJson is EqualUnmodifiableMapView) return _perRepJson;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_perRepJson);
  }

// Snapshots for historical preservation (original data at session time)
  final Map<String, dynamic> _enduranceProfileSnapshot;
// Snapshots for historical preservation (original data at session time)
  @override
  @JsonKey(name: 'endurance_profile_snapshot')
  Map<String, dynamic> get enduranceProfileSnapshot {
    if (_enduranceProfileSnapshot is EqualUnmodifiableMapView)
      return _enduranceProfileSnapshot;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_enduranceProfileSnapshot);
  }

  final Map<String, dynamic> _deviceSnapshot;
  @override
  @JsonKey(name: 'device_snapshot')
  Map<String, dynamic> get deviceSnapshot {
    if (_deviceSnapshot is EqualUnmodifiableMapView) return _deviceSnapshot;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_deviceSnapshot);
  }

  final Map<String, dynamic> _userProfileSnapshot;
  @override
  @JsonKey(name: 'user_profile_snapshot')
  Map<String, dynamic> get userProfileSnapshot {
    if (_userProfileSnapshot is EqualUnmodifiableMapView)
      return _userProfileSnapshot;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_userProfileSnapshot);
  }

  final Map<String, dynamic> _maxPullSnapshot;
  @override
  @JsonKey(name: 'max_pull_snapshot')
  Map<String, dynamic> get maxPullSnapshot {
    if (_maxPullSnapshot is EqualUnmodifiableMapView) return _maxPullSnapshot;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_maxPullSnapshot);
  }

// Temporal data blob (compressed 60Hz force data for entire session)
  @override
  @JsonKey(
      name: 'temporal_data_blob', includeFromJson: false, includeToJson: false)
  final Uint8List? temporalDataBlob;
// Timestamps
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  @override
  String toString() {
    return 'EnduranceSessionModel(id: $id, userId: $userId, sessionDurationSeconds: $sessionDurationSeconds, totalWorkTimeSeconds: $totalWorkTimeSeconds, leftEffortTotal: $leftEffortTotal, rightEffortTotal: $rightEffortTotal, perRepJson: $perRepJson, enduranceProfileSnapshot: $enduranceProfileSnapshot, deviceSnapshot: $deviceSnapshot, userProfileSnapshot: $userProfileSnapshot, maxPullSnapshot: $maxPullSnapshot, temporalDataBlob: $temporalDataBlob, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EnduranceSessionModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.sessionDurationSeconds, sessionDurationSeconds) ||
                other.sessionDurationSeconds == sessionDurationSeconds) &&
            (identical(other.totalWorkTimeSeconds, totalWorkTimeSeconds) ||
                other.totalWorkTimeSeconds == totalWorkTimeSeconds) &&
            (identical(other.leftEffortTotal, leftEffortTotal) ||
                other.leftEffortTotal == leftEffortTotal) &&
            (identical(other.rightEffortTotal, rightEffortTotal) ||
                other.rightEffortTotal == rightEffortTotal) &&
            const DeepCollectionEquality()
                .equals(other._perRepJson, _perRepJson) &&
            const DeepCollectionEquality().equals(
                other._enduranceProfileSnapshot, _enduranceProfileSnapshot) &&
            const DeepCollectionEquality()
                .equals(other._deviceSnapshot, _deviceSnapshot) &&
            const DeepCollectionEquality()
                .equals(other._userProfileSnapshot, _userProfileSnapshot) &&
            const DeepCollectionEquality()
                .equals(other._maxPullSnapshot, _maxPullSnapshot) &&
            const DeepCollectionEquality()
                .equals(other.temporalDataBlob, temporalDataBlob) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      sessionDurationSeconds,
      totalWorkTimeSeconds,
      leftEffortTotal,
      rightEffortTotal,
      const DeepCollectionEquality().hash(_perRepJson),
      const DeepCollectionEquality().hash(_enduranceProfileSnapshot),
      const DeepCollectionEquality().hash(_deviceSnapshot),
      const DeepCollectionEquality().hash(_userProfileSnapshot),
      const DeepCollectionEquality().hash(_maxPullSnapshot),
      const DeepCollectionEquality().hash(temporalDataBlob),
      createdAt,
      updatedAt);

  /// Create a copy of EnduranceSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EnduranceSessionModelImplCopyWith<_$EnduranceSessionModelImpl>
      get copyWith => __$$EnduranceSessionModelImplCopyWithImpl<
          _$EnduranceSessionModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EnduranceSessionModelImplToJson(
      this,
    );
  }
}

abstract class _EnduranceSessionModel implements EnduranceSessionModel {
  const factory _EnduranceSessionModel(
      {required final String id,
      @JsonKey(name: 'user_id') required final String userId,
      @JsonKey(name: 'session_duration_seconds')
      required final int sessionDurationSeconds,
      @JsonKey(name: 'total_work_time_seconds')
      required final int totalWorkTimeSeconds,
      @JsonKey(name: 'left_effort_total') required final double leftEffortTotal,
      @JsonKey(name: 'right_effort_total')
      required final double rightEffortTotal,
      @JsonKey(name: 'per_rep_json')
      required final Map<String, dynamic> perRepJson,
      @JsonKey(name: 'endurance_profile_snapshot')
      required final Map<String, dynamic> enduranceProfileSnapshot,
      @JsonKey(name: 'device_snapshot')
      required final Map<String, dynamic> deviceSnapshot,
      @JsonKey(name: 'user_profile_snapshot')
      required final Map<String, dynamic> userProfileSnapshot,
      @JsonKey(name: 'max_pull_snapshot')
      required final Map<String, dynamic> maxPullSnapshot,
      @JsonKey(
          name: 'temporal_data_blob',
          includeFromJson: false,
          includeToJson: false)
      final Uint8List? temporalDataBlob,
      @JsonKey(name: 'created_at') required final DateTime createdAt,
      @JsonKey(name: 'updated_at')
      required final DateTime updatedAt}) = _$EnduranceSessionModelImpl;

  factory _EnduranceSessionModel.fromJson(Map<String, dynamic> json) =
      _$EnduranceSessionModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'user_id')
  String get userId; // Session-level essential fields (cannot be computed)
  @override
  @JsonKey(name: 'session_duration_seconds')
  int get sessionDurationSeconds;
  @override
  @JsonKey(name: 'total_work_time_seconds')
  int get totalWorkTimeSeconds; // Training effort totals (force-time integral per hand)
  @override
  @JsonKey(name: 'left_effort_total')
  double get leftEffortTotal;
  @override
  @JsonKey(name: 'right_effort_total')
  double
      get rightEffortTotal; // Per-rep JSON data (detailed performance data separated by hand)
  @override
  @JsonKey(name: 'per_rep_json')
  Map<String, dynamic>
      get perRepJson; // Snapshots for historical preservation (original data at session time)
  @override
  @JsonKey(name: 'endurance_profile_snapshot')
  Map<String, dynamic> get enduranceProfileSnapshot;
  @override
  @JsonKey(name: 'device_snapshot')
  Map<String, dynamic> get deviceSnapshot;
  @override
  @JsonKey(name: 'user_profile_snapshot')
  Map<String, dynamic> get userProfileSnapshot;
  @override
  @JsonKey(name: 'max_pull_snapshot')
  Map<String, dynamic>
      get maxPullSnapshot; // Temporal data blob (compressed 60Hz force data for entire session)
  @override
  @JsonKey(
      name: 'temporal_data_blob', includeFromJson: false, includeToJson: false)
  Uint8List? get temporalDataBlob; // Timestamps
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt;

  /// Create a copy of EnduranceSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EnduranceSessionModelImplCopyWith<_$EnduranceSessionModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
