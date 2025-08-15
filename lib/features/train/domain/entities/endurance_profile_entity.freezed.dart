// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'endurance_profile_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

EnduranceProfileEntity _$EnduranceProfileEntityFromJson(
    Map<String, dynamic> json) {
  return _EnduranceProfileEntity.fromJson(json);
}

/// @nodoc
mixin _$EnduranceProfileEntity {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  int get maxPowerPercentage => throw _privateConstructorUsedError;
  int get workDurationSeconds => throw _privateConstructorUsedError;
  int get restDurationSeconds => throw _privateConstructorUsedError;
  int get reps => throw _privateConstructorUsedError;
  int get sets => throw _privateConstructorUsedError;
  int get restBetweenSetsSeconds =>
      throw _privateConstructorUsedError; // Default 5 minutes
  TargetHands get targetHands => throw _privateConstructorUsedError;
  PowerMode get powerMode => throw _privateConstructorUsedError;
  int get manualPowerKg => throw _privateConstructorUsedError;
  bool get isDefault => throw _privateConstructorUsedError;

  /// Serializes this EnduranceProfileEntity to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EnduranceProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EnduranceProfileEntityCopyWith<EnduranceProfileEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EnduranceProfileEntityCopyWith<$Res> {
  factory $EnduranceProfileEntityCopyWith(EnduranceProfileEntity value,
          $Res Function(EnduranceProfileEntity) then) =
      _$EnduranceProfileEntityCopyWithImpl<$Res, EnduranceProfileEntity>;
  @useResult
  $Res call(
      {String id,
      String name,
      int maxPowerPercentage,
      int workDurationSeconds,
      int restDurationSeconds,
      int reps,
      int sets,
      int restBetweenSetsSeconds,
      TargetHands targetHands,
      PowerMode powerMode,
      int manualPowerKg,
      bool isDefault});
}

/// @nodoc
class _$EnduranceProfileEntityCopyWithImpl<$Res,
        $Val extends EnduranceProfileEntity>
    implements $EnduranceProfileEntityCopyWith<$Res> {
  _$EnduranceProfileEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EnduranceProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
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
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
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
              as TargetHands,
      powerMode: null == powerMode
          ? _value.powerMode
          : powerMode // ignore: cast_nullable_to_non_nullable
              as PowerMode,
      manualPowerKg: null == manualPowerKg
          ? _value.manualPowerKg
          : manualPowerKg // ignore: cast_nullable_to_non_nullable
              as int,
      isDefault: null == isDefault
          ? _value.isDefault
          : isDefault // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EnduranceProfileEntityImplCopyWith<$Res>
    implements $EnduranceProfileEntityCopyWith<$Res> {
  factory _$$EnduranceProfileEntityImplCopyWith(
          _$EnduranceProfileEntityImpl value,
          $Res Function(_$EnduranceProfileEntityImpl) then) =
      __$$EnduranceProfileEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      int maxPowerPercentage,
      int workDurationSeconds,
      int restDurationSeconds,
      int reps,
      int sets,
      int restBetweenSetsSeconds,
      TargetHands targetHands,
      PowerMode powerMode,
      int manualPowerKg,
      bool isDefault});
}

/// @nodoc
class __$$EnduranceProfileEntityImplCopyWithImpl<$Res>
    extends _$EnduranceProfileEntityCopyWithImpl<$Res,
        _$EnduranceProfileEntityImpl>
    implements _$$EnduranceProfileEntityImplCopyWith<$Res> {
  __$$EnduranceProfileEntityImplCopyWithImpl(
      _$EnduranceProfileEntityImpl _value,
      $Res Function(_$EnduranceProfileEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of EnduranceProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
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
  }) {
    return _then(_$EnduranceProfileEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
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
              as TargetHands,
      powerMode: null == powerMode
          ? _value.powerMode
          : powerMode // ignore: cast_nullable_to_non_nullable
              as PowerMode,
      manualPowerKg: null == manualPowerKg
          ? _value.manualPowerKg
          : manualPowerKg // ignore: cast_nullable_to_non_nullable
              as int,
      isDefault: null == isDefault
          ? _value.isDefault
          : isDefault // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$EnduranceProfileEntityImpl implements _EnduranceProfileEntity {
  const _$EnduranceProfileEntityImpl(
      {required this.id,
      required this.name,
      required this.maxPowerPercentage,
      required this.workDurationSeconds,
      required this.restDurationSeconds,
      required this.reps,
      required this.sets,
      this.restBetweenSetsSeconds = 300,
      this.targetHands = TargetHands.both,
      this.powerMode = PowerMode.percentMaxPull,
      this.manualPowerKg = 20,
      this.isDefault = true});

  factory _$EnduranceProfileEntityImpl.fromJson(Map<String, dynamic> json) =>
      _$$EnduranceProfileEntityImplFromJson(json);

  @override
  final String id;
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
// Default 5 minutes
  @override
  @JsonKey()
  final TargetHands targetHands;
  @override
  @JsonKey()
  final PowerMode powerMode;
  @override
  @JsonKey()
  final int manualPowerKg;
  @override
  @JsonKey()
  final bool isDefault;

  @override
  String toString() {
    return 'EnduranceProfileEntity(id: $id, name: $name, maxPowerPercentage: $maxPowerPercentage, workDurationSeconds: $workDurationSeconds, restDurationSeconds: $restDurationSeconds, reps: $reps, sets: $sets, restBetweenSetsSeconds: $restBetweenSetsSeconds, targetHands: $targetHands, powerMode: $powerMode, manualPowerKg: $manualPowerKg, isDefault: $isDefault)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EnduranceProfileEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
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
                other.isDefault == isDefault));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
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
      isDefault);

  /// Create a copy of EnduranceProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EnduranceProfileEntityImplCopyWith<_$EnduranceProfileEntityImpl>
      get copyWith => __$$EnduranceProfileEntityImplCopyWithImpl<
          _$EnduranceProfileEntityImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EnduranceProfileEntityImplToJson(
      this,
    );
  }
}

abstract class _EnduranceProfileEntity implements EnduranceProfileEntity {
  const factory _EnduranceProfileEntity(
      {required final String id,
      required final String name,
      required final int maxPowerPercentage,
      required final int workDurationSeconds,
      required final int restDurationSeconds,
      required final int reps,
      required final int sets,
      final int restBetweenSetsSeconds,
      final TargetHands targetHands,
      final PowerMode powerMode,
      final int manualPowerKg,
      final bool isDefault}) = _$EnduranceProfileEntityImpl;

  factory _EnduranceProfileEntity.fromJson(Map<String, dynamic> json) =
      _$EnduranceProfileEntityImpl.fromJson;

  @override
  String get id;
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
  int get restBetweenSetsSeconds; // Default 5 minutes
  @override
  TargetHands get targetHands;
  @override
  PowerMode get powerMode;
  @override
  int get manualPowerKg;
  @override
  bool get isDefault;

  /// Create a copy of EnduranceProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EnduranceProfileEntityImplCopyWith<_$EnduranceProfileEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
