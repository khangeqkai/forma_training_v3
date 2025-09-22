// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ota_status_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$OtaStatusEntity {
  OtaStatusCode get statusCode => throw _privateConstructorUsedError;
  int get progressPercentage => throw _privateConstructorUsedError;
  int get expectedCrc32 => throw _privateConstructorUsedError;
  int get computedCrc32 => throw _privateConstructorUsedError;
  DateTime get timestamp => throw _privateConstructorUsedError;

  /// Create a copy of OtaStatusEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OtaStatusEntityCopyWith<OtaStatusEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OtaStatusEntityCopyWith<$Res> {
  factory $OtaStatusEntityCopyWith(
          OtaStatusEntity value, $Res Function(OtaStatusEntity) then) =
      _$OtaStatusEntityCopyWithImpl<$Res, OtaStatusEntity>;
  @useResult
  $Res call(
      {OtaStatusCode statusCode,
      int progressPercentage,
      int expectedCrc32,
      int computedCrc32,
      DateTime timestamp});

  $OtaStatusCodeCopyWith<$Res> get statusCode;
}

/// @nodoc
class _$OtaStatusEntityCopyWithImpl<$Res, $Val extends OtaStatusEntity>
    implements $OtaStatusEntityCopyWith<$Res> {
  _$OtaStatusEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OtaStatusEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? statusCode = null,
    Object? progressPercentage = null,
    Object? expectedCrc32 = null,
    Object? computedCrc32 = null,
    Object? timestamp = null,
  }) {
    return _then(_value.copyWith(
      statusCode: null == statusCode
          ? _value.statusCode
          : statusCode // ignore: cast_nullable_to_non_nullable
              as OtaStatusCode,
      progressPercentage: null == progressPercentage
          ? _value.progressPercentage
          : progressPercentage // ignore: cast_nullable_to_non_nullable
              as int,
      expectedCrc32: null == expectedCrc32
          ? _value.expectedCrc32
          : expectedCrc32 // ignore: cast_nullable_to_non_nullable
              as int,
      computedCrc32: null == computedCrc32
          ? _value.computedCrc32
          : computedCrc32 // ignore: cast_nullable_to_non_nullable
              as int,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }

  /// Create a copy of OtaStatusEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $OtaStatusCodeCopyWith<$Res> get statusCode {
    return $OtaStatusCodeCopyWith<$Res>(_value.statusCode, (value) {
      return _then(_value.copyWith(statusCode: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$OtaStatusEntityImplCopyWith<$Res>
    implements $OtaStatusEntityCopyWith<$Res> {
  factory _$$OtaStatusEntityImplCopyWith(_$OtaStatusEntityImpl value,
          $Res Function(_$OtaStatusEntityImpl) then) =
      __$$OtaStatusEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {OtaStatusCode statusCode,
      int progressPercentage,
      int expectedCrc32,
      int computedCrc32,
      DateTime timestamp});

  @override
  $OtaStatusCodeCopyWith<$Res> get statusCode;
}

/// @nodoc
class __$$OtaStatusEntityImplCopyWithImpl<$Res>
    extends _$OtaStatusEntityCopyWithImpl<$Res, _$OtaStatusEntityImpl>
    implements _$$OtaStatusEntityImplCopyWith<$Res> {
  __$$OtaStatusEntityImplCopyWithImpl(
      _$OtaStatusEntityImpl _value, $Res Function(_$OtaStatusEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaStatusEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? statusCode = null,
    Object? progressPercentage = null,
    Object? expectedCrc32 = null,
    Object? computedCrc32 = null,
    Object? timestamp = null,
  }) {
    return _then(_$OtaStatusEntityImpl(
      statusCode: null == statusCode
          ? _value.statusCode
          : statusCode // ignore: cast_nullable_to_non_nullable
              as OtaStatusCode,
      progressPercentage: null == progressPercentage
          ? _value.progressPercentage
          : progressPercentage // ignore: cast_nullable_to_non_nullable
              as int,
      expectedCrc32: null == expectedCrc32
          ? _value.expectedCrc32
          : expectedCrc32 // ignore: cast_nullable_to_non_nullable
              as int,
      computedCrc32: null == computedCrc32
          ? _value.computedCrc32
          : computedCrc32 // ignore: cast_nullable_to_non_nullable
              as int,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$OtaStatusEntityImpl extends _OtaStatusEntity {
  const _$OtaStatusEntityImpl(
      {required this.statusCode,
      required this.progressPercentage,
      this.expectedCrc32 = 0,
      this.computedCrc32 = 0,
      required this.timestamp})
      : super._();

  @override
  final OtaStatusCode statusCode;
  @override
  final int progressPercentage;
  @override
  @JsonKey()
  final int expectedCrc32;
  @override
  @JsonKey()
  final int computedCrc32;
  @override
  final DateTime timestamp;

  @override
  String toString() {
    return 'OtaStatusEntity(statusCode: $statusCode, progressPercentage: $progressPercentage, expectedCrc32: $expectedCrc32, computedCrc32: $computedCrc32, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OtaStatusEntityImpl &&
            (identical(other.statusCode, statusCode) ||
                other.statusCode == statusCode) &&
            (identical(other.progressPercentage, progressPercentage) ||
                other.progressPercentage == progressPercentage) &&
            (identical(other.expectedCrc32, expectedCrc32) ||
                other.expectedCrc32 == expectedCrc32) &&
            (identical(other.computedCrc32, computedCrc32) ||
                other.computedCrc32 == computedCrc32) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @override
  int get hashCode => Object.hash(runtimeType, statusCode, progressPercentage,
      expectedCrc32, computedCrc32, timestamp);

  /// Create a copy of OtaStatusEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OtaStatusEntityImplCopyWith<_$OtaStatusEntityImpl> get copyWith =>
      __$$OtaStatusEntityImplCopyWithImpl<_$OtaStatusEntityImpl>(
          this, _$identity);
}

abstract class _OtaStatusEntity extends OtaStatusEntity {
  const factory _OtaStatusEntity(
      {required final OtaStatusCode statusCode,
      required final int progressPercentage,
      final int expectedCrc32,
      final int computedCrc32,
      required final DateTime timestamp}) = _$OtaStatusEntityImpl;
  const _OtaStatusEntity._() : super._();

  @override
  OtaStatusCode get statusCode;
  @override
  int get progressPercentage;
  @override
  int get expectedCrc32;
  @override
  int get computedCrc32;
  @override
  DateTime get timestamp;

  /// Create a copy of OtaStatusEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OtaStatusEntityImplCopyWith<_$OtaStatusEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$OtaStatusCode {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function() active,
    required TResult Function() success,
    required TResult Function() errorBattery,
    required TResult Function() errorSize,
    required TResult Function() errorCrc32,
    required TResult Function() errorWrite,
    required TResult Function() errorFinalize,
    required TResult Function() errorAlreadyActive,
    required TResult Function(int code) unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function()? active,
    TResult? Function()? success,
    TResult? Function()? errorBattery,
    TResult? Function()? errorSize,
    TResult? Function()? errorCrc32,
    TResult? Function()? errorWrite,
    TResult? Function()? errorFinalize,
    TResult? Function()? errorAlreadyActive,
    TResult? Function(int code)? unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function()? active,
    TResult Function()? success,
    TResult Function()? errorBattery,
    TResult Function()? errorSize,
    TResult Function()? errorCrc32,
    TResult Function()? errorWrite,
    TResult Function()? errorFinalize,
    TResult Function()? errorAlreadyActive,
    TResult Function(int code)? unknown,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Active value) active,
    required TResult Function(_Success value) success,
    required TResult Function(_ErrorBattery value) errorBattery,
    required TResult Function(_ErrorSize value) errorSize,
    required TResult Function(_ErrorCrc32 value) errorCrc32,
    required TResult Function(_ErrorWrite value) errorWrite,
    required TResult Function(_ErrorFinalize value) errorFinalize,
    required TResult Function(_ErrorAlreadyActive value) errorAlreadyActive,
    required TResult Function(_Unknown value) unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Active value)? active,
    TResult? Function(_Success value)? success,
    TResult? Function(_ErrorBattery value)? errorBattery,
    TResult? Function(_ErrorSize value)? errorSize,
    TResult? Function(_ErrorCrc32 value)? errorCrc32,
    TResult? Function(_ErrorWrite value)? errorWrite,
    TResult? Function(_ErrorFinalize value)? errorFinalize,
    TResult? Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult? Function(_Unknown value)? unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Active value)? active,
    TResult Function(_Success value)? success,
    TResult Function(_ErrorBattery value)? errorBattery,
    TResult Function(_ErrorSize value)? errorSize,
    TResult Function(_ErrorCrc32 value)? errorCrc32,
    TResult Function(_ErrorWrite value)? errorWrite,
    TResult Function(_ErrorFinalize value)? errorFinalize,
    TResult Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult Function(_Unknown value)? unknown,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OtaStatusCodeCopyWith<$Res> {
  factory $OtaStatusCodeCopyWith(
          OtaStatusCode value, $Res Function(OtaStatusCode) then) =
      _$OtaStatusCodeCopyWithImpl<$Res, OtaStatusCode>;
}

/// @nodoc
class _$OtaStatusCodeCopyWithImpl<$Res, $Val extends OtaStatusCode>
    implements $OtaStatusCodeCopyWith<$Res> {
  _$OtaStatusCodeCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$IdleImplCopyWith<$Res> {
  factory _$$IdleImplCopyWith(
          _$IdleImpl value, $Res Function(_$IdleImpl) then) =
      __$$IdleImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$IdleImplCopyWithImpl<$Res>
    extends _$OtaStatusCodeCopyWithImpl<$Res, _$IdleImpl>
    implements _$$IdleImplCopyWith<$Res> {
  __$$IdleImplCopyWithImpl(_$IdleImpl _value, $Res Function(_$IdleImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$IdleImpl extends _Idle {
  const _$IdleImpl() : super._();

  @override
  String toString() {
    return 'OtaStatusCode.idle()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$IdleImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function() active,
    required TResult Function() success,
    required TResult Function() errorBattery,
    required TResult Function() errorSize,
    required TResult Function() errorCrc32,
    required TResult Function() errorWrite,
    required TResult Function() errorFinalize,
    required TResult Function() errorAlreadyActive,
    required TResult Function(int code) unknown,
  }) {
    return idle();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function()? active,
    TResult? Function()? success,
    TResult? Function()? errorBattery,
    TResult? Function()? errorSize,
    TResult? Function()? errorCrc32,
    TResult? Function()? errorWrite,
    TResult? Function()? errorFinalize,
    TResult? Function()? errorAlreadyActive,
    TResult? Function(int code)? unknown,
  }) {
    return idle?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function()? active,
    TResult Function()? success,
    TResult Function()? errorBattery,
    TResult Function()? errorSize,
    TResult Function()? errorCrc32,
    TResult Function()? errorWrite,
    TResult Function()? errorFinalize,
    TResult Function()? errorAlreadyActive,
    TResult Function(int code)? unknown,
    required TResult orElse(),
  }) {
    if (idle != null) {
      return idle();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Active value) active,
    required TResult Function(_Success value) success,
    required TResult Function(_ErrorBattery value) errorBattery,
    required TResult Function(_ErrorSize value) errorSize,
    required TResult Function(_ErrorCrc32 value) errorCrc32,
    required TResult Function(_ErrorWrite value) errorWrite,
    required TResult Function(_ErrorFinalize value) errorFinalize,
    required TResult Function(_ErrorAlreadyActive value) errorAlreadyActive,
    required TResult Function(_Unknown value) unknown,
  }) {
    return idle(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Active value)? active,
    TResult? Function(_Success value)? success,
    TResult? Function(_ErrorBattery value)? errorBattery,
    TResult? Function(_ErrorSize value)? errorSize,
    TResult? Function(_ErrorCrc32 value)? errorCrc32,
    TResult? Function(_ErrorWrite value)? errorWrite,
    TResult? Function(_ErrorFinalize value)? errorFinalize,
    TResult? Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult? Function(_Unknown value)? unknown,
  }) {
    return idle?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Active value)? active,
    TResult Function(_Success value)? success,
    TResult Function(_ErrorBattery value)? errorBattery,
    TResult Function(_ErrorSize value)? errorSize,
    TResult Function(_ErrorCrc32 value)? errorCrc32,
    TResult Function(_ErrorWrite value)? errorWrite,
    TResult Function(_ErrorFinalize value)? errorFinalize,
    TResult Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult Function(_Unknown value)? unknown,
    required TResult orElse(),
  }) {
    if (idle != null) {
      return idle(this);
    }
    return orElse();
  }
}

abstract class _Idle extends OtaStatusCode {
  const factory _Idle() = _$IdleImpl;
  const _Idle._() : super._();
}

/// @nodoc
abstract class _$$ActiveImplCopyWith<$Res> {
  factory _$$ActiveImplCopyWith(
          _$ActiveImpl value, $Res Function(_$ActiveImpl) then) =
      __$$ActiveImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ActiveImplCopyWithImpl<$Res>
    extends _$OtaStatusCodeCopyWithImpl<$Res, _$ActiveImpl>
    implements _$$ActiveImplCopyWith<$Res> {
  __$$ActiveImplCopyWithImpl(
      _$ActiveImpl _value, $Res Function(_$ActiveImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ActiveImpl extends _Active {
  const _$ActiveImpl() : super._();

  @override
  String toString() {
    return 'OtaStatusCode.active()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ActiveImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function() active,
    required TResult Function() success,
    required TResult Function() errorBattery,
    required TResult Function() errorSize,
    required TResult Function() errorCrc32,
    required TResult Function() errorWrite,
    required TResult Function() errorFinalize,
    required TResult Function() errorAlreadyActive,
    required TResult Function(int code) unknown,
  }) {
    return active();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function()? active,
    TResult? Function()? success,
    TResult? Function()? errorBattery,
    TResult? Function()? errorSize,
    TResult? Function()? errorCrc32,
    TResult? Function()? errorWrite,
    TResult? Function()? errorFinalize,
    TResult? Function()? errorAlreadyActive,
    TResult? Function(int code)? unknown,
  }) {
    return active?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function()? active,
    TResult Function()? success,
    TResult Function()? errorBattery,
    TResult Function()? errorSize,
    TResult Function()? errorCrc32,
    TResult Function()? errorWrite,
    TResult Function()? errorFinalize,
    TResult Function()? errorAlreadyActive,
    TResult Function(int code)? unknown,
    required TResult orElse(),
  }) {
    if (active != null) {
      return active();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Active value) active,
    required TResult Function(_Success value) success,
    required TResult Function(_ErrorBattery value) errorBattery,
    required TResult Function(_ErrorSize value) errorSize,
    required TResult Function(_ErrorCrc32 value) errorCrc32,
    required TResult Function(_ErrorWrite value) errorWrite,
    required TResult Function(_ErrorFinalize value) errorFinalize,
    required TResult Function(_ErrorAlreadyActive value) errorAlreadyActive,
    required TResult Function(_Unknown value) unknown,
  }) {
    return active(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Active value)? active,
    TResult? Function(_Success value)? success,
    TResult? Function(_ErrorBattery value)? errorBattery,
    TResult? Function(_ErrorSize value)? errorSize,
    TResult? Function(_ErrorCrc32 value)? errorCrc32,
    TResult? Function(_ErrorWrite value)? errorWrite,
    TResult? Function(_ErrorFinalize value)? errorFinalize,
    TResult? Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult? Function(_Unknown value)? unknown,
  }) {
    return active?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Active value)? active,
    TResult Function(_Success value)? success,
    TResult Function(_ErrorBattery value)? errorBattery,
    TResult Function(_ErrorSize value)? errorSize,
    TResult Function(_ErrorCrc32 value)? errorCrc32,
    TResult Function(_ErrorWrite value)? errorWrite,
    TResult Function(_ErrorFinalize value)? errorFinalize,
    TResult Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult Function(_Unknown value)? unknown,
    required TResult orElse(),
  }) {
    if (active != null) {
      return active(this);
    }
    return orElse();
  }
}

abstract class _Active extends OtaStatusCode {
  const factory _Active() = _$ActiveImpl;
  const _Active._() : super._();
}

/// @nodoc
abstract class _$$SuccessImplCopyWith<$Res> {
  factory _$$SuccessImplCopyWith(
          _$SuccessImpl value, $Res Function(_$SuccessImpl) then) =
      __$$SuccessImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$SuccessImplCopyWithImpl<$Res>
    extends _$OtaStatusCodeCopyWithImpl<$Res, _$SuccessImpl>
    implements _$$SuccessImplCopyWith<$Res> {
  __$$SuccessImplCopyWithImpl(
      _$SuccessImpl _value, $Res Function(_$SuccessImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$SuccessImpl extends _Success {
  const _$SuccessImpl() : super._();

  @override
  String toString() {
    return 'OtaStatusCode.success()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$SuccessImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function() active,
    required TResult Function() success,
    required TResult Function() errorBattery,
    required TResult Function() errorSize,
    required TResult Function() errorCrc32,
    required TResult Function() errorWrite,
    required TResult Function() errorFinalize,
    required TResult Function() errorAlreadyActive,
    required TResult Function(int code) unknown,
  }) {
    return success();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function()? active,
    TResult? Function()? success,
    TResult? Function()? errorBattery,
    TResult? Function()? errorSize,
    TResult? Function()? errorCrc32,
    TResult? Function()? errorWrite,
    TResult? Function()? errorFinalize,
    TResult? Function()? errorAlreadyActive,
    TResult? Function(int code)? unknown,
  }) {
    return success?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function()? active,
    TResult Function()? success,
    TResult Function()? errorBattery,
    TResult Function()? errorSize,
    TResult Function()? errorCrc32,
    TResult Function()? errorWrite,
    TResult Function()? errorFinalize,
    TResult Function()? errorAlreadyActive,
    TResult Function(int code)? unknown,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Active value) active,
    required TResult Function(_Success value) success,
    required TResult Function(_ErrorBattery value) errorBattery,
    required TResult Function(_ErrorSize value) errorSize,
    required TResult Function(_ErrorCrc32 value) errorCrc32,
    required TResult Function(_ErrorWrite value) errorWrite,
    required TResult Function(_ErrorFinalize value) errorFinalize,
    required TResult Function(_ErrorAlreadyActive value) errorAlreadyActive,
    required TResult Function(_Unknown value) unknown,
  }) {
    return success(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Active value)? active,
    TResult? Function(_Success value)? success,
    TResult? Function(_ErrorBattery value)? errorBattery,
    TResult? Function(_ErrorSize value)? errorSize,
    TResult? Function(_ErrorCrc32 value)? errorCrc32,
    TResult? Function(_ErrorWrite value)? errorWrite,
    TResult? Function(_ErrorFinalize value)? errorFinalize,
    TResult? Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult? Function(_Unknown value)? unknown,
  }) {
    return success?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Active value)? active,
    TResult Function(_Success value)? success,
    TResult Function(_ErrorBattery value)? errorBattery,
    TResult Function(_ErrorSize value)? errorSize,
    TResult Function(_ErrorCrc32 value)? errorCrc32,
    TResult Function(_ErrorWrite value)? errorWrite,
    TResult Function(_ErrorFinalize value)? errorFinalize,
    TResult Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult Function(_Unknown value)? unknown,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(this);
    }
    return orElse();
  }
}

abstract class _Success extends OtaStatusCode {
  const factory _Success() = _$SuccessImpl;
  const _Success._() : super._();
}

/// @nodoc
abstract class _$$ErrorBatteryImplCopyWith<$Res> {
  factory _$$ErrorBatteryImplCopyWith(
          _$ErrorBatteryImpl value, $Res Function(_$ErrorBatteryImpl) then) =
      __$$ErrorBatteryImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ErrorBatteryImplCopyWithImpl<$Res>
    extends _$OtaStatusCodeCopyWithImpl<$Res, _$ErrorBatteryImpl>
    implements _$$ErrorBatteryImplCopyWith<$Res> {
  __$$ErrorBatteryImplCopyWithImpl(
      _$ErrorBatteryImpl _value, $Res Function(_$ErrorBatteryImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ErrorBatteryImpl extends _ErrorBattery {
  const _$ErrorBatteryImpl() : super._();

  @override
  String toString() {
    return 'OtaStatusCode.errorBattery()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ErrorBatteryImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function() active,
    required TResult Function() success,
    required TResult Function() errorBattery,
    required TResult Function() errorSize,
    required TResult Function() errorCrc32,
    required TResult Function() errorWrite,
    required TResult Function() errorFinalize,
    required TResult Function() errorAlreadyActive,
    required TResult Function(int code) unknown,
  }) {
    return errorBattery();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function()? active,
    TResult? Function()? success,
    TResult? Function()? errorBattery,
    TResult? Function()? errorSize,
    TResult? Function()? errorCrc32,
    TResult? Function()? errorWrite,
    TResult? Function()? errorFinalize,
    TResult? Function()? errorAlreadyActive,
    TResult? Function(int code)? unknown,
  }) {
    return errorBattery?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function()? active,
    TResult Function()? success,
    TResult Function()? errorBattery,
    TResult Function()? errorSize,
    TResult Function()? errorCrc32,
    TResult Function()? errorWrite,
    TResult Function()? errorFinalize,
    TResult Function()? errorAlreadyActive,
    TResult Function(int code)? unknown,
    required TResult orElse(),
  }) {
    if (errorBattery != null) {
      return errorBattery();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Active value) active,
    required TResult Function(_Success value) success,
    required TResult Function(_ErrorBattery value) errorBattery,
    required TResult Function(_ErrorSize value) errorSize,
    required TResult Function(_ErrorCrc32 value) errorCrc32,
    required TResult Function(_ErrorWrite value) errorWrite,
    required TResult Function(_ErrorFinalize value) errorFinalize,
    required TResult Function(_ErrorAlreadyActive value) errorAlreadyActive,
    required TResult Function(_Unknown value) unknown,
  }) {
    return errorBattery(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Active value)? active,
    TResult? Function(_Success value)? success,
    TResult? Function(_ErrorBattery value)? errorBattery,
    TResult? Function(_ErrorSize value)? errorSize,
    TResult? Function(_ErrorCrc32 value)? errorCrc32,
    TResult? Function(_ErrorWrite value)? errorWrite,
    TResult? Function(_ErrorFinalize value)? errorFinalize,
    TResult? Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult? Function(_Unknown value)? unknown,
  }) {
    return errorBattery?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Active value)? active,
    TResult Function(_Success value)? success,
    TResult Function(_ErrorBattery value)? errorBattery,
    TResult Function(_ErrorSize value)? errorSize,
    TResult Function(_ErrorCrc32 value)? errorCrc32,
    TResult Function(_ErrorWrite value)? errorWrite,
    TResult Function(_ErrorFinalize value)? errorFinalize,
    TResult Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult Function(_Unknown value)? unknown,
    required TResult orElse(),
  }) {
    if (errorBattery != null) {
      return errorBattery(this);
    }
    return orElse();
  }
}

abstract class _ErrorBattery extends OtaStatusCode {
  const factory _ErrorBattery() = _$ErrorBatteryImpl;
  const _ErrorBattery._() : super._();
}

/// @nodoc
abstract class _$$ErrorSizeImplCopyWith<$Res> {
  factory _$$ErrorSizeImplCopyWith(
          _$ErrorSizeImpl value, $Res Function(_$ErrorSizeImpl) then) =
      __$$ErrorSizeImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ErrorSizeImplCopyWithImpl<$Res>
    extends _$OtaStatusCodeCopyWithImpl<$Res, _$ErrorSizeImpl>
    implements _$$ErrorSizeImplCopyWith<$Res> {
  __$$ErrorSizeImplCopyWithImpl(
      _$ErrorSizeImpl _value, $Res Function(_$ErrorSizeImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ErrorSizeImpl extends _ErrorSize {
  const _$ErrorSizeImpl() : super._();

  @override
  String toString() {
    return 'OtaStatusCode.errorSize()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ErrorSizeImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function() active,
    required TResult Function() success,
    required TResult Function() errorBattery,
    required TResult Function() errorSize,
    required TResult Function() errorCrc32,
    required TResult Function() errorWrite,
    required TResult Function() errorFinalize,
    required TResult Function() errorAlreadyActive,
    required TResult Function(int code) unknown,
  }) {
    return errorSize();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function()? active,
    TResult? Function()? success,
    TResult? Function()? errorBattery,
    TResult? Function()? errorSize,
    TResult? Function()? errorCrc32,
    TResult? Function()? errorWrite,
    TResult? Function()? errorFinalize,
    TResult? Function()? errorAlreadyActive,
    TResult? Function(int code)? unknown,
  }) {
    return errorSize?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function()? active,
    TResult Function()? success,
    TResult Function()? errorBattery,
    TResult Function()? errorSize,
    TResult Function()? errorCrc32,
    TResult Function()? errorWrite,
    TResult Function()? errorFinalize,
    TResult Function()? errorAlreadyActive,
    TResult Function(int code)? unknown,
    required TResult orElse(),
  }) {
    if (errorSize != null) {
      return errorSize();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Active value) active,
    required TResult Function(_Success value) success,
    required TResult Function(_ErrorBattery value) errorBattery,
    required TResult Function(_ErrorSize value) errorSize,
    required TResult Function(_ErrorCrc32 value) errorCrc32,
    required TResult Function(_ErrorWrite value) errorWrite,
    required TResult Function(_ErrorFinalize value) errorFinalize,
    required TResult Function(_ErrorAlreadyActive value) errorAlreadyActive,
    required TResult Function(_Unknown value) unknown,
  }) {
    return errorSize(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Active value)? active,
    TResult? Function(_Success value)? success,
    TResult? Function(_ErrorBattery value)? errorBattery,
    TResult? Function(_ErrorSize value)? errorSize,
    TResult? Function(_ErrorCrc32 value)? errorCrc32,
    TResult? Function(_ErrorWrite value)? errorWrite,
    TResult? Function(_ErrorFinalize value)? errorFinalize,
    TResult? Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult? Function(_Unknown value)? unknown,
  }) {
    return errorSize?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Active value)? active,
    TResult Function(_Success value)? success,
    TResult Function(_ErrorBattery value)? errorBattery,
    TResult Function(_ErrorSize value)? errorSize,
    TResult Function(_ErrorCrc32 value)? errorCrc32,
    TResult Function(_ErrorWrite value)? errorWrite,
    TResult Function(_ErrorFinalize value)? errorFinalize,
    TResult Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult Function(_Unknown value)? unknown,
    required TResult orElse(),
  }) {
    if (errorSize != null) {
      return errorSize(this);
    }
    return orElse();
  }
}

abstract class _ErrorSize extends OtaStatusCode {
  const factory _ErrorSize() = _$ErrorSizeImpl;
  const _ErrorSize._() : super._();
}

/// @nodoc
abstract class _$$ErrorCrc32ImplCopyWith<$Res> {
  factory _$$ErrorCrc32ImplCopyWith(
          _$ErrorCrc32Impl value, $Res Function(_$ErrorCrc32Impl) then) =
      __$$ErrorCrc32ImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ErrorCrc32ImplCopyWithImpl<$Res>
    extends _$OtaStatusCodeCopyWithImpl<$Res, _$ErrorCrc32Impl>
    implements _$$ErrorCrc32ImplCopyWith<$Res> {
  __$$ErrorCrc32ImplCopyWithImpl(
      _$ErrorCrc32Impl _value, $Res Function(_$ErrorCrc32Impl) _then)
      : super(_value, _then);

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ErrorCrc32Impl extends _ErrorCrc32 {
  const _$ErrorCrc32Impl() : super._();

  @override
  String toString() {
    return 'OtaStatusCode.errorCrc32()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ErrorCrc32Impl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function() active,
    required TResult Function() success,
    required TResult Function() errorBattery,
    required TResult Function() errorSize,
    required TResult Function() errorCrc32,
    required TResult Function() errorWrite,
    required TResult Function() errorFinalize,
    required TResult Function() errorAlreadyActive,
    required TResult Function(int code) unknown,
  }) {
    return errorCrc32();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function()? active,
    TResult? Function()? success,
    TResult? Function()? errorBattery,
    TResult? Function()? errorSize,
    TResult? Function()? errorCrc32,
    TResult? Function()? errorWrite,
    TResult? Function()? errorFinalize,
    TResult? Function()? errorAlreadyActive,
    TResult? Function(int code)? unknown,
  }) {
    return errorCrc32?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function()? active,
    TResult Function()? success,
    TResult Function()? errorBattery,
    TResult Function()? errorSize,
    TResult Function()? errorCrc32,
    TResult Function()? errorWrite,
    TResult Function()? errorFinalize,
    TResult Function()? errorAlreadyActive,
    TResult Function(int code)? unknown,
    required TResult orElse(),
  }) {
    if (errorCrc32 != null) {
      return errorCrc32();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Active value) active,
    required TResult Function(_Success value) success,
    required TResult Function(_ErrorBattery value) errorBattery,
    required TResult Function(_ErrorSize value) errorSize,
    required TResult Function(_ErrorCrc32 value) errorCrc32,
    required TResult Function(_ErrorWrite value) errorWrite,
    required TResult Function(_ErrorFinalize value) errorFinalize,
    required TResult Function(_ErrorAlreadyActive value) errorAlreadyActive,
    required TResult Function(_Unknown value) unknown,
  }) {
    return errorCrc32(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Active value)? active,
    TResult? Function(_Success value)? success,
    TResult? Function(_ErrorBattery value)? errorBattery,
    TResult? Function(_ErrorSize value)? errorSize,
    TResult? Function(_ErrorCrc32 value)? errorCrc32,
    TResult? Function(_ErrorWrite value)? errorWrite,
    TResult? Function(_ErrorFinalize value)? errorFinalize,
    TResult? Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult? Function(_Unknown value)? unknown,
  }) {
    return errorCrc32?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Active value)? active,
    TResult Function(_Success value)? success,
    TResult Function(_ErrorBattery value)? errorBattery,
    TResult Function(_ErrorSize value)? errorSize,
    TResult Function(_ErrorCrc32 value)? errorCrc32,
    TResult Function(_ErrorWrite value)? errorWrite,
    TResult Function(_ErrorFinalize value)? errorFinalize,
    TResult Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult Function(_Unknown value)? unknown,
    required TResult orElse(),
  }) {
    if (errorCrc32 != null) {
      return errorCrc32(this);
    }
    return orElse();
  }
}

abstract class _ErrorCrc32 extends OtaStatusCode {
  const factory _ErrorCrc32() = _$ErrorCrc32Impl;
  const _ErrorCrc32._() : super._();
}

/// @nodoc
abstract class _$$ErrorWriteImplCopyWith<$Res> {
  factory _$$ErrorWriteImplCopyWith(
          _$ErrorWriteImpl value, $Res Function(_$ErrorWriteImpl) then) =
      __$$ErrorWriteImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ErrorWriteImplCopyWithImpl<$Res>
    extends _$OtaStatusCodeCopyWithImpl<$Res, _$ErrorWriteImpl>
    implements _$$ErrorWriteImplCopyWith<$Res> {
  __$$ErrorWriteImplCopyWithImpl(
      _$ErrorWriteImpl _value, $Res Function(_$ErrorWriteImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ErrorWriteImpl extends _ErrorWrite {
  const _$ErrorWriteImpl() : super._();

  @override
  String toString() {
    return 'OtaStatusCode.errorWrite()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ErrorWriteImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function() active,
    required TResult Function() success,
    required TResult Function() errorBattery,
    required TResult Function() errorSize,
    required TResult Function() errorCrc32,
    required TResult Function() errorWrite,
    required TResult Function() errorFinalize,
    required TResult Function() errorAlreadyActive,
    required TResult Function(int code) unknown,
  }) {
    return errorWrite();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function()? active,
    TResult? Function()? success,
    TResult? Function()? errorBattery,
    TResult? Function()? errorSize,
    TResult? Function()? errorCrc32,
    TResult? Function()? errorWrite,
    TResult? Function()? errorFinalize,
    TResult? Function()? errorAlreadyActive,
    TResult? Function(int code)? unknown,
  }) {
    return errorWrite?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function()? active,
    TResult Function()? success,
    TResult Function()? errorBattery,
    TResult Function()? errorSize,
    TResult Function()? errorCrc32,
    TResult Function()? errorWrite,
    TResult Function()? errorFinalize,
    TResult Function()? errorAlreadyActive,
    TResult Function(int code)? unknown,
    required TResult orElse(),
  }) {
    if (errorWrite != null) {
      return errorWrite();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Active value) active,
    required TResult Function(_Success value) success,
    required TResult Function(_ErrorBattery value) errorBattery,
    required TResult Function(_ErrorSize value) errorSize,
    required TResult Function(_ErrorCrc32 value) errorCrc32,
    required TResult Function(_ErrorWrite value) errorWrite,
    required TResult Function(_ErrorFinalize value) errorFinalize,
    required TResult Function(_ErrorAlreadyActive value) errorAlreadyActive,
    required TResult Function(_Unknown value) unknown,
  }) {
    return errorWrite(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Active value)? active,
    TResult? Function(_Success value)? success,
    TResult? Function(_ErrorBattery value)? errorBattery,
    TResult? Function(_ErrorSize value)? errorSize,
    TResult? Function(_ErrorCrc32 value)? errorCrc32,
    TResult? Function(_ErrorWrite value)? errorWrite,
    TResult? Function(_ErrorFinalize value)? errorFinalize,
    TResult? Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult? Function(_Unknown value)? unknown,
  }) {
    return errorWrite?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Active value)? active,
    TResult Function(_Success value)? success,
    TResult Function(_ErrorBattery value)? errorBattery,
    TResult Function(_ErrorSize value)? errorSize,
    TResult Function(_ErrorCrc32 value)? errorCrc32,
    TResult Function(_ErrorWrite value)? errorWrite,
    TResult Function(_ErrorFinalize value)? errorFinalize,
    TResult Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult Function(_Unknown value)? unknown,
    required TResult orElse(),
  }) {
    if (errorWrite != null) {
      return errorWrite(this);
    }
    return orElse();
  }
}

abstract class _ErrorWrite extends OtaStatusCode {
  const factory _ErrorWrite() = _$ErrorWriteImpl;
  const _ErrorWrite._() : super._();
}

/// @nodoc
abstract class _$$ErrorFinalizeImplCopyWith<$Res> {
  factory _$$ErrorFinalizeImplCopyWith(
          _$ErrorFinalizeImpl value, $Res Function(_$ErrorFinalizeImpl) then) =
      __$$ErrorFinalizeImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ErrorFinalizeImplCopyWithImpl<$Res>
    extends _$OtaStatusCodeCopyWithImpl<$Res, _$ErrorFinalizeImpl>
    implements _$$ErrorFinalizeImplCopyWith<$Res> {
  __$$ErrorFinalizeImplCopyWithImpl(
      _$ErrorFinalizeImpl _value, $Res Function(_$ErrorFinalizeImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ErrorFinalizeImpl extends _ErrorFinalize {
  const _$ErrorFinalizeImpl() : super._();

  @override
  String toString() {
    return 'OtaStatusCode.errorFinalize()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ErrorFinalizeImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function() active,
    required TResult Function() success,
    required TResult Function() errorBattery,
    required TResult Function() errorSize,
    required TResult Function() errorCrc32,
    required TResult Function() errorWrite,
    required TResult Function() errorFinalize,
    required TResult Function() errorAlreadyActive,
    required TResult Function(int code) unknown,
  }) {
    return errorFinalize();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function()? active,
    TResult? Function()? success,
    TResult? Function()? errorBattery,
    TResult? Function()? errorSize,
    TResult? Function()? errorCrc32,
    TResult? Function()? errorWrite,
    TResult? Function()? errorFinalize,
    TResult? Function()? errorAlreadyActive,
    TResult? Function(int code)? unknown,
  }) {
    return errorFinalize?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function()? active,
    TResult Function()? success,
    TResult Function()? errorBattery,
    TResult Function()? errorSize,
    TResult Function()? errorCrc32,
    TResult Function()? errorWrite,
    TResult Function()? errorFinalize,
    TResult Function()? errorAlreadyActive,
    TResult Function(int code)? unknown,
    required TResult orElse(),
  }) {
    if (errorFinalize != null) {
      return errorFinalize();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Active value) active,
    required TResult Function(_Success value) success,
    required TResult Function(_ErrorBattery value) errorBattery,
    required TResult Function(_ErrorSize value) errorSize,
    required TResult Function(_ErrorCrc32 value) errorCrc32,
    required TResult Function(_ErrorWrite value) errorWrite,
    required TResult Function(_ErrorFinalize value) errorFinalize,
    required TResult Function(_ErrorAlreadyActive value) errorAlreadyActive,
    required TResult Function(_Unknown value) unknown,
  }) {
    return errorFinalize(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Active value)? active,
    TResult? Function(_Success value)? success,
    TResult? Function(_ErrorBattery value)? errorBattery,
    TResult? Function(_ErrorSize value)? errorSize,
    TResult? Function(_ErrorCrc32 value)? errorCrc32,
    TResult? Function(_ErrorWrite value)? errorWrite,
    TResult? Function(_ErrorFinalize value)? errorFinalize,
    TResult? Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult? Function(_Unknown value)? unknown,
  }) {
    return errorFinalize?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Active value)? active,
    TResult Function(_Success value)? success,
    TResult Function(_ErrorBattery value)? errorBattery,
    TResult Function(_ErrorSize value)? errorSize,
    TResult Function(_ErrorCrc32 value)? errorCrc32,
    TResult Function(_ErrorWrite value)? errorWrite,
    TResult Function(_ErrorFinalize value)? errorFinalize,
    TResult Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult Function(_Unknown value)? unknown,
    required TResult orElse(),
  }) {
    if (errorFinalize != null) {
      return errorFinalize(this);
    }
    return orElse();
  }
}

abstract class _ErrorFinalize extends OtaStatusCode {
  const factory _ErrorFinalize() = _$ErrorFinalizeImpl;
  const _ErrorFinalize._() : super._();
}

/// @nodoc
abstract class _$$ErrorAlreadyActiveImplCopyWith<$Res> {
  factory _$$ErrorAlreadyActiveImplCopyWith(_$ErrorAlreadyActiveImpl value,
          $Res Function(_$ErrorAlreadyActiveImpl) then) =
      __$$ErrorAlreadyActiveImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ErrorAlreadyActiveImplCopyWithImpl<$Res>
    extends _$OtaStatusCodeCopyWithImpl<$Res, _$ErrorAlreadyActiveImpl>
    implements _$$ErrorAlreadyActiveImplCopyWith<$Res> {
  __$$ErrorAlreadyActiveImplCopyWithImpl(_$ErrorAlreadyActiveImpl _value,
      $Res Function(_$ErrorAlreadyActiveImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ErrorAlreadyActiveImpl extends _ErrorAlreadyActive {
  const _$ErrorAlreadyActiveImpl() : super._();

  @override
  String toString() {
    return 'OtaStatusCode.errorAlreadyActive()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ErrorAlreadyActiveImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function() active,
    required TResult Function() success,
    required TResult Function() errorBattery,
    required TResult Function() errorSize,
    required TResult Function() errorCrc32,
    required TResult Function() errorWrite,
    required TResult Function() errorFinalize,
    required TResult Function() errorAlreadyActive,
    required TResult Function(int code) unknown,
  }) {
    return errorAlreadyActive();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function()? active,
    TResult? Function()? success,
    TResult? Function()? errorBattery,
    TResult? Function()? errorSize,
    TResult? Function()? errorCrc32,
    TResult? Function()? errorWrite,
    TResult? Function()? errorFinalize,
    TResult? Function()? errorAlreadyActive,
    TResult? Function(int code)? unknown,
  }) {
    return errorAlreadyActive?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function()? active,
    TResult Function()? success,
    TResult Function()? errorBattery,
    TResult Function()? errorSize,
    TResult Function()? errorCrc32,
    TResult Function()? errorWrite,
    TResult Function()? errorFinalize,
    TResult Function()? errorAlreadyActive,
    TResult Function(int code)? unknown,
    required TResult orElse(),
  }) {
    if (errorAlreadyActive != null) {
      return errorAlreadyActive();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Active value) active,
    required TResult Function(_Success value) success,
    required TResult Function(_ErrorBattery value) errorBattery,
    required TResult Function(_ErrorSize value) errorSize,
    required TResult Function(_ErrorCrc32 value) errorCrc32,
    required TResult Function(_ErrorWrite value) errorWrite,
    required TResult Function(_ErrorFinalize value) errorFinalize,
    required TResult Function(_ErrorAlreadyActive value) errorAlreadyActive,
    required TResult Function(_Unknown value) unknown,
  }) {
    return errorAlreadyActive(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Active value)? active,
    TResult? Function(_Success value)? success,
    TResult? Function(_ErrorBattery value)? errorBattery,
    TResult? Function(_ErrorSize value)? errorSize,
    TResult? Function(_ErrorCrc32 value)? errorCrc32,
    TResult? Function(_ErrorWrite value)? errorWrite,
    TResult? Function(_ErrorFinalize value)? errorFinalize,
    TResult? Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult? Function(_Unknown value)? unknown,
  }) {
    return errorAlreadyActive?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Active value)? active,
    TResult Function(_Success value)? success,
    TResult Function(_ErrorBattery value)? errorBattery,
    TResult Function(_ErrorSize value)? errorSize,
    TResult Function(_ErrorCrc32 value)? errorCrc32,
    TResult Function(_ErrorWrite value)? errorWrite,
    TResult Function(_ErrorFinalize value)? errorFinalize,
    TResult Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult Function(_Unknown value)? unknown,
    required TResult orElse(),
  }) {
    if (errorAlreadyActive != null) {
      return errorAlreadyActive(this);
    }
    return orElse();
  }
}

abstract class _ErrorAlreadyActive extends OtaStatusCode {
  const factory _ErrorAlreadyActive() = _$ErrorAlreadyActiveImpl;
  const _ErrorAlreadyActive._() : super._();
}

/// @nodoc
abstract class _$$UnknownImplCopyWith<$Res> {
  factory _$$UnknownImplCopyWith(
          _$UnknownImpl value, $Res Function(_$UnknownImpl) then) =
      __$$UnknownImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int code});
}

/// @nodoc
class __$$UnknownImplCopyWithImpl<$Res>
    extends _$OtaStatusCodeCopyWithImpl<$Res, _$UnknownImpl>
    implements _$$UnknownImplCopyWith<$Res> {
  __$$UnknownImplCopyWithImpl(
      _$UnknownImpl _value, $Res Function(_$UnknownImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
  }) {
    return _then(_$UnknownImpl(
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$UnknownImpl extends _Unknown {
  const _$UnknownImpl({required this.code}) : super._();

  @override
  final int code;

  @override
  String toString() {
    return 'OtaStatusCode.unknown(code: $code)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UnknownImpl &&
            (identical(other.code, code) || other.code == code));
  }

  @override
  int get hashCode => Object.hash(runtimeType, code);

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UnknownImplCopyWith<_$UnknownImpl> get copyWith =>
      __$$UnknownImplCopyWithImpl<_$UnknownImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function() active,
    required TResult Function() success,
    required TResult Function() errorBattery,
    required TResult Function() errorSize,
    required TResult Function() errorCrc32,
    required TResult Function() errorWrite,
    required TResult Function() errorFinalize,
    required TResult Function() errorAlreadyActive,
    required TResult Function(int code) unknown,
  }) {
    return unknown(code);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function()? active,
    TResult? Function()? success,
    TResult? Function()? errorBattery,
    TResult? Function()? errorSize,
    TResult? Function()? errorCrc32,
    TResult? Function()? errorWrite,
    TResult? Function()? errorFinalize,
    TResult? Function()? errorAlreadyActive,
    TResult? Function(int code)? unknown,
  }) {
    return unknown?.call(code);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function()? active,
    TResult Function()? success,
    TResult Function()? errorBattery,
    TResult Function()? errorSize,
    TResult Function()? errorCrc32,
    TResult Function()? errorWrite,
    TResult Function()? errorFinalize,
    TResult Function()? errorAlreadyActive,
    TResult Function(int code)? unknown,
    required TResult orElse(),
  }) {
    if (unknown != null) {
      return unknown(code);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Active value) active,
    required TResult Function(_Success value) success,
    required TResult Function(_ErrorBattery value) errorBattery,
    required TResult Function(_ErrorSize value) errorSize,
    required TResult Function(_ErrorCrc32 value) errorCrc32,
    required TResult Function(_ErrorWrite value) errorWrite,
    required TResult Function(_ErrorFinalize value) errorFinalize,
    required TResult Function(_ErrorAlreadyActive value) errorAlreadyActive,
    required TResult Function(_Unknown value) unknown,
  }) {
    return unknown(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Active value)? active,
    TResult? Function(_Success value)? success,
    TResult? Function(_ErrorBattery value)? errorBattery,
    TResult? Function(_ErrorSize value)? errorSize,
    TResult? Function(_ErrorCrc32 value)? errorCrc32,
    TResult? Function(_ErrorWrite value)? errorWrite,
    TResult? Function(_ErrorFinalize value)? errorFinalize,
    TResult? Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult? Function(_Unknown value)? unknown,
  }) {
    return unknown?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Active value)? active,
    TResult Function(_Success value)? success,
    TResult Function(_ErrorBattery value)? errorBattery,
    TResult Function(_ErrorSize value)? errorSize,
    TResult Function(_ErrorCrc32 value)? errorCrc32,
    TResult Function(_ErrorWrite value)? errorWrite,
    TResult Function(_ErrorFinalize value)? errorFinalize,
    TResult Function(_ErrorAlreadyActive value)? errorAlreadyActive,
    TResult Function(_Unknown value)? unknown,
    required TResult orElse(),
  }) {
    if (unknown != null) {
      return unknown(this);
    }
    return orElse();
  }
}

abstract class _Unknown extends OtaStatusCode {
  const factory _Unknown({required final int code}) = _$UnknownImpl;
  const _Unknown._() : super._();

  int get code;

  /// Create a copy of OtaStatusCode
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UnknownImplCopyWith<_$UnknownImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
