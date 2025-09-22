// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'climbing_metrics_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ClimbingMetricsModel _$ClimbingMetricsModelFromJson(Map<String, dynamic> json) {
  return _ClimbingMetricsModel.fromJson(json);
}

/// @nodoc
mixin _$ClimbingMetricsModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  String get userId => throw _privateConstructorUsedError;
  String get gender => throw _privateConstructorUsedError;
  @JsonKey(name: 'weight_kg')
  double get weightKg => throw _privateConstructorUsedError;
  @JsonKey(name: 'height_cm')
  double get heightCm =>
      throw _privateConstructorUsedError; // Dual climbing grade fields
  @JsonKey(name: 'bouldering_scale')
  String? get boulderingScale => throw _privateConstructorUsedError;
  @JsonKey(name: 'bouldering_grade')
  String? get boulderingGrade => throw _privateConstructorUsedError;
  @JsonKey(name: 'sport_climbing_scale')
  String? get sportClimbingScale => throw _privateConstructorUsedError;
  @JsonKey(name: 'sport_climbing_grade')
  String? get sportClimbingGrade => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this ClimbingMetricsModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ClimbingMetricsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ClimbingMetricsModelCopyWith<ClimbingMetricsModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClimbingMetricsModelCopyWith<$Res> {
  factory $ClimbingMetricsModelCopyWith(ClimbingMetricsModel value,
          $Res Function(ClimbingMetricsModel) then) =
      _$ClimbingMetricsModelCopyWithImpl<$Res, ClimbingMetricsModel>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      String gender,
      @JsonKey(name: 'weight_kg') double weightKg,
      @JsonKey(name: 'height_cm') double heightCm,
      @JsonKey(name: 'bouldering_scale') String? boulderingScale,
      @JsonKey(name: 'bouldering_grade') String? boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') String? sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') String? sportClimbingGrade,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class _$ClimbingMetricsModelCopyWithImpl<$Res,
        $Val extends ClimbingMetricsModel>
    implements $ClimbingMetricsModelCopyWith<$Res> {
  _$ClimbingMetricsModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ClimbingMetricsModel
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
              as String,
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
}

/// @nodoc
abstract class _$$ClimbingMetricsModelImplCopyWith<$Res>
    implements $ClimbingMetricsModelCopyWith<$Res> {
  factory _$$ClimbingMetricsModelImplCopyWith(_$ClimbingMetricsModelImpl value,
          $Res Function(_$ClimbingMetricsModelImpl) then) =
      __$$ClimbingMetricsModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      String gender,
      @JsonKey(name: 'weight_kg') double weightKg,
      @JsonKey(name: 'height_cm') double heightCm,
      @JsonKey(name: 'bouldering_scale') String? boulderingScale,
      @JsonKey(name: 'bouldering_grade') String? boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') String? sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') String? sportClimbingGrade,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class __$$ClimbingMetricsModelImplCopyWithImpl<$Res>
    extends _$ClimbingMetricsModelCopyWithImpl<$Res, _$ClimbingMetricsModelImpl>
    implements _$$ClimbingMetricsModelImplCopyWith<$Res> {
  __$$ClimbingMetricsModelImplCopyWithImpl(_$ClimbingMetricsModelImpl _value,
      $Res Function(_$ClimbingMetricsModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of ClimbingMetricsModel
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
    return _then(_$ClimbingMetricsModelImpl(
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
              as String,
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
@JsonSerializable()
class _$ClimbingMetricsModelImpl implements _ClimbingMetricsModel {
  const _$ClimbingMetricsModelImpl(
      {required this.id,
      @JsonKey(name: 'user_id') required this.userId,
      required this.gender,
      @JsonKey(name: 'weight_kg') required this.weightKg,
      @JsonKey(name: 'height_cm') required this.heightCm,
      @JsonKey(name: 'bouldering_scale') this.boulderingScale,
      @JsonKey(name: 'bouldering_grade') this.boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') this.sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') this.sportClimbingGrade,
      @JsonKey(name: 'created_at') required this.createdAt,
      @JsonKey(name: 'updated_at') required this.updatedAt});

  factory _$ClimbingMetricsModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ClimbingMetricsModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'user_id')
  final String userId;
  @override
  final String gender;
  @override
  @JsonKey(name: 'weight_kg')
  final double weightKg;
  @override
  @JsonKey(name: 'height_cm')
  final double heightCm;
// Dual climbing grade fields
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
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  @override
  String toString() {
    return 'ClimbingMetricsModel(id: $id, userId: $userId, gender: $gender, weightKg: $weightKg, heightCm: $heightCm, boulderingScale: $boulderingScale, boulderingGrade: $boulderingGrade, sportClimbingScale: $sportClimbingScale, sportClimbingGrade: $sportClimbingGrade, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClimbingMetricsModelImpl &&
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

  @JsonKey(includeFromJson: false, includeToJson: false)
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

  /// Create a copy of ClimbingMetricsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ClimbingMetricsModelImplCopyWith<_$ClimbingMetricsModelImpl>
      get copyWith =>
          __$$ClimbingMetricsModelImplCopyWithImpl<_$ClimbingMetricsModelImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ClimbingMetricsModelImplToJson(
      this,
    );
  }
}

abstract class _ClimbingMetricsModel implements ClimbingMetricsModel {
  const factory _ClimbingMetricsModel(
      {required final String id,
      @JsonKey(name: 'user_id') required final String userId,
      required final String gender,
      @JsonKey(name: 'weight_kg') required final double weightKg,
      @JsonKey(name: 'height_cm') required final double heightCm,
      @JsonKey(name: 'bouldering_scale') final String? boulderingScale,
      @JsonKey(name: 'bouldering_grade') final String? boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') final String? sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') final String? sportClimbingGrade,
      @JsonKey(name: 'created_at') required final DateTime createdAt,
      @JsonKey(name: 'updated_at')
      required final DateTime updatedAt}) = _$ClimbingMetricsModelImpl;

  factory _ClimbingMetricsModel.fromJson(Map<String, dynamic> json) =
      _$ClimbingMetricsModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'user_id')
  String get userId;
  @override
  String get gender;
  @override
  @JsonKey(name: 'weight_kg')
  double get weightKg;
  @override
  @JsonKey(name: 'height_cm')
  double get heightCm; // Dual climbing grade fields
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
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt;

  /// Create a copy of ClimbingMetricsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ClimbingMetricsModelImplCopyWith<_$ClimbingMetricsModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
