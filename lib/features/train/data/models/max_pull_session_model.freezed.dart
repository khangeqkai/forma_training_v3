// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'max_pull_session_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

MaxPullSessionModel _$MaxPullSessionModelFromJson(Map<String, dynamic> json) {
  return _MaxPullSessionModel.fromJson(json);
}

/// @nodoc
mixin _$MaxPullSessionModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  String get userId => throw _privateConstructorUsedError;
  @JsonKey(name: 'session_rating')
  String get sessionRating => throw _privateConstructorUsedError;
  @JsonKey(name: 'device_id')
  String? get deviceId =>
      throw _privateConstructorUsedError; // Device snapshot fields for historical preservation
  @JsonKey(name: 'device_name')
  String? get deviceName => throw _privateConstructorUsedError;
  @JsonKey(name: 'device_size_mm')
  double? get deviceSizeMm => throw _privateConstructorUsedError;
  @JsonKey(name: 'device_color_hex')
  String? get deviceColorHex => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  @JsonKey(name: 'current_weight')
  double? get currentWeight => throw _privateConstructorUsedError;
  @JsonKey(name: 'bouldering_scale')
  String? get boulderingScale => throw _privateConstructorUsedError;
  @JsonKey(name: 'bouldering_grade')
  String? get boulderingGrade => throw _privateConstructorUsedError;
  @JsonKey(name: 'sport_climbing_scale')
  String? get sportClimbingScale => throw _privateConstructorUsedError;
  @JsonKey(name: 'sport_climbing_grade')
  String? get sportClimbingGrade => throw _privateConstructorUsedError;
  @JsonKey(name: 'max_pull_left')
  double get maxPullLeft => throw _privateConstructorUsedError;
  @JsonKey(name: 'max_pull_right')
  double get maxPullRight => throw _privateConstructorUsedError;
  @JsonKey(name: 'workload_left')
  double get workloadLeft => throw _privateConstructorUsedError;
  @JsonKey(name: 'workload_right')
  double get workloadRight => throw _privateConstructorUsedError;
  @JsonKey(
      name: 'temporal_data_blob', includeFromJson: false, includeToJson: false)
  Uint8List? get temporalDataBlob => throw _privateConstructorUsedError;
  @JsonKey(includeFromJson: false, includeToJson: false)
  bool get temporalDataUnreadable => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this MaxPullSessionModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MaxPullSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MaxPullSessionModelCopyWith<MaxPullSessionModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MaxPullSessionModelCopyWith<$Res> {
  factory $MaxPullSessionModelCopyWith(
          MaxPullSessionModel value, $Res Function(MaxPullSessionModel) then) =
      _$MaxPullSessionModelCopyWithImpl<$Res, MaxPullSessionModel>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      @JsonKey(name: 'session_rating') String sessionRating,
      @JsonKey(name: 'device_id') String? deviceId,
      @JsonKey(name: 'device_name') String? deviceName,
      @JsonKey(name: 'device_size_mm') double? deviceSizeMm,
      @JsonKey(name: 'device_color_hex') String? deviceColorHex,
      String? notes,
      @JsonKey(name: 'current_weight') double? currentWeight,
      @JsonKey(name: 'bouldering_scale') String? boulderingScale,
      @JsonKey(name: 'bouldering_grade') String? boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') String? sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') String? sportClimbingGrade,
      @JsonKey(name: 'max_pull_left') double maxPullLeft,
      @JsonKey(name: 'max_pull_right') double maxPullRight,
      @JsonKey(name: 'workload_left') double workloadLeft,
      @JsonKey(name: 'workload_right') double workloadRight,
      @JsonKey(
          name: 'temporal_data_blob',
          includeFromJson: false,
          includeToJson: false)
      Uint8List? temporalDataBlob,
      @JsonKey(includeFromJson: false, includeToJson: false)
      bool temporalDataUnreadable,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class _$MaxPullSessionModelCopyWithImpl<$Res, $Val extends MaxPullSessionModel>
    implements $MaxPullSessionModelCopyWith<$Res> {
  _$MaxPullSessionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MaxPullSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? sessionRating = null,
    Object? deviceId = freezed,
    Object? deviceName = freezed,
    Object? deviceSizeMm = freezed,
    Object? deviceColorHex = freezed,
    Object? notes = freezed,
    Object? currentWeight = freezed,
    Object? boulderingScale = freezed,
    Object? boulderingGrade = freezed,
    Object? sportClimbingScale = freezed,
    Object? sportClimbingGrade = freezed,
    Object? maxPullLeft = null,
    Object? maxPullRight = null,
    Object? workloadLeft = null,
    Object? workloadRight = null,
    Object? temporalDataBlob = freezed,
    Object? temporalDataUnreadable = null,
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
      sessionRating: null == sessionRating
          ? _value.sessionRating
          : sessionRating // ignore: cast_nullable_to_non_nullable
              as String,
      deviceId: freezed == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceName: freezed == deviceName
          ? _value.deviceName
          : deviceName // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceSizeMm: freezed == deviceSizeMm
          ? _value.deviceSizeMm
          : deviceSizeMm // ignore: cast_nullable_to_non_nullable
              as double?,
      deviceColorHex: freezed == deviceColorHex
          ? _value.deviceColorHex
          : deviceColorHex // ignore: cast_nullable_to_non_nullable
              as String?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      currentWeight: freezed == currentWeight
          ? _value.currentWeight
          : currentWeight // ignore: cast_nullable_to_non_nullable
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
      maxPullLeft: null == maxPullLeft
          ? _value.maxPullLeft
          : maxPullLeft // ignore: cast_nullable_to_non_nullable
              as double,
      maxPullRight: null == maxPullRight
          ? _value.maxPullRight
          : maxPullRight // ignore: cast_nullable_to_non_nullable
              as double,
      workloadLeft: null == workloadLeft
          ? _value.workloadLeft
          : workloadLeft // ignore: cast_nullable_to_non_nullable
              as double,
      workloadRight: null == workloadRight
          ? _value.workloadRight
          : workloadRight // ignore: cast_nullable_to_non_nullable
              as double,
      temporalDataBlob: freezed == temporalDataBlob
          ? _value.temporalDataBlob
          : temporalDataBlob // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      temporalDataUnreadable: null == temporalDataUnreadable
          ? _value.temporalDataUnreadable
          : temporalDataUnreadable // ignore: cast_nullable_to_non_nullable
              as bool,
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
abstract class _$$MaxPullSessionModelImplCopyWith<$Res>
    implements $MaxPullSessionModelCopyWith<$Res> {
  factory _$$MaxPullSessionModelImplCopyWith(_$MaxPullSessionModelImpl value,
          $Res Function(_$MaxPullSessionModelImpl) then) =
      __$$MaxPullSessionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      @JsonKey(name: 'session_rating') String sessionRating,
      @JsonKey(name: 'device_id') String? deviceId,
      @JsonKey(name: 'device_name') String? deviceName,
      @JsonKey(name: 'device_size_mm') double? deviceSizeMm,
      @JsonKey(name: 'device_color_hex') String? deviceColorHex,
      String? notes,
      @JsonKey(name: 'current_weight') double? currentWeight,
      @JsonKey(name: 'bouldering_scale') String? boulderingScale,
      @JsonKey(name: 'bouldering_grade') String? boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') String? sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') String? sportClimbingGrade,
      @JsonKey(name: 'max_pull_left') double maxPullLeft,
      @JsonKey(name: 'max_pull_right') double maxPullRight,
      @JsonKey(name: 'workload_left') double workloadLeft,
      @JsonKey(name: 'workload_right') double workloadRight,
      @JsonKey(
          name: 'temporal_data_blob',
          includeFromJson: false,
          includeToJson: false)
      Uint8List? temporalDataBlob,
      @JsonKey(includeFromJson: false, includeToJson: false)
      bool temporalDataUnreadable,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class __$$MaxPullSessionModelImplCopyWithImpl<$Res>
    extends _$MaxPullSessionModelCopyWithImpl<$Res, _$MaxPullSessionModelImpl>
    implements _$$MaxPullSessionModelImplCopyWith<$Res> {
  __$$MaxPullSessionModelImplCopyWithImpl(_$MaxPullSessionModelImpl _value,
      $Res Function(_$MaxPullSessionModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of MaxPullSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? sessionRating = null,
    Object? deviceId = freezed,
    Object? deviceName = freezed,
    Object? deviceSizeMm = freezed,
    Object? deviceColorHex = freezed,
    Object? notes = freezed,
    Object? currentWeight = freezed,
    Object? boulderingScale = freezed,
    Object? boulderingGrade = freezed,
    Object? sportClimbingScale = freezed,
    Object? sportClimbingGrade = freezed,
    Object? maxPullLeft = null,
    Object? maxPullRight = null,
    Object? workloadLeft = null,
    Object? workloadRight = null,
    Object? temporalDataBlob = freezed,
    Object? temporalDataUnreadable = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$MaxPullSessionModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      sessionRating: null == sessionRating
          ? _value.sessionRating
          : sessionRating // ignore: cast_nullable_to_non_nullable
              as String,
      deviceId: freezed == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceName: freezed == deviceName
          ? _value.deviceName
          : deviceName // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceSizeMm: freezed == deviceSizeMm
          ? _value.deviceSizeMm
          : deviceSizeMm // ignore: cast_nullable_to_non_nullable
              as double?,
      deviceColorHex: freezed == deviceColorHex
          ? _value.deviceColorHex
          : deviceColorHex // ignore: cast_nullable_to_non_nullable
              as String?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      currentWeight: freezed == currentWeight
          ? _value.currentWeight
          : currentWeight // ignore: cast_nullable_to_non_nullable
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
      maxPullLeft: null == maxPullLeft
          ? _value.maxPullLeft
          : maxPullLeft // ignore: cast_nullable_to_non_nullable
              as double,
      maxPullRight: null == maxPullRight
          ? _value.maxPullRight
          : maxPullRight // ignore: cast_nullable_to_non_nullable
              as double,
      workloadLeft: null == workloadLeft
          ? _value.workloadLeft
          : workloadLeft // ignore: cast_nullable_to_non_nullable
              as double,
      workloadRight: null == workloadRight
          ? _value.workloadRight
          : workloadRight // ignore: cast_nullable_to_non_nullable
              as double,
      temporalDataBlob: freezed == temporalDataBlob
          ? _value.temporalDataBlob
          : temporalDataBlob // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      temporalDataUnreadable: null == temporalDataUnreadable
          ? _value.temporalDataUnreadable
          : temporalDataUnreadable // ignore: cast_nullable_to_non_nullable
              as bool,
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
class _$MaxPullSessionModelImpl implements _MaxPullSessionModel {
  const _$MaxPullSessionModelImpl(
      {required this.id,
      @JsonKey(name: 'user_id') required this.userId,
      @JsonKey(name: 'session_rating') required this.sessionRating,
      @JsonKey(name: 'device_id') this.deviceId,
      @JsonKey(name: 'device_name') this.deviceName,
      @JsonKey(name: 'device_size_mm') this.deviceSizeMm,
      @JsonKey(name: 'device_color_hex') this.deviceColorHex,
      this.notes,
      @JsonKey(name: 'current_weight') this.currentWeight,
      @JsonKey(name: 'bouldering_scale') this.boulderingScale,
      @JsonKey(name: 'bouldering_grade') this.boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') this.sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') this.sportClimbingGrade,
      @JsonKey(name: 'max_pull_left') required this.maxPullLeft,
      @JsonKey(name: 'max_pull_right') required this.maxPullRight,
      @JsonKey(name: 'workload_left') required this.workloadLeft,
      @JsonKey(name: 'workload_right') required this.workloadRight,
      @JsonKey(
          name: 'temporal_data_blob',
          includeFromJson: false,
          includeToJson: false)
      this.temporalDataBlob,
      @JsonKey(includeFromJson: false, includeToJson: false)
      this.temporalDataUnreadable = false,
      @JsonKey(name: 'created_at') required this.createdAt,
      @JsonKey(name: 'updated_at') required this.updatedAt});

  factory _$MaxPullSessionModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$MaxPullSessionModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'user_id')
  final String userId;
  @override
  @JsonKey(name: 'session_rating')
  final String sessionRating;
  @override
  @JsonKey(name: 'device_id')
  final String? deviceId;
// Device snapshot fields for historical preservation
  @override
  @JsonKey(name: 'device_name')
  final String? deviceName;
  @override
  @JsonKey(name: 'device_size_mm')
  final double? deviceSizeMm;
  @override
  @JsonKey(name: 'device_color_hex')
  final String? deviceColorHex;
  @override
  final String? notes;
  @override
  @JsonKey(name: 'current_weight')
  final double? currentWeight;
  @override
  @JsonKey(name: 'bouldering_scale')
  final String? boulderingScale;
  @override
  @JsonKey(name: 'bouldering_grade')
  final String? boulderingGrade;
  @override
  @JsonKey(name: 'sport_climbing_scale')
  final String? sportClimbingScale;
  @override
  @JsonKey(name: 'sport_climbing_grade')
  final String? sportClimbingGrade;
  @override
  @JsonKey(name: 'max_pull_left')
  final double maxPullLeft;
  @override
  @JsonKey(name: 'max_pull_right')
  final double maxPullRight;
  @override
  @JsonKey(name: 'workload_left')
  final double workloadLeft;
  @override
  @JsonKey(name: 'workload_right')
  final double workloadRight;
  @override
  @JsonKey(
      name: 'temporal_data_blob', includeFromJson: false, includeToJson: false)
  final Uint8List? temporalDataBlob;
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool temporalDataUnreadable;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  @override
  String toString() {
    return 'MaxPullSessionModel(id: $id, userId: $userId, sessionRating: $sessionRating, deviceId: $deviceId, deviceName: $deviceName, deviceSizeMm: $deviceSizeMm, deviceColorHex: $deviceColorHex, notes: $notes, currentWeight: $currentWeight, boulderingScale: $boulderingScale, boulderingGrade: $boulderingGrade, sportClimbingScale: $sportClimbingScale, sportClimbingGrade: $sportClimbingGrade, maxPullLeft: $maxPullLeft, maxPullRight: $maxPullRight, workloadLeft: $workloadLeft, workloadRight: $workloadRight, temporalDataBlob: $temporalDataBlob, temporalDataUnreadable: $temporalDataUnreadable, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MaxPullSessionModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.sessionRating, sessionRating) ||
                other.sessionRating == sessionRating) &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.deviceName, deviceName) ||
                other.deviceName == deviceName) &&
            (identical(other.deviceSizeMm, deviceSizeMm) ||
                other.deviceSizeMm == deviceSizeMm) &&
            (identical(other.deviceColorHex, deviceColorHex) ||
                other.deviceColorHex == deviceColorHex) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.currentWeight, currentWeight) ||
                other.currentWeight == currentWeight) &&
            (identical(other.boulderingScale, boulderingScale) ||
                other.boulderingScale == boulderingScale) &&
            (identical(other.boulderingGrade, boulderingGrade) ||
                other.boulderingGrade == boulderingGrade) &&
            (identical(other.sportClimbingScale, sportClimbingScale) ||
                other.sportClimbingScale == sportClimbingScale) &&
            (identical(other.sportClimbingGrade, sportClimbingGrade) ||
                other.sportClimbingGrade == sportClimbingGrade) &&
            (identical(other.maxPullLeft, maxPullLeft) ||
                other.maxPullLeft == maxPullLeft) &&
            (identical(other.maxPullRight, maxPullRight) ||
                other.maxPullRight == maxPullRight) &&
            (identical(other.workloadLeft, workloadLeft) ||
                other.workloadLeft == workloadLeft) &&
            (identical(other.workloadRight, workloadRight) ||
                other.workloadRight == workloadRight) &&
            const DeepCollectionEquality()
                .equals(other.temporalDataBlob, temporalDataBlob) &&
            (identical(other.temporalDataUnreadable, temporalDataUnreadable) ||
                other.temporalDataUnreadable == temporalDataUnreadable) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        userId,
        sessionRating,
        deviceId,
        deviceName,
        deviceSizeMm,
        deviceColorHex,
        notes,
        currentWeight,
        boulderingScale,
        boulderingGrade,
        sportClimbingScale,
        sportClimbingGrade,
        maxPullLeft,
        maxPullRight,
        workloadLeft,
        workloadRight,
        const DeepCollectionEquality().hash(temporalDataBlob),
        temporalDataUnreadable,
        createdAt,
        updatedAt
      ]);

  /// Create a copy of MaxPullSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MaxPullSessionModelImplCopyWith<_$MaxPullSessionModelImpl> get copyWith =>
      __$$MaxPullSessionModelImplCopyWithImpl<_$MaxPullSessionModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MaxPullSessionModelImplToJson(
      this,
    );
  }
}

abstract class _MaxPullSessionModel implements MaxPullSessionModel {
  const factory _MaxPullSessionModel(
      {required final String id,
      @JsonKey(name: 'user_id') required final String userId,
      @JsonKey(name: 'session_rating') required final String sessionRating,
      @JsonKey(name: 'device_id') final String? deviceId,
      @JsonKey(name: 'device_name') final String? deviceName,
      @JsonKey(name: 'device_size_mm') final double? deviceSizeMm,
      @JsonKey(name: 'device_color_hex') final String? deviceColorHex,
      final String? notes,
      @JsonKey(name: 'current_weight') final double? currentWeight,
      @JsonKey(name: 'bouldering_scale') final String? boulderingScale,
      @JsonKey(name: 'bouldering_grade') final String? boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') final String? sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') final String? sportClimbingGrade,
      @JsonKey(name: 'max_pull_left') required final double maxPullLeft,
      @JsonKey(name: 'max_pull_right') required final double maxPullRight,
      @JsonKey(name: 'workload_left') required final double workloadLeft,
      @JsonKey(name: 'workload_right') required final double workloadRight,
      @JsonKey(
          name: 'temporal_data_blob',
          includeFromJson: false,
          includeToJson: false)
      final Uint8List? temporalDataBlob,
      @JsonKey(includeFromJson: false, includeToJson: false)
      final bool temporalDataUnreadable,
      @JsonKey(name: 'created_at') required final DateTime createdAt,
      @JsonKey(name: 'updated_at')
      required final DateTime updatedAt}) = _$MaxPullSessionModelImpl;

  factory _MaxPullSessionModel.fromJson(Map<String, dynamic> json) =
      _$MaxPullSessionModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'user_id')
  String get userId;
  @override
  @JsonKey(name: 'session_rating')
  String get sessionRating;
  @override
  @JsonKey(name: 'device_id')
  String? get deviceId; // Device snapshot fields for historical preservation
  @override
  @JsonKey(name: 'device_name')
  String? get deviceName;
  @override
  @JsonKey(name: 'device_size_mm')
  double? get deviceSizeMm;
  @override
  @JsonKey(name: 'device_color_hex')
  String? get deviceColorHex;
  @override
  String? get notes;
  @override
  @JsonKey(name: 'current_weight')
  double? get currentWeight;
  @override
  @JsonKey(name: 'bouldering_scale')
  String? get boulderingScale;
  @override
  @JsonKey(name: 'bouldering_grade')
  String? get boulderingGrade;
  @override
  @JsonKey(name: 'sport_climbing_scale')
  String? get sportClimbingScale;
  @override
  @JsonKey(name: 'sport_climbing_grade')
  String? get sportClimbingGrade;
  @override
  @JsonKey(name: 'max_pull_left')
  double get maxPullLeft;
  @override
  @JsonKey(name: 'max_pull_right')
  double get maxPullRight;
  @override
  @JsonKey(name: 'workload_left')
  double get workloadLeft;
  @override
  @JsonKey(name: 'workload_right')
  double get workloadRight;
  @override
  @JsonKey(
      name: 'temporal_data_blob', includeFromJson: false, includeToJson: false)
  Uint8List? get temporalDataBlob;
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  bool get temporalDataUnreadable;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt;

  /// Create a copy of MaxPullSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MaxPullSessionModelImplCopyWith<_$MaxPullSessionModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
