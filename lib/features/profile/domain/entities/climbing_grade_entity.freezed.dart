// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'climbing_grade_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ClimbingGradeEntity {
  ClimbingType get climbingType => throw _privateConstructorUsedError;
  String get scale => throw _privateConstructorUsedError;
  String get grade => throw _privateConstructorUsedError;

  /// Create a copy of ClimbingGradeEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ClimbingGradeEntityCopyWith<ClimbingGradeEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClimbingGradeEntityCopyWith<$Res> {
  factory $ClimbingGradeEntityCopyWith(
          ClimbingGradeEntity value, $Res Function(ClimbingGradeEntity) then) =
      _$ClimbingGradeEntityCopyWithImpl<$Res, ClimbingGradeEntity>;
  @useResult
  $Res call({ClimbingType climbingType, String scale, String grade});

  $ClimbingTypeCopyWith<$Res> get climbingType;
}

/// @nodoc
class _$ClimbingGradeEntityCopyWithImpl<$Res, $Val extends ClimbingGradeEntity>
    implements $ClimbingGradeEntityCopyWith<$Res> {
  _$ClimbingGradeEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ClimbingGradeEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? climbingType = null,
    Object? scale = null,
    Object? grade = null,
  }) {
    return _then(_value.copyWith(
      climbingType: null == climbingType
          ? _value.climbingType
          : climbingType // ignore: cast_nullable_to_non_nullable
              as ClimbingType,
      scale: null == scale
          ? _value.scale
          : scale // ignore: cast_nullable_to_non_nullable
              as String,
      grade: null == grade
          ? _value.grade
          : grade // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }

  /// Create a copy of ClimbingGradeEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ClimbingTypeCopyWith<$Res> get climbingType {
    return $ClimbingTypeCopyWith<$Res>(_value.climbingType, (value) {
      return _then(_value.copyWith(climbingType: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ClimbingGradeEntityImplCopyWith<$Res>
    implements $ClimbingGradeEntityCopyWith<$Res> {
  factory _$$ClimbingGradeEntityImplCopyWith(_$ClimbingGradeEntityImpl value,
          $Res Function(_$ClimbingGradeEntityImpl) then) =
      __$$ClimbingGradeEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({ClimbingType climbingType, String scale, String grade});

  @override
  $ClimbingTypeCopyWith<$Res> get climbingType;
}

/// @nodoc
class __$$ClimbingGradeEntityImplCopyWithImpl<$Res>
    extends _$ClimbingGradeEntityCopyWithImpl<$Res, _$ClimbingGradeEntityImpl>
    implements _$$ClimbingGradeEntityImplCopyWith<$Res> {
  __$$ClimbingGradeEntityImplCopyWithImpl(_$ClimbingGradeEntityImpl _value,
      $Res Function(_$ClimbingGradeEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of ClimbingGradeEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? climbingType = null,
    Object? scale = null,
    Object? grade = null,
  }) {
    return _then(_$ClimbingGradeEntityImpl(
      climbingType: null == climbingType
          ? _value.climbingType
          : climbingType // ignore: cast_nullable_to_non_nullable
              as ClimbingType,
      scale: null == scale
          ? _value.scale
          : scale // ignore: cast_nullable_to_non_nullable
              as String,
      grade: null == grade
          ? _value.grade
          : grade // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ClimbingGradeEntityImpl extends _ClimbingGradeEntity {
  const _$ClimbingGradeEntityImpl(
      {required this.climbingType, required this.scale, required this.grade})
      : super._();

  @override
  final ClimbingType climbingType;
  @override
  final String scale;
  @override
  final String grade;

  @override
  String toString() {
    return 'ClimbingGradeEntity(climbingType: $climbingType, scale: $scale, grade: $grade)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClimbingGradeEntityImpl &&
            (identical(other.climbingType, climbingType) ||
                other.climbingType == climbingType) &&
            (identical(other.scale, scale) || other.scale == scale) &&
            (identical(other.grade, grade) || other.grade == grade));
  }

  @override
  int get hashCode => Object.hash(runtimeType, climbingType, scale, grade);

  /// Create a copy of ClimbingGradeEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ClimbingGradeEntityImplCopyWith<_$ClimbingGradeEntityImpl> get copyWith =>
      __$$ClimbingGradeEntityImplCopyWithImpl<_$ClimbingGradeEntityImpl>(
          this, _$identity);
}

abstract class _ClimbingGradeEntity extends ClimbingGradeEntity {
  const factory _ClimbingGradeEntity(
      {required final ClimbingType climbingType,
      required final String scale,
      required final String grade}) = _$ClimbingGradeEntityImpl;
  const _ClimbingGradeEntity._() : super._();

  @override
  ClimbingType get climbingType;
  @override
  String get scale;
  @override
  String get grade;

  /// Create a copy of ClimbingGradeEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ClimbingGradeEntityImplCopyWith<_$ClimbingGradeEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$ClimbingType {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() bouldering,
    required TResult Function() sportClimbing,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? bouldering,
    TResult? Function()? sportClimbing,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? bouldering,
    TResult Function()? sportClimbing,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Bouldering value) bouldering,
    required TResult Function(_SportClimbing value) sportClimbing,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Bouldering value)? bouldering,
    TResult? Function(_SportClimbing value)? sportClimbing,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Bouldering value)? bouldering,
    TResult Function(_SportClimbing value)? sportClimbing,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClimbingTypeCopyWith<$Res> {
  factory $ClimbingTypeCopyWith(
          ClimbingType value, $Res Function(ClimbingType) then) =
      _$ClimbingTypeCopyWithImpl<$Res, ClimbingType>;
}

/// @nodoc
class _$ClimbingTypeCopyWithImpl<$Res, $Val extends ClimbingType>
    implements $ClimbingTypeCopyWith<$Res> {
  _$ClimbingTypeCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ClimbingType
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$BoulderingImplCopyWith<$Res> {
  factory _$$BoulderingImplCopyWith(
          _$BoulderingImpl value, $Res Function(_$BoulderingImpl) then) =
      __$$BoulderingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$BoulderingImplCopyWithImpl<$Res>
    extends _$ClimbingTypeCopyWithImpl<$Res, _$BoulderingImpl>
    implements _$$BoulderingImplCopyWith<$Res> {
  __$$BoulderingImplCopyWithImpl(
      _$BoulderingImpl _value, $Res Function(_$BoulderingImpl) _then)
      : super(_value, _then);

  /// Create a copy of ClimbingType
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$BoulderingImpl extends _Bouldering {
  const _$BoulderingImpl() : super._();

  @override
  String toString() {
    return 'ClimbingType.bouldering()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$BoulderingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() bouldering,
    required TResult Function() sportClimbing,
  }) {
    return bouldering();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? bouldering,
    TResult? Function()? sportClimbing,
  }) {
    return bouldering?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? bouldering,
    TResult Function()? sportClimbing,
    required TResult orElse(),
  }) {
    if (bouldering != null) {
      return bouldering();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Bouldering value) bouldering,
    required TResult Function(_SportClimbing value) sportClimbing,
  }) {
    return bouldering(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Bouldering value)? bouldering,
    TResult? Function(_SportClimbing value)? sportClimbing,
  }) {
    return bouldering?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Bouldering value)? bouldering,
    TResult Function(_SportClimbing value)? sportClimbing,
    required TResult orElse(),
  }) {
    if (bouldering != null) {
      return bouldering(this);
    }
    return orElse();
  }
}

abstract class _Bouldering extends ClimbingType {
  const factory _Bouldering() = _$BoulderingImpl;
  const _Bouldering._() : super._();
}

/// @nodoc
abstract class _$$SportClimbingImplCopyWith<$Res> {
  factory _$$SportClimbingImplCopyWith(
          _$SportClimbingImpl value, $Res Function(_$SportClimbingImpl) then) =
      __$$SportClimbingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$SportClimbingImplCopyWithImpl<$Res>
    extends _$ClimbingTypeCopyWithImpl<$Res, _$SportClimbingImpl>
    implements _$$SportClimbingImplCopyWith<$Res> {
  __$$SportClimbingImplCopyWithImpl(
      _$SportClimbingImpl _value, $Res Function(_$SportClimbingImpl) _then)
      : super(_value, _then);

  /// Create a copy of ClimbingType
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$SportClimbingImpl extends _SportClimbing {
  const _$SportClimbingImpl() : super._();

  @override
  String toString() {
    return 'ClimbingType.sportClimbing()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$SportClimbingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() bouldering,
    required TResult Function() sportClimbing,
  }) {
    return sportClimbing();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? bouldering,
    TResult? Function()? sportClimbing,
  }) {
    return sportClimbing?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? bouldering,
    TResult Function()? sportClimbing,
    required TResult orElse(),
  }) {
    if (sportClimbing != null) {
      return sportClimbing();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Bouldering value) bouldering,
    required TResult Function(_SportClimbing value) sportClimbing,
  }) {
    return sportClimbing(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Bouldering value)? bouldering,
    TResult? Function(_SportClimbing value)? sportClimbing,
  }) {
    return sportClimbing?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Bouldering value)? bouldering,
    TResult Function(_SportClimbing value)? sportClimbing,
    required TResult orElse(),
  }) {
    if (sportClimbing != null) {
      return sportClimbing(this);
    }
    return orElse();
  }
}

abstract class _SportClimbing extends ClimbingType {
  const factory _SportClimbing() = _$SportClimbingImpl;
  const _SportClimbing._() : super._();
}
