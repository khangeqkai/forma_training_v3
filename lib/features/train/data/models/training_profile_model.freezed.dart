// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_profile_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

TrainingProfileModel _$TrainingProfileModelFromJson(Map<String, dynamic> json) {
  return _TrainingProfileModel.fromJson(json);
}

/// @nodoc
mixin _$TrainingProfileModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  String get userId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  @JsonKey(name: 'device_id')
  String get deviceId => throw _privateConstructorUsedError;
  @JsonKey(name: 'target_power_mode')
  String get targetPowerMode => throw _privateConstructorUsedError;
  @JsonKey(name: 'repetitions_json')
  String get repetitionsJson => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this TrainingProfileModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TrainingProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingProfileModelCopyWith<TrainingProfileModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingProfileModelCopyWith<$Res> {
  factory $TrainingProfileModelCopyWith(TrainingProfileModel value,
          $Res Function(TrainingProfileModel) then) =
      _$TrainingProfileModelCopyWithImpl<$Res, TrainingProfileModel>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      String name,
      @JsonKey(name: 'device_id') String deviceId,
      @JsonKey(name: 'target_power_mode') String targetPowerMode,
      @JsonKey(name: 'repetitions_json') String repetitionsJson,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class _$TrainingProfileModelCopyWithImpl<$Res,
        $Val extends TrainingProfileModel>
    implements $TrainingProfileModelCopyWith<$Res> {
  _$TrainingProfileModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? deviceId = null,
    Object? targetPowerMode = null,
    Object? repetitionsJson = null,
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
      repetitionsJson: null == repetitionsJson
          ? _value.repetitionsJson
          : repetitionsJson // ignore: cast_nullable_to_non_nullable
              as String,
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
abstract class _$$TrainingProfileModelImplCopyWith<$Res>
    implements $TrainingProfileModelCopyWith<$Res> {
  factory _$$TrainingProfileModelImplCopyWith(_$TrainingProfileModelImpl value,
          $Res Function(_$TrainingProfileModelImpl) then) =
      __$$TrainingProfileModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      String name,
      @JsonKey(name: 'device_id') String deviceId,
      @JsonKey(name: 'target_power_mode') String targetPowerMode,
      @JsonKey(name: 'repetitions_json') String repetitionsJson,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class __$$TrainingProfileModelImplCopyWithImpl<$Res>
    extends _$TrainingProfileModelCopyWithImpl<$Res, _$TrainingProfileModelImpl>
    implements _$$TrainingProfileModelImplCopyWith<$Res> {
  __$$TrainingProfileModelImplCopyWithImpl(_$TrainingProfileModelImpl _value,
      $Res Function(_$TrainingProfileModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? deviceId = null,
    Object? targetPowerMode = null,
    Object? repetitionsJson = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$TrainingProfileModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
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
      repetitionsJson: null == repetitionsJson
          ? _value.repetitionsJson
          : repetitionsJson // ignore: cast_nullable_to_non_nullable
              as String,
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
class _$TrainingProfileModelImpl implements _TrainingProfileModel {
  const _$TrainingProfileModelImpl(
      {required this.id,
      @JsonKey(name: 'user_id') required this.userId,
      required this.name,
      @JsonKey(name: 'device_id') required this.deviceId,
      @JsonKey(name: 'target_power_mode') required this.targetPowerMode,
      @JsonKey(name: 'repetitions_json') required this.repetitionsJson,
      @JsonKey(name: 'created_at') required this.createdAt,
      @JsonKey(name: 'updated_at') required this.updatedAt});

  factory _$TrainingProfileModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$TrainingProfileModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'user_id')
  final String userId;
  @override
  final String name;
  @override
  @JsonKey(name: 'device_id')
  final String deviceId;
  @override
  @JsonKey(name: 'target_power_mode')
  final String targetPowerMode;
  @override
  @JsonKey(name: 'repetitions_json')
  final String repetitionsJson;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  @override
  String toString() {
    return 'TrainingProfileModel(id: $id, userId: $userId, name: $name, deviceId: $deviceId, targetPowerMode: $targetPowerMode, repetitionsJson: $repetitionsJson, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingProfileModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.targetPowerMode, targetPowerMode) ||
                other.targetPowerMode == targetPowerMode) &&
            (identical(other.repetitionsJson, repetitionsJson) ||
                other.repetitionsJson == repetitionsJson) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, userId, name, deviceId,
      targetPowerMode, repetitionsJson, createdAt, updatedAt);

  /// Create a copy of TrainingProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingProfileModelImplCopyWith<_$TrainingProfileModelImpl>
      get copyWith =>
          __$$TrainingProfileModelImplCopyWithImpl<_$TrainingProfileModelImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TrainingProfileModelImplToJson(
      this,
    );
  }
}

abstract class _TrainingProfileModel implements TrainingProfileModel {
  const factory _TrainingProfileModel(
      {required final String id,
      @JsonKey(name: 'user_id') required final String userId,
      required final String name,
      @JsonKey(name: 'device_id') required final String deviceId,
      @JsonKey(name: 'target_power_mode') required final String targetPowerMode,
      @JsonKey(name: 'repetitions_json') required final String repetitionsJson,
      @JsonKey(name: 'created_at') required final DateTime createdAt,
      @JsonKey(name: 'updated_at')
      required final DateTime updatedAt}) = _$TrainingProfileModelImpl;

  factory _TrainingProfileModel.fromJson(Map<String, dynamic> json) =
      _$TrainingProfileModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'user_id')
  String get userId;
  @override
  String get name;
  @override
  @JsonKey(name: 'device_id')
  String get deviceId;
  @override
  @JsonKey(name: 'target_power_mode')
  String get targetPowerMode;
  @override
  @JsonKey(name: 'repetitions_json')
  String get repetitionsJson;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt;

  /// Create a copy of TrainingProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingProfileModelImplCopyWith<_$TrainingProfileModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
