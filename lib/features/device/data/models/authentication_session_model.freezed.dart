// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authentication_session_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AuthenticationSessionModel _$AuthenticationSessionModelFromJson(
    Map<String, dynamic> json) {
  return _AuthenticationSessionModel.fromJson(json);
}

/// @nodoc
mixin _$AuthenticationSessionModel {
  String get deviceId => throw _privateConstructorUsedError;
  String get sessionId => throw _privateConstructorUsedError;
  String get startTime => throw _privateConstructorUsedError;
  String? get lastActivityTime => throw _privateConstructorUsedError;
  String get deviceIdBytes =>
      throw _privateConstructorUsedError; // Base64 encoded
  String? get deviceChallenge =>
      throw _privateConstructorUsedError; // Base64 encoded
  String? get appChallenge =>
      throw _privateConstructorUsedError; // Base64 encoded
  String? get appResponse =>
      throw _privateConstructorUsedError; // Base64 encoded
  String? get deviceResponse =>
      throw _privateConstructorUsedError; // Base64 encoded
  bool get isActive => throw _privateConstructorUsedError;
  bool get isExpired => throw _privateConstructorUsedError;
  String? get deviceName => throw _privateConstructorUsedError;
  String? get deviceMacAddress => throw _privateConstructorUsedError;

  /// Serializes this AuthenticationSessionModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AuthenticationSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthenticationSessionModelCopyWith<AuthenticationSessionModel>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthenticationSessionModelCopyWith<$Res> {
  factory $AuthenticationSessionModelCopyWith(AuthenticationSessionModel value,
          $Res Function(AuthenticationSessionModel) then) =
      _$AuthenticationSessionModelCopyWithImpl<$Res,
          AuthenticationSessionModel>;
  @useResult
  $Res call(
      {String deviceId,
      String sessionId,
      String startTime,
      String? lastActivityTime,
      String deviceIdBytes,
      String? deviceChallenge,
      String? appChallenge,
      String? appResponse,
      String? deviceResponse,
      bool isActive,
      bool isExpired,
      String? deviceName,
      String? deviceMacAddress});
}

/// @nodoc
class _$AuthenticationSessionModelCopyWithImpl<$Res,
        $Val extends AuthenticationSessionModel>
    implements $AuthenticationSessionModelCopyWith<$Res> {
  _$AuthenticationSessionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthenticationSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? sessionId = null,
    Object? startTime = null,
    Object? lastActivityTime = freezed,
    Object? deviceIdBytes = null,
    Object? deviceChallenge = freezed,
    Object? appChallenge = freezed,
    Object? appResponse = freezed,
    Object? deviceResponse = freezed,
    Object? isActive = null,
    Object? isExpired = null,
    Object? deviceName = freezed,
    Object? deviceMacAddress = freezed,
  }) {
    return _then(_value.copyWith(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      lastActivityTime: freezed == lastActivityTime
          ? _value.lastActivityTime
          : lastActivityTime // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceIdBytes: null == deviceIdBytes
          ? _value.deviceIdBytes
          : deviceIdBytes // ignore: cast_nullable_to_non_nullable
              as String,
      deviceChallenge: freezed == deviceChallenge
          ? _value.deviceChallenge
          : deviceChallenge // ignore: cast_nullable_to_non_nullable
              as String?,
      appChallenge: freezed == appChallenge
          ? _value.appChallenge
          : appChallenge // ignore: cast_nullable_to_non_nullable
              as String?,
      appResponse: freezed == appResponse
          ? _value.appResponse
          : appResponse // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceResponse: freezed == deviceResponse
          ? _value.deviceResponse
          : deviceResponse // ignore: cast_nullable_to_non_nullable
              as String?,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      isExpired: null == isExpired
          ? _value.isExpired
          : isExpired // ignore: cast_nullable_to_non_nullable
              as bool,
      deviceName: freezed == deviceName
          ? _value.deviceName
          : deviceName // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceMacAddress: freezed == deviceMacAddress
          ? _value.deviceMacAddress
          : deviceMacAddress // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AuthenticationSessionModelImplCopyWith<$Res>
    implements $AuthenticationSessionModelCopyWith<$Res> {
  factory _$$AuthenticationSessionModelImplCopyWith(
          _$AuthenticationSessionModelImpl value,
          $Res Function(_$AuthenticationSessionModelImpl) then) =
      __$$AuthenticationSessionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String deviceId,
      String sessionId,
      String startTime,
      String? lastActivityTime,
      String deviceIdBytes,
      String? deviceChallenge,
      String? appChallenge,
      String? appResponse,
      String? deviceResponse,
      bool isActive,
      bool isExpired,
      String? deviceName,
      String? deviceMacAddress});
}

/// @nodoc
class __$$AuthenticationSessionModelImplCopyWithImpl<$Res>
    extends _$AuthenticationSessionModelCopyWithImpl<$Res,
        _$AuthenticationSessionModelImpl>
    implements _$$AuthenticationSessionModelImplCopyWith<$Res> {
  __$$AuthenticationSessionModelImplCopyWithImpl(
      _$AuthenticationSessionModelImpl _value,
      $Res Function(_$AuthenticationSessionModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthenticationSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? sessionId = null,
    Object? startTime = null,
    Object? lastActivityTime = freezed,
    Object? deviceIdBytes = null,
    Object? deviceChallenge = freezed,
    Object? appChallenge = freezed,
    Object? appResponse = freezed,
    Object? deviceResponse = freezed,
    Object? isActive = null,
    Object? isExpired = null,
    Object? deviceName = freezed,
    Object? deviceMacAddress = freezed,
  }) {
    return _then(_$AuthenticationSessionModelImpl(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      lastActivityTime: freezed == lastActivityTime
          ? _value.lastActivityTime
          : lastActivityTime // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceIdBytes: null == deviceIdBytes
          ? _value.deviceIdBytes
          : deviceIdBytes // ignore: cast_nullable_to_non_nullable
              as String,
      deviceChallenge: freezed == deviceChallenge
          ? _value.deviceChallenge
          : deviceChallenge // ignore: cast_nullable_to_non_nullable
              as String?,
      appChallenge: freezed == appChallenge
          ? _value.appChallenge
          : appChallenge // ignore: cast_nullable_to_non_nullable
              as String?,
      appResponse: freezed == appResponse
          ? _value.appResponse
          : appResponse // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceResponse: freezed == deviceResponse
          ? _value.deviceResponse
          : deviceResponse // ignore: cast_nullable_to_non_nullable
              as String?,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      isExpired: null == isExpired
          ? _value.isExpired
          : isExpired // ignore: cast_nullable_to_non_nullable
              as bool,
      deviceName: freezed == deviceName
          ? _value.deviceName
          : deviceName // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceMacAddress: freezed == deviceMacAddress
          ? _value.deviceMacAddress
          : deviceMacAddress // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AuthenticationSessionModelImpl implements _AuthenticationSessionModel {
  const _$AuthenticationSessionModelImpl(
      {required this.deviceId,
      required this.sessionId,
      required this.startTime,
      this.lastActivityTime,
      required this.deviceIdBytes,
      this.deviceChallenge,
      this.appChallenge,
      this.appResponse,
      this.deviceResponse,
      this.isActive = false,
      this.isExpired = false,
      this.deviceName,
      this.deviceMacAddress});

  factory _$AuthenticationSessionModelImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$AuthenticationSessionModelImplFromJson(json);

  @override
  final String deviceId;
  @override
  final String sessionId;
  @override
  final String startTime;
  @override
  final String? lastActivityTime;
  @override
  final String deviceIdBytes;
// Base64 encoded
  @override
  final String? deviceChallenge;
// Base64 encoded
  @override
  final String? appChallenge;
// Base64 encoded
  @override
  final String? appResponse;
// Base64 encoded
  @override
  final String? deviceResponse;
// Base64 encoded
  @override
  @JsonKey()
  final bool isActive;
  @override
  @JsonKey()
  final bool isExpired;
  @override
  final String? deviceName;
  @override
  final String? deviceMacAddress;

  @override
  String toString() {
    return 'AuthenticationSessionModel(deviceId: $deviceId, sessionId: $sessionId, startTime: $startTime, lastActivityTime: $lastActivityTime, deviceIdBytes: $deviceIdBytes, deviceChallenge: $deviceChallenge, appChallenge: $appChallenge, appResponse: $appResponse, deviceResponse: $deviceResponse, isActive: $isActive, isExpired: $isExpired, deviceName: $deviceName, deviceMacAddress: $deviceMacAddress)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthenticationSessionModelImpl &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.lastActivityTime, lastActivityTime) ||
                other.lastActivityTime == lastActivityTime) &&
            (identical(other.deviceIdBytes, deviceIdBytes) ||
                other.deviceIdBytes == deviceIdBytes) &&
            (identical(other.deviceChallenge, deviceChallenge) ||
                other.deviceChallenge == deviceChallenge) &&
            (identical(other.appChallenge, appChallenge) ||
                other.appChallenge == appChallenge) &&
            (identical(other.appResponse, appResponse) ||
                other.appResponse == appResponse) &&
            (identical(other.deviceResponse, deviceResponse) ||
                other.deviceResponse == deviceResponse) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.isExpired, isExpired) ||
                other.isExpired == isExpired) &&
            (identical(other.deviceName, deviceName) ||
                other.deviceName == deviceName) &&
            (identical(other.deviceMacAddress, deviceMacAddress) ||
                other.deviceMacAddress == deviceMacAddress));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      deviceId,
      sessionId,
      startTime,
      lastActivityTime,
      deviceIdBytes,
      deviceChallenge,
      appChallenge,
      appResponse,
      deviceResponse,
      isActive,
      isExpired,
      deviceName,
      deviceMacAddress);

  /// Create a copy of AuthenticationSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthenticationSessionModelImplCopyWith<_$AuthenticationSessionModelImpl>
      get copyWith => __$$AuthenticationSessionModelImplCopyWithImpl<
          _$AuthenticationSessionModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AuthenticationSessionModelImplToJson(
      this,
    );
  }
}

abstract class _AuthenticationSessionModel
    implements AuthenticationSessionModel {
  const factory _AuthenticationSessionModel(
      {required final String deviceId,
      required final String sessionId,
      required final String startTime,
      final String? lastActivityTime,
      required final String deviceIdBytes,
      final String? deviceChallenge,
      final String? appChallenge,
      final String? appResponse,
      final String? deviceResponse,
      final bool isActive,
      final bool isExpired,
      final String? deviceName,
      final String? deviceMacAddress}) = _$AuthenticationSessionModelImpl;

  factory _AuthenticationSessionModel.fromJson(Map<String, dynamic> json) =
      _$AuthenticationSessionModelImpl.fromJson;

  @override
  String get deviceId;
  @override
  String get sessionId;
  @override
  String get startTime;
  @override
  String? get lastActivityTime;
  @override
  String get deviceIdBytes; // Base64 encoded
  @override
  String? get deviceChallenge; // Base64 encoded
  @override
  String? get appChallenge; // Base64 encoded
  @override
  String? get appResponse; // Base64 encoded
  @override
  String? get deviceResponse; // Base64 encoded
  @override
  bool get isActive;
  @override
  bool get isExpired;
  @override
  String? get deviceName;
  @override
  String? get deviceMacAddress;

  /// Create a copy of AuthenticationSessionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthenticationSessionModelImplCopyWith<_$AuthenticationSessionModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
