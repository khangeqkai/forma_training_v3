// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authentication_state_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AuthenticationStateEntity {
  String get deviceId => throw _privateConstructorUsedError;
  AuthState get authState => throw _privateConstructorUsedError;
  DateTime get startTime => throw _privateConstructorUsedError;
  DateTime? get completionTime => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  bool get isInProgress => throw _privateConstructorUsedError;
  bool get hasAppAuthenticated => throw _privateConstructorUsedError;
  bool get hasDeviceAuthenticated => throw _privateConstructorUsedError;
  int get phase1Attempts => throw _privateConstructorUsedError;
  int get phase2Attempts => throw _privateConstructorUsedError;
  DateTime? get lastAttemptTime => throw _privateConstructorUsedError;

  /// Create a copy of AuthenticationStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthenticationStateEntityCopyWith<AuthenticationStateEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthenticationStateEntityCopyWith<$Res> {
  factory $AuthenticationStateEntityCopyWith(AuthenticationStateEntity value,
          $Res Function(AuthenticationStateEntity) then) =
      _$AuthenticationStateEntityCopyWithImpl<$Res, AuthenticationStateEntity>;
  @useResult
  $Res call(
      {String deviceId,
      AuthState authState,
      DateTime startTime,
      DateTime? completionTime,
      String? error,
      bool isInProgress,
      bool hasAppAuthenticated,
      bool hasDeviceAuthenticated,
      int phase1Attempts,
      int phase2Attempts,
      DateTime? lastAttemptTime});
}

/// @nodoc
class _$AuthenticationStateEntityCopyWithImpl<$Res,
        $Val extends AuthenticationStateEntity>
    implements $AuthenticationStateEntityCopyWith<$Res> {
  _$AuthenticationStateEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthenticationStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? authState = null,
    Object? startTime = null,
    Object? completionTime = freezed,
    Object? error = freezed,
    Object? isInProgress = null,
    Object? hasAppAuthenticated = null,
    Object? hasDeviceAuthenticated = null,
    Object? phase1Attempts = null,
    Object? phase2Attempts = null,
    Object? lastAttemptTime = freezed,
  }) {
    return _then(_value.copyWith(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      authState: null == authState
          ? _value.authState
          : authState // ignore: cast_nullable_to_non_nullable
              as AuthState,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completionTime: freezed == completionTime
          ? _value.completionTime
          : completionTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      isInProgress: null == isInProgress
          ? _value.isInProgress
          : isInProgress // ignore: cast_nullable_to_non_nullable
              as bool,
      hasAppAuthenticated: null == hasAppAuthenticated
          ? _value.hasAppAuthenticated
          : hasAppAuthenticated // ignore: cast_nullable_to_non_nullable
              as bool,
      hasDeviceAuthenticated: null == hasDeviceAuthenticated
          ? _value.hasDeviceAuthenticated
          : hasDeviceAuthenticated // ignore: cast_nullable_to_non_nullable
              as bool,
      phase1Attempts: null == phase1Attempts
          ? _value.phase1Attempts
          : phase1Attempts // ignore: cast_nullable_to_non_nullable
              as int,
      phase2Attempts: null == phase2Attempts
          ? _value.phase2Attempts
          : phase2Attempts // ignore: cast_nullable_to_non_nullable
              as int,
      lastAttemptTime: freezed == lastAttemptTime
          ? _value.lastAttemptTime
          : lastAttemptTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AuthenticationStateEntityImplCopyWith<$Res>
    implements $AuthenticationStateEntityCopyWith<$Res> {
  factory _$$AuthenticationStateEntityImplCopyWith(
          _$AuthenticationStateEntityImpl value,
          $Res Function(_$AuthenticationStateEntityImpl) then) =
      __$$AuthenticationStateEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String deviceId,
      AuthState authState,
      DateTime startTime,
      DateTime? completionTime,
      String? error,
      bool isInProgress,
      bool hasAppAuthenticated,
      bool hasDeviceAuthenticated,
      int phase1Attempts,
      int phase2Attempts,
      DateTime? lastAttemptTime});
}

/// @nodoc
class __$$AuthenticationStateEntityImplCopyWithImpl<$Res>
    extends _$AuthenticationStateEntityCopyWithImpl<$Res,
        _$AuthenticationStateEntityImpl>
    implements _$$AuthenticationStateEntityImplCopyWith<$Res> {
  __$$AuthenticationStateEntityImplCopyWithImpl(
      _$AuthenticationStateEntityImpl _value,
      $Res Function(_$AuthenticationStateEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthenticationStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? authState = null,
    Object? startTime = null,
    Object? completionTime = freezed,
    Object? error = freezed,
    Object? isInProgress = null,
    Object? hasAppAuthenticated = null,
    Object? hasDeviceAuthenticated = null,
    Object? phase1Attempts = null,
    Object? phase2Attempts = null,
    Object? lastAttemptTime = freezed,
  }) {
    return _then(_$AuthenticationStateEntityImpl(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      authState: null == authState
          ? _value.authState
          : authState // ignore: cast_nullable_to_non_nullable
              as AuthState,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completionTime: freezed == completionTime
          ? _value.completionTime
          : completionTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      isInProgress: null == isInProgress
          ? _value.isInProgress
          : isInProgress // ignore: cast_nullable_to_non_nullable
              as bool,
      hasAppAuthenticated: null == hasAppAuthenticated
          ? _value.hasAppAuthenticated
          : hasAppAuthenticated // ignore: cast_nullable_to_non_nullable
              as bool,
      hasDeviceAuthenticated: null == hasDeviceAuthenticated
          ? _value.hasDeviceAuthenticated
          : hasDeviceAuthenticated // ignore: cast_nullable_to_non_nullable
              as bool,
      phase1Attempts: null == phase1Attempts
          ? _value.phase1Attempts
          : phase1Attempts // ignore: cast_nullable_to_non_nullable
              as int,
      phase2Attempts: null == phase2Attempts
          ? _value.phase2Attempts
          : phase2Attempts // ignore: cast_nullable_to_non_nullable
              as int,
      lastAttemptTime: freezed == lastAttemptTime
          ? _value.lastAttemptTime
          : lastAttemptTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$AuthenticationStateEntityImpl implements _AuthenticationStateEntity {
  const _$AuthenticationStateEntityImpl(
      {required this.deviceId,
      required this.authState,
      required this.startTime,
      this.completionTime,
      this.error,
      this.isInProgress = false,
      this.hasAppAuthenticated = false,
      this.hasDeviceAuthenticated = false,
      this.phase1Attempts = 0,
      this.phase2Attempts = 0,
      this.lastAttemptTime});

  @override
  final String deviceId;
  @override
  final AuthState authState;
  @override
  final DateTime startTime;
  @override
  final DateTime? completionTime;
  @override
  final String? error;
  @override
  @JsonKey()
  final bool isInProgress;
  @override
  @JsonKey()
  final bool hasAppAuthenticated;
  @override
  @JsonKey()
  final bool hasDeviceAuthenticated;
  @override
  @JsonKey()
  final int phase1Attempts;
  @override
  @JsonKey()
  final int phase2Attempts;
  @override
  final DateTime? lastAttemptTime;

  @override
  String toString() {
    return 'AuthenticationStateEntity(deviceId: $deviceId, authState: $authState, startTime: $startTime, completionTime: $completionTime, error: $error, isInProgress: $isInProgress, hasAppAuthenticated: $hasAppAuthenticated, hasDeviceAuthenticated: $hasDeviceAuthenticated, phase1Attempts: $phase1Attempts, phase2Attempts: $phase2Attempts, lastAttemptTime: $lastAttemptTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthenticationStateEntityImpl &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.authState, authState) ||
                other.authState == authState) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.completionTime, completionTime) ||
                other.completionTime == completionTime) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.isInProgress, isInProgress) ||
                other.isInProgress == isInProgress) &&
            (identical(other.hasAppAuthenticated, hasAppAuthenticated) ||
                other.hasAppAuthenticated == hasAppAuthenticated) &&
            (identical(other.hasDeviceAuthenticated, hasDeviceAuthenticated) ||
                other.hasDeviceAuthenticated == hasDeviceAuthenticated) &&
            (identical(other.phase1Attempts, phase1Attempts) ||
                other.phase1Attempts == phase1Attempts) &&
            (identical(other.phase2Attempts, phase2Attempts) ||
                other.phase2Attempts == phase2Attempts) &&
            (identical(other.lastAttemptTime, lastAttemptTime) ||
                other.lastAttemptTime == lastAttemptTime));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      deviceId,
      authState,
      startTime,
      completionTime,
      error,
      isInProgress,
      hasAppAuthenticated,
      hasDeviceAuthenticated,
      phase1Attempts,
      phase2Attempts,
      lastAttemptTime);

  /// Create a copy of AuthenticationStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthenticationStateEntityImplCopyWith<_$AuthenticationStateEntityImpl>
      get copyWith => __$$AuthenticationStateEntityImplCopyWithImpl<
          _$AuthenticationStateEntityImpl>(this, _$identity);
}

abstract class _AuthenticationStateEntity implements AuthenticationStateEntity {
  const factory _AuthenticationStateEntity(
      {required final String deviceId,
      required final AuthState authState,
      required final DateTime startTime,
      final DateTime? completionTime,
      final String? error,
      final bool isInProgress,
      final bool hasAppAuthenticated,
      final bool hasDeviceAuthenticated,
      final int phase1Attempts,
      final int phase2Attempts,
      final DateTime? lastAttemptTime}) = _$AuthenticationStateEntityImpl;

  @override
  String get deviceId;
  @override
  AuthState get authState;
  @override
  DateTime get startTime;
  @override
  DateTime? get completionTime;
  @override
  String? get error;
  @override
  bool get isInProgress;
  @override
  bool get hasAppAuthenticated;
  @override
  bool get hasDeviceAuthenticated;
  @override
  int get phase1Attempts;
  @override
  int get phase2Attempts;
  @override
  DateTime? get lastAttemptTime;

  /// Create a copy of AuthenticationStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthenticationStateEntityImplCopyWith<_$AuthenticationStateEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
