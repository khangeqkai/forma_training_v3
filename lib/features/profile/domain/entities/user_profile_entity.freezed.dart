// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$UserProfileEntity {
  String get id => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  DateTime get dateOfBirth => throw _privateConstructorUsedError;
  Gender get gender => throw _privateConstructorUsedError;
  double get weightKg => throw _privateConstructorUsedError;
  double get heightCm => throw _privateConstructorUsedError;
  ClimbingType? get climbingType => throw _privateConstructorUsedError;
  String? get climbingScale => throw _privateConstructorUsedError;
  String? get climbingGrade => throw _privateConstructorUsedError;
  bool get onboardComplete => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Create a copy of UserProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserProfileEntityCopyWith<UserProfileEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserProfileEntityCopyWith<$Res> {
  factory $UserProfileEntityCopyWith(
          UserProfileEntity value, $Res Function(UserProfileEntity) then) =
      _$UserProfileEntityCopyWithImpl<$Res, UserProfileEntity>;
  @useResult
  $Res call(
      {String id,
      String userId,
      String name,
      DateTime dateOfBirth,
      Gender gender,
      double weightKg,
      double heightCm,
      ClimbingType? climbingType,
      String? climbingScale,
      String? climbingGrade,
      bool onboardComplete,
      DateTime createdAt,
      DateTime updatedAt});

  $GenderCopyWith<$Res> get gender;
  $ClimbingTypeCopyWith<$Res>? get climbingType;
}

/// @nodoc
class _$UserProfileEntityCopyWithImpl<$Res, $Val extends UserProfileEntity>
    implements $UserProfileEntityCopyWith<$Res> {
  _$UserProfileEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserProfileEntity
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
    Object? climbingType = freezed,
    Object? climbingScale = freezed,
    Object? climbingGrade = freezed,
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
              as Gender,
      weightKg: null == weightKg
          ? _value.weightKg
          : weightKg // ignore: cast_nullable_to_non_nullable
              as double,
      heightCm: null == heightCm
          ? _value.heightCm
          : heightCm // ignore: cast_nullable_to_non_nullable
              as double,
      climbingType: freezed == climbingType
          ? _value.climbingType
          : climbingType // ignore: cast_nullable_to_non_nullable
              as ClimbingType?,
      climbingScale: freezed == climbingScale
          ? _value.climbingScale
          : climbingScale // ignore: cast_nullable_to_non_nullable
              as String?,
      climbingGrade: freezed == climbingGrade
          ? _value.climbingGrade
          : climbingGrade // ignore: cast_nullable_to_non_nullable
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

  /// Create a copy of UserProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GenderCopyWith<$Res> get gender {
    return $GenderCopyWith<$Res>(_value.gender, (value) {
      return _then(_value.copyWith(gender: value) as $Val);
    });
  }

  /// Create a copy of UserProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ClimbingTypeCopyWith<$Res>? get climbingType {
    if (_value.climbingType == null) {
      return null;
    }

    return $ClimbingTypeCopyWith<$Res>(_value.climbingType!, (value) {
      return _then(_value.copyWith(climbingType: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$UserProfileEntityImplCopyWith<$Res>
    implements $UserProfileEntityCopyWith<$Res> {
  factory _$$UserProfileEntityImplCopyWith(_$UserProfileEntityImpl value,
          $Res Function(_$UserProfileEntityImpl) then) =
      __$$UserProfileEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String userId,
      String name,
      DateTime dateOfBirth,
      Gender gender,
      double weightKg,
      double heightCm,
      ClimbingType? climbingType,
      String? climbingScale,
      String? climbingGrade,
      bool onboardComplete,
      DateTime createdAt,
      DateTime updatedAt});

  @override
  $GenderCopyWith<$Res> get gender;
  @override
  $ClimbingTypeCopyWith<$Res>? get climbingType;
}

/// @nodoc
class __$$UserProfileEntityImplCopyWithImpl<$Res>
    extends _$UserProfileEntityCopyWithImpl<$Res, _$UserProfileEntityImpl>
    implements _$$UserProfileEntityImplCopyWith<$Res> {
  __$$UserProfileEntityImplCopyWithImpl(_$UserProfileEntityImpl _value,
      $Res Function(_$UserProfileEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserProfileEntity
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
    Object? climbingType = freezed,
    Object? climbingScale = freezed,
    Object? climbingGrade = freezed,
    Object? onboardComplete = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$UserProfileEntityImpl(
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
              as Gender,
      weightKg: null == weightKg
          ? _value.weightKg
          : weightKg // ignore: cast_nullable_to_non_nullable
              as double,
      heightCm: null == heightCm
          ? _value.heightCm
          : heightCm // ignore: cast_nullable_to_non_nullable
              as double,
      climbingType: freezed == climbingType
          ? _value.climbingType
          : climbingType // ignore: cast_nullable_to_non_nullable
              as ClimbingType?,
      climbingScale: freezed == climbingScale
          ? _value.climbingScale
          : climbingScale // ignore: cast_nullable_to_non_nullable
              as String?,
      climbingGrade: freezed == climbingGrade
          ? _value.climbingGrade
          : climbingGrade // ignore: cast_nullable_to_non_nullable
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

class _$UserProfileEntityImpl extends _UserProfileEntity {
  const _$UserProfileEntityImpl(
      {required this.id,
      required this.userId,
      required this.name,
      required this.dateOfBirth,
      required this.gender,
      required this.weightKg,
      required this.heightCm,
      this.climbingType,
      this.climbingScale,
      this.climbingGrade,
      required this.onboardComplete,
      required this.createdAt,
      required this.updatedAt})
      : super._();

  @override
  final String id;
  @override
  final String userId;
  @override
  final String name;
  @override
  final DateTime dateOfBirth;
  @override
  final Gender gender;
  @override
  final double weightKg;
  @override
  final double heightCm;
  @override
  final ClimbingType? climbingType;
  @override
  final String? climbingScale;
  @override
  final String? climbingGrade;
  @override
  final bool onboardComplete;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'UserProfileEntity(id: $id, userId: $userId, name: $name, dateOfBirth: $dateOfBirth, gender: $gender, weightKg: $weightKg, heightCm: $heightCm, climbingType: $climbingType, climbingScale: $climbingScale, climbingGrade: $climbingGrade, onboardComplete: $onboardComplete, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserProfileEntityImpl &&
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
            (identical(other.climbingType, climbingType) ||
                other.climbingType == climbingType) &&
            (identical(other.climbingScale, climbingScale) ||
                other.climbingScale == climbingScale) &&
            (identical(other.climbingGrade, climbingGrade) ||
                other.climbingGrade == climbingGrade) &&
            (identical(other.onboardComplete, onboardComplete) ||
                other.onboardComplete == onboardComplete) &&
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
      name,
      dateOfBirth,
      gender,
      weightKg,
      heightCm,
      climbingType,
      climbingScale,
      climbingGrade,
      onboardComplete,
      createdAt,
      updatedAt);

  /// Create a copy of UserProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserProfileEntityImplCopyWith<_$UserProfileEntityImpl> get copyWith =>
      __$$UserProfileEntityImplCopyWithImpl<_$UserProfileEntityImpl>(
          this, _$identity);
}

abstract class _UserProfileEntity extends UserProfileEntity {
  const factory _UserProfileEntity(
      {required final String id,
      required final String userId,
      required final String name,
      required final DateTime dateOfBirth,
      required final Gender gender,
      required final double weightKg,
      required final double heightCm,
      final ClimbingType? climbingType,
      final String? climbingScale,
      final String? climbingGrade,
      required final bool onboardComplete,
      required final DateTime createdAt,
      required final DateTime updatedAt}) = _$UserProfileEntityImpl;
  const _UserProfileEntity._() : super._();

  @override
  String get id;
  @override
  String get userId;
  @override
  String get name;
  @override
  DateTime get dateOfBirth;
  @override
  Gender get gender;
  @override
  double get weightKg;
  @override
  double get heightCm;
  @override
  ClimbingType? get climbingType;
  @override
  String? get climbingScale;
  @override
  String? get climbingGrade;
  @override
  bool get onboardComplete;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of UserProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserProfileEntityImplCopyWith<_$UserProfileEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$Gender {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() male,
    required TResult Function() female,
    required TResult Function() other,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? male,
    TResult? Function()? female,
    TResult? Function()? other,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? male,
    TResult Function()? female,
    TResult Function()? other,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Male value) male,
    required TResult Function(_Female value) female,
    required TResult Function(_Other value) other,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Male value)? male,
    TResult? Function(_Female value)? female,
    TResult? Function(_Other value)? other,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Male value)? male,
    TResult Function(_Female value)? female,
    TResult Function(_Other value)? other,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GenderCopyWith<$Res> {
  factory $GenderCopyWith(Gender value, $Res Function(Gender) then) =
      _$GenderCopyWithImpl<$Res, Gender>;
}

/// @nodoc
class _$GenderCopyWithImpl<$Res, $Val extends Gender>
    implements $GenderCopyWith<$Res> {
  _$GenderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Gender
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$MaleImplCopyWith<$Res> {
  factory _$$MaleImplCopyWith(
          _$MaleImpl value, $Res Function(_$MaleImpl) then) =
      __$$MaleImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$MaleImplCopyWithImpl<$Res>
    extends _$GenderCopyWithImpl<$Res, _$MaleImpl>
    implements _$$MaleImplCopyWith<$Res> {
  __$$MaleImplCopyWithImpl(_$MaleImpl _value, $Res Function(_$MaleImpl) _then)
      : super(_value, _then);

  /// Create a copy of Gender
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$MaleImpl extends _Male {
  const _$MaleImpl() : super._();

  @override
  String toString() {
    return 'Gender.male()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$MaleImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() male,
    required TResult Function() female,
    required TResult Function() other,
  }) {
    return male();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? male,
    TResult? Function()? female,
    TResult? Function()? other,
  }) {
    return male?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? male,
    TResult Function()? female,
    TResult Function()? other,
    required TResult orElse(),
  }) {
    if (male != null) {
      return male();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Male value) male,
    required TResult Function(_Female value) female,
    required TResult Function(_Other value) other,
  }) {
    return male(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Male value)? male,
    TResult? Function(_Female value)? female,
    TResult? Function(_Other value)? other,
  }) {
    return male?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Male value)? male,
    TResult Function(_Female value)? female,
    TResult Function(_Other value)? other,
    required TResult orElse(),
  }) {
    if (male != null) {
      return male(this);
    }
    return orElse();
  }
}

abstract class _Male extends Gender {
  const factory _Male() = _$MaleImpl;
  const _Male._() : super._();
}

/// @nodoc
abstract class _$$FemaleImplCopyWith<$Res> {
  factory _$$FemaleImplCopyWith(
          _$FemaleImpl value, $Res Function(_$FemaleImpl) then) =
      __$$FemaleImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$FemaleImplCopyWithImpl<$Res>
    extends _$GenderCopyWithImpl<$Res, _$FemaleImpl>
    implements _$$FemaleImplCopyWith<$Res> {
  __$$FemaleImplCopyWithImpl(
      _$FemaleImpl _value, $Res Function(_$FemaleImpl) _then)
      : super(_value, _then);

  /// Create a copy of Gender
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$FemaleImpl extends _Female {
  const _$FemaleImpl() : super._();

  @override
  String toString() {
    return 'Gender.female()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$FemaleImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() male,
    required TResult Function() female,
    required TResult Function() other,
  }) {
    return female();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? male,
    TResult? Function()? female,
    TResult? Function()? other,
  }) {
    return female?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? male,
    TResult Function()? female,
    TResult Function()? other,
    required TResult orElse(),
  }) {
    if (female != null) {
      return female();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Male value) male,
    required TResult Function(_Female value) female,
    required TResult Function(_Other value) other,
  }) {
    return female(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Male value)? male,
    TResult? Function(_Female value)? female,
    TResult? Function(_Other value)? other,
  }) {
    return female?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Male value)? male,
    TResult Function(_Female value)? female,
    TResult Function(_Other value)? other,
    required TResult orElse(),
  }) {
    if (female != null) {
      return female(this);
    }
    return orElse();
  }
}

abstract class _Female extends Gender {
  const factory _Female() = _$FemaleImpl;
  const _Female._() : super._();
}

/// @nodoc
abstract class _$$OtherImplCopyWith<$Res> {
  factory _$$OtherImplCopyWith(
          _$OtherImpl value, $Res Function(_$OtherImpl) then) =
      __$$OtherImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$OtherImplCopyWithImpl<$Res>
    extends _$GenderCopyWithImpl<$Res, _$OtherImpl>
    implements _$$OtherImplCopyWith<$Res> {
  __$$OtherImplCopyWithImpl(
      _$OtherImpl _value, $Res Function(_$OtherImpl) _then)
      : super(_value, _then);

  /// Create a copy of Gender
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$OtherImpl extends _Other {
  const _$OtherImpl() : super._();

  @override
  String toString() {
    return 'Gender.other()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$OtherImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() male,
    required TResult Function() female,
    required TResult Function() other,
  }) {
    return other();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? male,
    TResult? Function()? female,
    TResult? Function()? other,
  }) {
    return other?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? male,
    TResult Function()? female,
    TResult Function()? other,
    required TResult orElse(),
  }) {
    if (other != null) {
      return other();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Male value) male,
    required TResult Function(_Female value) female,
    required TResult Function(_Other value) other,
  }) {
    return other(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Male value)? male,
    TResult? Function(_Female value)? female,
    TResult? Function(_Other value)? other,
  }) {
    return other?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Male value)? male,
    TResult Function(_Female value)? female,
    TResult Function(_Other value)? other,
    required TResult orElse(),
  }) {
    if (other != null) {
      return other(this);
    }
    return orElse();
  }
}

abstract class _Other extends Gender {
  const factory _Other() = _$OtherImpl;
  const _Other._() : super._();
}
