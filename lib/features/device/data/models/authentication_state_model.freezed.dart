// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authentication_state_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AuthenticationStateModel _$AuthenticationStateModelFromJson(
    Map<String, dynamic> json) {
  return _AuthenticationStateModel.fromJson(json);
}

/// @nodoc
mixin _$AuthenticationStateModel {
  String get deviceId => throw _privateConstructorUsedError;
  int get authStateValue => throw _privateConstructorUsedError;
  String get startTime => throw _privateConstructorUsedError;
  String? get completionTime => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  bool get isInProgress => throw _privateConstructorUsedError;
  bool get hasAppAuthenticated => throw _privateConstructorUsedError;
  bool get hasDeviceAuthenticated => throw _privateConstructorUsedError;
  int get phase1Attempts => throw _privateConstructorUsedError;
  int get phase2Attempts => throw _privateConstructorUsedError;
  String? get lastAttemptTime => throw _privateConstructorUsedError;

  /// Serializes this AuthenticationStateModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AuthenticationStateModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthenticationStateModelCopyWith<AuthenticationStateModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthenticationStateModelCopyWith<$Res> {
  factory $AuthenticationStateModelCopyWith(AuthenticationStateModel value,
          $Res Function(AuthenticationStateModel) then) =
      _$AuthenticationStateModelCopyWithImpl<$Res, AuthenticationStateModel>;
  @useResult
  $Res call(
      {String deviceId,
      int authStateValue,
      String startTime,
      String? completionTime,
      String? error,
      bool isInProgress,
      bool hasAppAuthenticated,
      bool hasDeviceAuthenticated,
      int phase1Attempts,
      int phase2Attempts,
      String? lastAttemptTime});
}

/// @nodoc
class _$AuthenticationStateModelCopyWithImpl<$Res,
        $Val extends AuthenticationStateModel>
    implements $AuthenticationStateModelCopyWith<$Res> {
  _$AuthenticationStateModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthenticationStateModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? authStateValue = null,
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
      authStateValue: null == authStateValue
          ? _value.authStateValue
          : authStateValue // ignore: cast_nullable_to_non_nullable
              as int,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      completionTime: freezed == completionTime
          ? _value.completionTime
          : completionTime // ignore: cast_nullable_to_non_nullable
              as String?,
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
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AuthenticationStateModelImplCopyWith<$Res>
    implements $AuthenticationStateModelCopyWith<$Res> {
  factory _$$AuthenticationStateModelImplCopyWith(
          _$AuthenticationStateModelImpl value,
          $Res Function(_$AuthenticationStateModelImpl) then) =
      __$$AuthenticationStateModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String deviceId,
      int authStateValue,
      String startTime,
      String? completionTime,
      String? error,
      bool isInProgress,
      bool hasAppAuthenticated,
      bool hasDeviceAuthenticated,
      int phase1Attempts,
      int phase2Attempts,
      String? lastAttemptTime});
}

/// @nodoc
class __$$AuthenticationStateModelImplCopyWithImpl<$Res>
    extends _$AuthenticationStateModelCopyWithImpl<$Res,
        _$AuthenticationStateModelImpl>
    implements _$$AuthenticationStateModelImplCopyWith<$Res> {
  __$$AuthenticationStateModelImplCopyWithImpl(
      _$AuthenticationStateModelImpl _value,
      $Res Function(_$AuthenticationStateModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthenticationStateModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? authStateValue = null,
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
    return _then(_$AuthenticationStateModelImpl(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      authStateValue: null == authStateValue
          ? _value.authStateValue
          : authStateValue // ignore: cast_nullable_to_non_nullable
              as int,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      completionTime: freezed == completionTime
          ? _value.completionTime
          : completionTime // ignore: cast_nullable_to_non_nullable
              as String?,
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
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AuthenticationStateModelImpl implements _AuthenticationStateModel {
  const _$AuthenticationStateModelImpl(
      {required this.deviceId,
      required this.authStateValue,
      required this.startTime,
      this.completionTime,
      this.error,
      this.isInProgress = false,
      this.hasAppAuthenticated = false,
      this.hasDeviceAuthenticated = false,
      this.phase1Attempts = 0,
      this.phase2Attempts = 0,
      this.lastAttemptTime});

  factory _$AuthenticationStateModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$AuthenticationStateModelImplFromJson(json);

  @override
  final String deviceId;
  @override
  final int authStateValue;
  @override
  final String startTime;
  @override
  final String? completionTime;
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
  final String? lastAttemptTime;

  @override
  String toString() {
    return 'AuthenticationStateModel(deviceId: $deviceId, authStateValue: $authStateValue, startTime: $startTime, completionTime: $completionTime, error: $error, isInProgress: $isInProgress, hasAppAuthenticated: $hasAppAuthenticated, hasDeviceAuthenticated: $hasDeviceAuthenticated, phase1Attempts: $phase1Attempts, phase2Attempts: $phase2Attempts, lastAttemptTime: $lastAttemptTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthenticationStateModelImpl &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.authStateValue, authStateValue) ||
                other.authStateValue == authStateValue) &&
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

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      deviceId,
      authStateValue,
      startTime,
      completionTime,
      error,
      isInProgress,
      hasAppAuthenticated,
      hasDeviceAuthenticated,
      phase1Attempts,
      phase2Attempts,
      lastAttemptTime);

  /// Create a copy of AuthenticationStateModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthenticationStateModelImplCopyWith<_$AuthenticationStateModelImpl>
      get copyWith => __$$AuthenticationStateModelImplCopyWithImpl<
          _$AuthenticationStateModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AuthenticationStateModelImplToJson(
      this,
    );
  }
}

abstract class _AuthenticationStateModel implements AuthenticationStateModel {
  const factory _AuthenticationStateModel(
      {required final String deviceId,
      required final int authStateValue,
      required final String startTime,
      final String? completionTime,
      final String? error,
      final bool isInProgress,
      final bool hasAppAuthenticated,
      final bool hasDeviceAuthenticated,
      final int phase1Attempts,
      final int phase2Attempts,
      final String? lastAttemptTime}) = _$AuthenticationStateModelImpl;

  factory _AuthenticationStateModel.fromJson(Map<String, dynamic> json) =
      _$AuthenticationStateModelImpl.fromJson;

  @override
  String get deviceId;
  @override
  int get authStateValue;
  @override
  String get startTime;
  @override
  String? get completionTime;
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
  String? get lastAttemptTime;

  /// Create a copy of AuthenticationStateModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthenticationStateModelImplCopyWith<_$AuthenticationStateModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
