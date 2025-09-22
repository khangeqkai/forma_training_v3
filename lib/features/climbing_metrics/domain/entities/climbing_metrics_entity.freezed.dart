// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'climbing_metrics_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ClimbingMetricsEntity {
  String get id => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  Gender get gender => throw _privateConstructorUsedError;
  double get weightKg => throw _privateConstructorUsedError;
  double get heightCm =>
      throw _privateConstructorUsedError; // Dual climbing grade fields
  String? get boulderingScale => throw _privateConstructorUsedError;
  String? get boulderingGrade => throw _privateConstructorUsedError;
  String? get sportClimbingScale => throw _privateConstructorUsedError;
  String? get sportClimbingGrade => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Create a copy of ClimbingMetricsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ClimbingMetricsEntityCopyWith<ClimbingMetricsEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClimbingMetricsEntityCopyWith<$Res> {
  factory $ClimbingMetricsEntityCopyWith(ClimbingMetricsEntity value,
          $Res Function(ClimbingMetricsEntity) then) =
      _$ClimbingMetricsEntityCopyWithImpl<$Res, ClimbingMetricsEntity>;
  @useResult
  $Res call(
      {String id,
      String userId,
      Gender gender,
      double weightKg,
      double heightCm,
      String? boulderingScale,
      String? boulderingGrade,
      String? sportClimbingScale,
      String? sportClimbingGrade,
      DateTime createdAt,
      DateTime updatedAt});

  $GenderCopyWith<$Res> get gender;
}

/// @nodoc
class _$ClimbingMetricsEntityCopyWithImpl<$Res,
        $Val extends ClimbingMetricsEntity>
    implements $ClimbingMetricsEntityCopyWith<$Res> {
  _$ClimbingMetricsEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ClimbingMetricsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? gender = null,
    Object? weightKg = null,
    Object? heightCm = null,
    Object? boulderingScale = freezed,
    Object? boulderingGrade = freezed,
    Object? sportClimbingScale = freezed,
    Object? sportClimbingGrade = freezed,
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
      gender: null == gender
          ? _value.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as Gender,
      weightKg: null == weightKg
          ? _value.weightKg
          : weightKg // ignore: cast_nullable_to_non_nullable
              as double,
      heightCm: null == heightCm
          ? _value.heightCm
          : heightCm // ignore: cast_nullable_to_non_nullable
              as double,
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

  /// Create a copy of ClimbingMetricsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GenderCopyWith<$Res> get gender {
    return $GenderCopyWith<$Res>(_value.gender, (value) {
      return _then(_value.copyWith(gender: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ClimbingMetricsEntityImplCopyWith<$Res>
    implements $ClimbingMetricsEntityCopyWith<$Res> {
  factory _$$ClimbingMetricsEntityImplCopyWith(
          _$ClimbingMetricsEntityImpl value,
          $Res Function(_$ClimbingMetricsEntityImpl) then) =
      __$$ClimbingMetricsEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String userId,
      Gender gender,
      double weightKg,
      double heightCm,
      String? boulderingScale,
      String? boulderingGrade,
      String? sportClimbingScale,
      String? sportClimbingGrade,
      DateTime createdAt,
      DateTime updatedAt});

  @override
  $GenderCopyWith<$Res> get gender;
}

/// @nodoc
class __$$ClimbingMetricsEntityImplCopyWithImpl<$Res>
    extends _$ClimbingMetricsEntityCopyWithImpl<$Res,
        _$ClimbingMetricsEntityImpl>
    implements _$$ClimbingMetricsEntityImplCopyWith<$Res> {
  __$$ClimbingMetricsEntityImplCopyWithImpl(_$ClimbingMetricsEntityImpl _value,
      $Res Function(_$ClimbingMetricsEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of ClimbingMetricsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? gender = null,
    Object? weightKg = null,
    Object? heightCm = null,
    Object? boulderingScale = freezed,
    Object? boulderingGrade = freezed,
    Object? sportClimbingScale = freezed,
    Object? sportClimbingGrade = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$ClimbingMetricsEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      gender: null == gender
          ? _value.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as Gender,
      weightKg: null == weightKg
          ? _value.weightKg
          : weightKg // ignore: cast_nullable_to_non_nullable
              as double,
      heightCm: null == heightCm
          ? _value.heightCm
          : heightCm // ignore: cast_nullable_to_non_nullable
              as double,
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

class _$ClimbingMetricsEntityImpl extends _ClimbingMetricsEntity {
  const _$ClimbingMetricsEntityImpl(
      {required this.id,
      required this.userId,
      required this.gender,
      required this.weightKg,
      required this.heightCm,
      this.boulderingScale,
      this.boulderingGrade,
      this.sportClimbingScale,
      this.sportClimbingGrade,
      required this.createdAt,
      required this.updatedAt})
      : super._();

  @override
  final String id;
  @override
  final String userId;
  @override
  final Gender gender;
  @override
  final double weightKg;
  @override
  final double heightCm;
// Dual climbing grade fields
  @override
  final String? boulderingScale;
  @override
  final String? boulderingGrade;
  @override
  final String? sportClimbingScale;
  @override
  final String? sportClimbingGrade;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'ClimbingMetricsEntity(id: $id, userId: $userId, gender: $gender, weightKg: $weightKg, heightCm: $heightCm, boulderingScale: $boulderingScale, boulderingGrade: $boulderingGrade, sportClimbingScale: $sportClimbingScale, sportClimbingGrade: $sportClimbingGrade, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClimbingMetricsEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.weightKg, weightKg) ||
                other.weightKg == weightKg) &&
            (identical(other.heightCm, heightCm) ||
                other.heightCm == heightCm) &&
            (identical(other.boulderingScale, boulderingScale) ||
                other.boulderingScale == boulderingScale) &&
            (identical(other.boulderingGrade, boulderingGrade) ||
                other.boulderingGrade == boulderingGrade) &&
            (identical(other.sportClimbingScale, sportClimbingScale) ||
                other.sportClimbingScale == sportClimbingScale) &&
            (identical(other.sportClimbingGrade, sportClimbingGrade) ||
                other.sportClimbingGrade == sportClimbingGrade) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      gender,
      weightKg,
      heightCm,
      boulderingScale,
      boulderingGrade,
      sportClimbingScale,
      sportClimbingGrade,
      createdAt,
      updatedAt);

  /// Create a copy of ClimbingMetricsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ClimbingMetricsEntityImplCopyWith<_$ClimbingMetricsEntityImpl>
      get copyWith => __$$ClimbingMetricsEntityImplCopyWithImpl<
          _$ClimbingMetricsEntityImpl>(this, _$identity);
}

abstract class _ClimbingMetricsEntity extends ClimbingMetricsEntity {
  const factory _ClimbingMetricsEntity(
      {required final String id,
      required final String userId,
      required final Gender gender,
      required final double weightKg,
      required final double heightCm,
      final String? boulderingScale,
      final String? boulderingGrade,
      final String? sportClimbingScale,
      final String? sportClimbingGrade,
      required final DateTime createdAt,
      required final DateTime updatedAt}) = _$ClimbingMetricsEntityImpl;
  const _ClimbingMetricsEntity._() : super._();

  @override
  String get id;
  @override
  String get userId;
  @override
  Gender get gender;
  @override
  double get weightKg;
  @override
  double get heightCm; // Dual climbing grade fields
  @override
  String? get boulderingScale;
  @override
  String? get boulderingGrade;
  @override
  String? get sportClimbingScale;
  @override
  String? get sportClimbingGrade;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of ClimbingMetricsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ClimbingMetricsEntityImplCopyWith<_$ClimbingMetricsEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
