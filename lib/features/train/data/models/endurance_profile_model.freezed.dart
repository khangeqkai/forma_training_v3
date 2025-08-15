// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'endurance_profile_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

EnduranceProfileModel _$EnduranceProfileModelFromJson(
    Map<String, dynamic> json) {
  return _EnduranceProfileModel.fromJson(json);
}

/// @nodoc
mixin _$EnduranceProfileModel {
  String get id => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  int get maxPowerPercentage => throw _privateConstructorUsedError;
  int get workDurationSeconds => throw _privateConstructorUsedError;
  int get restDurationSeconds => throw _privateConstructorUsedError;
  int get reps => throw _privateConstructorUsedError;
  int get sets => throw _privateConstructorUsedError;
  int get restBetweenSetsSeconds => throw _privateConstructorUsedError;
  String get targetHands => throw _privateConstructorUsedError;
  String get powerMode => throw _privateConstructorUsedError;
  int get manualPowerKg => throw _privateConstructorUsedError;
  bool get isDefault => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this EnduranceProfileModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EnduranceProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EnduranceProfileModelCopyWith<EnduranceProfileModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EnduranceProfileModelCopyWith<$Res> {
  factory $EnduranceProfileModelCopyWith(EnduranceProfileModel value,
          $Res Function(EnduranceProfileModel) then) =
      _$EnduranceProfileModelCopyWithImpl<$Res, EnduranceProfileModel>;
  @useResult
  $Res call(
      {String id,
      String userId,
      String name,
      int maxPowerPercentage,
      int workDurationSeconds,
      int restDurationSeconds,
      int reps,
      int sets,
      int restBetweenSetsSeconds,
      String targetHands,
      String powerMode,
      int manualPowerKg,
      bool isDefault,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class _$EnduranceProfileModelCopyWithImpl<$Res,
        $Val extends EnduranceProfileModel>
    implements $EnduranceProfileModelCopyWith<$Res> {
  _$EnduranceProfileModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EnduranceProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? maxPowerPercentage = null,
    Object? workDurationSeconds = null,
    Object? restDurationSeconds = null,
    Object? reps = null,
    Object? sets = null,
    Object? restBetweenSetsSeconds = null,
    Object? targetHands = null,
    Object? powerMode = null,
    Object? manualPowerKg = null,
    Object? isDefault = null,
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
      maxPowerPercentage: null == maxPowerPercentage
          ? _value.maxPowerPercentage
          : maxPowerPercentage // ignore: cast_nullable_to_non_nullable
              as int,
      workDurationSeconds: null == workDurationSeconds
          ? _value.workDurationSeconds
          : workDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      restDurationSeconds: null == restDurationSeconds
          ? _value.restDurationSeconds
          : restDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      reps: null == reps
          ? _value.reps
          : reps // ignore: cast_nullable_to_non_nullable
              as int,
      sets: null == sets
          ? _value.sets
          : sets // ignore: cast_nullable_to_non_nullable
              as int,
      restBetweenSetsSeconds: null == restBetweenSetsSeconds
          ? _value.restBetweenSetsSeconds
          : restBetweenSetsSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      targetHands: null == targetHands
          ? _value.targetHands
          : targetHands // ignore: cast_nullable_to_non_nullable
              as String,
      powerMode: null == powerMode
          ? _value.powerMode
          : powerMode // ignore: cast_nullable_to_non_nullable
              as String,
      manualPowerKg: null == manualPowerKg
          ? _value.manualPowerKg
          : manualPowerKg // ignore: cast_nullable_to_non_nullable
              as int,
      isDefault: null == isDefault
          ? _value.isDefault
          : isDefault // ignore: cast_nullable_to_non_nullable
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
abstract class _$$EnduranceProfileModelImplCopyWith<$Res>
    implements $EnduranceProfileModelCopyWith<$Res> {
  factory _$$EnduranceProfileModelImplCopyWith(
          _$EnduranceProfileModelImpl value,
          $Res Function(_$EnduranceProfileModelImpl) then) =
      __$$EnduranceProfileModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String userId,
      String name,
      int maxPowerPercentage,
      int workDurationSeconds,
      int restDurationSeconds,
      int reps,
      int sets,
      int restBetweenSetsSeconds,
      String targetHands,
      String powerMode,
      int manualPowerKg,
      bool isDefault,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class __$$EnduranceProfileModelImplCopyWithImpl<$Res>
    extends _$EnduranceProfileModelCopyWithImpl<$Res,
        _$EnduranceProfileModelImpl>
    implements _$$EnduranceProfileModelImplCopyWith<$Res> {
  __$$EnduranceProfileModelImplCopyWithImpl(_$EnduranceProfileModelImpl _value,
      $Res Function(_$EnduranceProfileModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of EnduranceProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? maxPowerPercentage = null,
    Object? workDurationSeconds = null,
    Object? restDurationSeconds = null,
    Object? reps = null,
    Object? sets = null,
    Object? restBetweenSetsSeconds = null,
    Object? targetHands = null,
    Object? powerMode = null,
    Object? manualPowerKg = null,
    Object? isDefault = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$EnduranceProfileModelImpl(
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
      maxPowerPercentage: null == maxPowerPercentage
          ? _value.maxPowerPercentage
          : maxPowerPercentage // ignore: cast_nullable_to_non_nullable
              as int,
      workDurationSeconds: null == workDurationSeconds
          ? _value.workDurationSeconds
          : workDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      restDurationSeconds: null == restDurationSeconds
          ? _value.restDurationSeconds
          : restDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      reps: null == reps
          ? _value.reps
          : reps // ignore: cast_nullable_to_non_nullable
              as int,
      sets: null == sets
          ? _value.sets
          : sets // ignore: cast_nullable_to_non_nullable
              as int,
      restBetweenSetsSeconds: null == restBetweenSetsSeconds
          ? _value.restBetweenSetsSeconds
          : restBetweenSetsSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      targetHands: null == targetHands
          ? _value.targetHands
          : targetHands // ignore: cast_nullable_to_non_nullable
              as String,
      powerMode: null == powerMode
          ? _value.powerMode
          : powerMode // ignore: cast_nullable_to_non_nullable
              as String,
      manualPowerKg: null == manualPowerKg
          ? _value.manualPowerKg
          : manualPowerKg // ignore: cast_nullable_to_non_nullable
              as int,
      isDefault: null == isDefault
          ? _value.isDefault
          : isDefault // ignore: cast_nullable_to_non_nullable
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
class _$EnduranceProfileModelImpl implements _EnduranceProfileModel {
  const _$EnduranceProfileModelImpl(
      {required this.id,
      required this.userId,
      required this.name,
      required this.maxPowerPercentage,
      required this.workDurationSeconds,
      required this.restDurationSeconds,
      required this.reps,
      required this.sets,
      this.restBetweenSetsSeconds = 300,
      this.targetHands = 'both',
      this.powerMode = 'percentMaxPull',
      this.manualPowerKg = 20,
      this.isDefault = false,
      required this.createdAt,
      required this.updatedAt});

  factory _$EnduranceProfileModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$EnduranceProfileModelImplFromJson(json);

  @override
  final String id;
  @override
  final String userId;
  @override
  final String name;
  @override
  final int maxPowerPercentage;
  @override
  final int workDurationSeconds;
  @override
  final int restDurationSeconds;
  @override
  final int reps;
  @override
  final int sets;
  @override
  @JsonKey()
  final int restBetweenSetsSeconds;
  @override
  @JsonKey()
  final String targetHands;
  @override
  @JsonKey()
  final String powerMode;
  @override
  @JsonKey()
  final int manualPowerKg;
  @override
  @JsonKey()
  final bool isDefault;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'EnduranceProfileModel(id: $id, userId: $userId, name: $name, maxPowerPercentage: $maxPowerPercentage, workDurationSeconds: $workDurationSeconds, restDurationSeconds: $restDurationSeconds, reps: $reps, sets: $sets, restBetweenSetsSeconds: $restBetweenSetsSeconds, targetHands: $targetHands, powerMode: $powerMode, manualPowerKg: $manualPowerKg, isDefault: $isDefault, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EnduranceProfileModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.maxPowerPercentage, maxPowerPercentage) ||
                other.maxPowerPercentage == maxPowerPercentage) &&
            (identical(other.workDurationSeconds, workDurationSeconds) ||
                other.workDurationSeconds == workDurationSeconds) &&
            (identical(other.restDurationSeconds, restDurationSeconds) ||
                other.restDurationSeconds == restDurationSeconds) &&
            (identical(other.reps, reps) || other.reps == reps) &&
            (identical(other.sets, sets) || other.sets == sets) &&
            (identical(other.restBetweenSetsSeconds, restBetweenSetsSeconds) ||
                other.restBetweenSetsSeconds == restBetweenSetsSeconds) &&
            (identical(other.targetHands, targetHands) ||
                other.targetHands == targetHands) &&
            (identical(other.powerMode, powerMode) ||
                other.powerMode == powerMode) &&
            (identical(other.manualPowerKg, manualPowerKg) ||
                other.manualPowerKg == manualPowerKg) &&
            (identical(other.isDefault, isDefault) ||
                other.isDefault == isDefault) &&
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
      name,
      maxPowerPercentage,
      workDurationSeconds,
      restDurationSeconds,
      reps,
      sets,
      restBetweenSetsSeconds,
      targetHands,
      powerMode,
      manualPowerKg,
      isDefault,
      createdAt,
      updatedAt);

  /// Create a copy of EnduranceProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EnduranceProfileModelImplCopyWith<_$EnduranceProfileModelImpl>
      get copyWith => __$$EnduranceProfileModelImplCopyWithImpl<
          _$EnduranceProfileModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EnduranceProfileModelImplToJson(
      this,
    );
  }
}

abstract class _EnduranceProfileModel implements EnduranceProfileModel {
  const factory _EnduranceProfileModel(
      {required final String id,
      required final String userId,
      required final String name,
      required final int maxPowerPercentage,
      required final int workDurationSeconds,
      required final int restDurationSeconds,
      required final int reps,
      required final int sets,
      final int restBetweenSetsSeconds,
      final String targetHands,
      final String powerMode,
      final int manualPowerKg,
      final bool isDefault,
      required final DateTime createdAt,
      required final DateTime updatedAt}) = _$EnduranceProfileModelImpl;

  factory _EnduranceProfileModel.fromJson(Map<String, dynamic> json) =
      _$EnduranceProfileModelImpl.fromJson;

  @override
  String get id;
  @override
  String get userId;
  @override
  String get name;
  @override
  int get maxPowerPercentage;
  @override
  int get workDurationSeconds;
  @override
  int get restDurationSeconds;
  @override
  int get reps;
  @override
  int get sets;
  @override
  int get restBetweenSetsSeconds;
  @override
  String get targetHands;
  @override
  String get powerMode;
  @override
  int get manualPowerKg;
  @override
  bool get isDefault;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of EnduranceProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EnduranceProfileModelImplCopyWith<_$EnduranceProfileModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
