// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UserProfileModel _$UserProfileModelFromJson(Map<String, dynamic> json) {
  return _UserProfileModel.fromJson(json);
}

/// @nodoc
mixin _$UserProfileModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  String get userId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  @JsonKey(name: 'date_of_birth')
  DateTime get dateOfBirth => throw _privateConstructorUsedError;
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
  @JsonKey(name: 'onboard_complete', fromJson: _boolFromIntOrBool)
  bool get onboardComplete => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this UserProfileModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserProfileModelCopyWith<UserProfileModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserProfileModelCopyWith<$Res> {
  factory $UserProfileModelCopyWith(
          UserProfileModel value, $Res Function(UserProfileModel) then) =
      _$UserProfileModelCopyWithImpl<$Res, UserProfileModel>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      String name,
      @JsonKey(name: 'date_of_birth') DateTime dateOfBirth,
      String gender,
      @JsonKey(name: 'weight_kg') double weightKg,
      @JsonKey(name: 'height_cm') double heightCm,
      @JsonKey(name: 'bouldering_scale') String? boulderingScale,
      @JsonKey(name: 'bouldering_grade') String? boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') String? sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') String? sportClimbingGrade,
      @JsonKey(name: 'onboard_complete', fromJson: _boolFromIntOrBool)
      bool onboardComplete,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class _$UserProfileModelCopyWithImpl<$Res, $Val extends UserProfileModel>
    implements $UserProfileModelCopyWith<$Res> {
  _$UserProfileModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? dateOfBirth = null,
    Object? gender = null,
    Object? weightKg = null,
    Object? heightCm = null,
    Object? boulderingScale = freezed,
    Object? boulderingGrade = freezed,
    Object? sportClimbingScale = freezed,
    Object? sportClimbingGrade = freezed,
    Object? onboardComplete = null,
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
      dateOfBirth: null == dateOfBirth
          ? _value.dateOfBirth
          : dateOfBirth // ignore: cast_nullable_to_non_nullable
              as DateTime,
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
      onboardComplete: null == onboardComplete
          ? _value.onboardComplete
          : onboardComplete // ignore: cast_nullable_to_non_nullable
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
abstract class _$$UserProfileModelImplCopyWith<$Res>
    implements $UserProfileModelCopyWith<$Res> {
  factory _$$UserProfileModelImplCopyWith(_$UserProfileModelImpl value,
          $Res Function(_$UserProfileModelImpl) then) =
      __$$UserProfileModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      String name,
      @JsonKey(name: 'date_of_birth') DateTime dateOfBirth,
      String gender,
      @JsonKey(name: 'weight_kg') double weightKg,
      @JsonKey(name: 'height_cm') double heightCm,
      @JsonKey(name: 'bouldering_scale') String? boulderingScale,
      @JsonKey(name: 'bouldering_grade') String? boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') String? sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') String? sportClimbingGrade,
      @JsonKey(name: 'onboard_complete', fromJson: _boolFromIntOrBool)
      bool onboardComplete,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class __$$UserProfileModelImplCopyWithImpl<$Res>
    extends _$UserProfileModelCopyWithImpl<$Res, _$UserProfileModelImpl>
    implements _$$UserProfileModelImplCopyWith<$Res> {
  __$$UserProfileModelImplCopyWithImpl(_$UserProfileModelImpl _value,
      $Res Function(_$UserProfileModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? dateOfBirth = null,
    Object? gender = null,
    Object? weightKg = null,
    Object? heightCm = null,
    Object? boulderingScale = freezed,
    Object? boulderingGrade = freezed,
    Object? sportClimbingScale = freezed,
    Object? sportClimbingGrade = freezed,
    Object? onboardComplete = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$UserProfileModelImpl(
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
      dateOfBirth: null == dateOfBirth
          ? _value.dateOfBirth
          : dateOfBirth // ignore: cast_nullable_to_non_nullable
              as DateTime,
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
      onboardComplete: null == onboardComplete
          ? _value.onboardComplete
          : onboardComplete // ignore: cast_nullable_to_non_nullable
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
class _$UserProfileModelImpl implements _UserProfileModel {
  const _$UserProfileModelImpl(
      {required this.id,
      @JsonKey(name: 'user_id') required this.userId,
      required this.name,
      @JsonKey(name: 'date_of_birth') required this.dateOfBirth,
      required this.gender,
      @JsonKey(name: 'weight_kg') required this.weightKg,
      @JsonKey(name: 'height_cm') required this.heightCm,
      @JsonKey(name: 'bouldering_scale') this.boulderingScale,
      @JsonKey(name: 'bouldering_grade') this.boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') this.sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') this.sportClimbingGrade,
      @JsonKey(name: 'onboard_complete', fromJson: _boolFromIntOrBool)
      required this.onboardComplete,
      @JsonKey(name: 'created_at') required this.createdAt,
      @JsonKey(name: 'updated_at') required this.updatedAt});

  factory _$UserProfileModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserProfileModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'user_id')
  final String userId;
  @override
  final String name;
  @override
  @JsonKey(name: 'date_of_birth')
  final DateTime dateOfBirth;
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
  @JsonKey(name: 'onboard_complete', fromJson: _boolFromIntOrBool)
  final bool onboardComplete;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  @override
  String toString() {
    return 'UserProfileModel(id: $id, userId: $userId, name: $name, dateOfBirth: $dateOfBirth, gender: $gender, weightKg: $weightKg, heightCm: $heightCm, boulderingScale: $boulderingScale, boulderingGrade: $boulderingGrade, sportClimbingScale: $sportClimbingScale, sportClimbingGrade: $sportClimbingGrade, onboardComplete: $onboardComplete, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserProfileModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.dateOfBirth, dateOfBirth) ||
                other.dateOfBirth == dateOfBirth) &&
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
            (identical(other.onboardComplete, onboardComplete) ||
                other.onboardComplete == onboardComplete) &&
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
      dateOfBirth,
      gender,
      weightKg,
      heightCm,
      boulderingScale,
      boulderingGrade,
      sportClimbingScale,
      sportClimbingGrade,
      onboardComplete,
      createdAt,
      updatedAt);

  /// Create a copy of UserProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserProfileModelImplCopyWith<_$UserProfileModelImpl> get copyWith =>
      __$$UserProfileModelImplCopyWithImpl<_$UserProfileModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserProfileModelImplToJson(
      this,
    );
  }
}

abstract class _UserProfileModel implements UserProfileModel {
  const factory _UserProfileModel(
      {required final String id,
      @JsonKey(name: 'user_id') required final String userId,
      required final String name,
      @JsonKey(name: 'date_of_birth') required final DateTime dateOfBirth,
      required final String gender,
      @JsonKey(name: 'weight_kg') required final double weightKg,
      @JsonKey(name: 'height_cm') required final double heightCm,
      @JsonKey(name: 'bouldering_scale') final String? boulderingScale,
      @JsonKey(name: 'bouldering_grade') final String? boulderingGrade,
      @JsonKey(name: 'sport_climbing_scale') final String? sportClimbingScale,
      @JsonKey(name: 'sport_climbing_grade') final String? sportClimbingGrade,
      @JsonKey(name: 'onboard_complete', fromJson: _boolFromIntOrBool)
      required final bool onboardComplete,
      @JsonKey(name: 'created_at') required final DateTime createdAt,
      @JsonKey(name: 'updated_at')
      required final DateTime updatedAt}) = _$UserProfileModelImpl;

  factory _UserProfileModel.fromJson(Map<String, dynamic> json) =
      _$UserProfileModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'user_id')
  String get userId;
  @override
  String get name;
  @override
  @JsonKey(name: 'date_of_birth')
  DateTime get dateOfBirth;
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
  @JsonKey(name: 'onboard_complete', fromJson: _boolFromIntOrBool)
  bool get onboardComplete;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt;

  /// Create a copy of UserProfileModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserProfileModelImplCopyWith<_$UserProfileModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
