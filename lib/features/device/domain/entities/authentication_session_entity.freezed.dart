// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authentication_session_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AuthenticationSessionEntity {
  String get deviceId => throw _privateConstructorUsedError;
  String get sessionId => throw _privateConstructorUsedError;
  DateTime get startTime => throw _privateConstructorUsedError;
  DateTime? get lastActivityTime => throw _privateConstructorUsedError;
  Uint8List get deviceIdBytes => throw _privateConstructorUsedError;
  Uint8List? get deviceChallenge => throw _privateConstructorUsedError;
  Uint8List? get appChallenge => throw _privateConstructorUsedError;
  Uint8List? get appResponse => throw _privateConstructorUsedError;
  Uint8List? get deviceResponse => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  bool get isExpired => throw _privateConstructorUsedError;
  String? get deviceName => throw _privateConstructorUsedError;
  String? get deviceMacAddress => throw _privateConstructorUsedError;

  /// Create a copy of AuthenticationSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthenticationSessionEntityCopyWith<AuthenticationSessionEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthenticationSessionEntityCopyWith<$Res> {
  factory $AuthenticationSessionEntityCopyWith(
          AuthenticationSessionEntity value,
          $Res Function(AuthenticationSessionEntity) then) =
      _$AuthenticationSessionEntityCopyWithImpl<$Res,
          AuthenticationSessionEntity>;
  @useResult
  $Res call(
      {String deviceId,
      String sessionId,
      DateTime startTime,
      DateTime? lastActivityTime,
      Uint8List deviceIdBytes,
      Uint8List? deviceChallenge,
      Uint8List? appChallenge,
      Uint8List? appResponse,
      Uint8List? deviceResponse,
      bool isActive,
      bool isExpired,
      String? deviceName,
      String? deviceMacAddress});
}

/// @nodoc
class _$AuthenticationSessionEntityCopyWithImpl<$Res,
        $Val extends AuthenticationSessionEntity>
    implements $AuthenticationSessionEntityCopyWith<$Res> {
  _$AuthenticationSessionEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthenticationSessionEntity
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
              as DateTime,
      lastActivityTime: freezed == lastActivityTime
          ? _value.lastActivityTime
          : lastActivityTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      deviceIdBytes: null == deviceIdBytes
          ? _value.deviceIdBytes
          : deviceIdBytes // ignore: cast_nullable_to_non_nullable
              as Uint8List,
      deviceChallenge: freezed == deviceChallenge
          ? _value.deviceChallenge
          : deviceChallenge // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      appChallenge: freezed == appChallenge
          ? _value.appChallenge
          : appChallenge // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      appResponse: freezed == appResponse
          ? _value.appResponse
          : appResponse // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      deviceResponse: freezed == deviceResponse
          ? _value.deviceResponse
          : deviceResponse // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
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
abstract class _$$AuthenticationSessionEntityImplCopyWith<$Res>
    implements $AuthenticationSessionEntityCopyWith<$Res> {
  factory _$$AuthenticationSessionEntityImplCopyWith(
          _$AuthenticationSessionEntityImpl value,
          $Res Function(_$AuthenticationSessionEntityImpl) then) =
      __$$AuthenticationSessionEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String deviceId,
      String sessionId,
      DateTime startTime,
      DateTime? lastActivityTime,
      Uint8List deviceIdBytes,
      Uint8List? deviceChallenge,
      Uint8List? appChallenge,
      Uint8List? appResponse,
      Uint8List? deviceResponse,
      bool isActive,
      bool isExpired,
      String? deviceName,
      String? deviceMacAddress});
}

/// @nodoc
class __$$AuthenticationSessionEntityImplCopyWithImpl<$Res>
    extends _$AuthenticationSessionEntityCopyWithImpl<$Res,
        _$AuthenticationSessionEntityImpl>
    implements _$$AuthenticationSessionEntityImplCopyWith<$Res> {
  __$$AuthenticationSessionEntityImplCopyWithImpl(
      _$AuthenticationSessionEntityImpl _value,
      $Res Function(_$AuthenticationSessionEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthenticationSessionEntity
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
    return _then(_$AuthenticationSessionEntityImpl(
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
              as DateTime,
      lastActivityTime: freezed == lastActivityTime
          ? _value.lastActivityTime
          : lastActivityTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      deviceIdBytes: null == deviceIdBytes
          ? _value.deviceIdBytes
          : deviceIdBytes // ignore: cast_nullable_to_non_nullable
              as Uint8List,
      deviceChallenge: freezed == deviceChallenge
          ? _value.deviceChallenge
          : deviceChallenge // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      appChallenge: freezed == appChallenge
          ? _value.appChallenge
          : appChallenge // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      appResponse: freezed == appResponse
          ? _value.appResponse
          : appResponse // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      deviceResponse: freezed == deviceResponse
          ? _value.deviceResponse
          : deviceResponse // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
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

class _$AuthenticationSessionEntityImpl
    implements _AuthenticationSessionEntity {
  const _$AuthenticationSessionEntityImpl(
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

  @override
  final String deviceId;
  @override
  final String sessionId;
  @override
  final DateTime startTime;
  @override
  final DateTime? lastActivityTime;
  @override
  final Uint8List deviceIdBytes;
  @override
  final Uint8List? deviceChallenge;
  @override
  final Uint8List? appChallenge;
  @override
  final Uint8List? appResponse;
  @override
  final Uint8List? deviceResponse;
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
    return 'AuthenticationSessionEntity(deviceId: $deviceId, sessionId: $sessionId, startTime: $startTime, lastActivityTime: $lastActivityTime, deviceIdBytes: $deviceIdBytes, deviceChallenge: $deviceChallenge, appChallenge: $appChallenge, appResponse: $appResponse, deviceResponse: $deviceResponse, isActive: $isActive, isExpired: $isExpired, deviceName: $deviceName, deviceMacAddress: $deviceMacAddress)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthenticationSessionEntityImpl &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.lastActivityTime, lastActivityTime) ||
                other.lastActivityTime == lastActivityTime) &&
            const DeepCollectionEquality()
                .equals(other.deviceIdBytes, deviceIdBytes) &&
            const DeepCollectionEquality()
                .equals(other.deviceChallenge, deviceChallenge) &&
            const DeepCollectionEquality()
                .equals(other.appChallenge, appChallenge) &&
            const DeepCollectionEquality()
                .equals(other.appResponse, appResponse) &&
            const DeepCollectionEquality()
                .equals(other.deviceResponse, deviceResponse) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.isExpired, isExpired) ||
                other.isExpired == isExpired) &&
            (identical(other.deviceName, deviceName) ||
                other.deviceName == deviceName) &&
            (identical(other.deviceMacAddress, deviceMacAddress) ||
                other.deviceMacAddress == deviceMacAddress));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      deviceId,
      sessionId,
      startTime,
      lastActivityTime,
      const DeepCollectionEquality().hash(deviceIdBytes),
      const DeepCollectionEquality().hash(deviceChallenge),
      const DeepCollectionEquality().hash(appChallenge),
      const DeepCollectionEquality().hash(appResponse),
      const DeepCollectionEquality().hash(deviceResponse),
      isActive,
      isExpired,
      deviceName,
      deviceMacAddress);

  /// Create a copy of AuthenticationSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthenticationSessionEntityImplCopyWith<_$AuthenticationSessionEntityImpl>
      get copyWith => __$$AuthenticationSessionEntityImplCopyWithImpl<
          _$AuthenticationSessionEntityImpl>(this, _$identity);
}

abstract class _AuthenticationSessionEntity
    implements AuthenticationSessionEntity {
  const factory _AuthenticationSessionEntity(
      {required final String deviceId,
      required final String sessionId,
      required final DateTime startTime,
      final DateTime? lastActivityTime,
      required final Uint8List deviceIdBytes,
      final Uint8List? deviceChallenge,
      final Uint8List? appChallenge,
      final Uint8List? appResponse,
      final Uint8List? deviceResponse,
      final bool isActive,
      final bool isExpired,
      final String? deviceName,
      final String? deviceMacAddress}) = _$AuthenticationSessionEntityImpl;

  @override
  String get deviceId;
  @override
  String get sessionId;
  @override
  DateTime get startTime;
  @override
  DateTime? get lastActivityTime;
  @override
  Uint8List get deviceIdBytes;
  @override
  Uint8List? get deviceChallenge;
  @override
  Uint8List? get appChallenge;
  @override
  Uint8List? get appResponse;
  @override
  Uint8List? get deviceResponse;
  @override
  bool get isActive;
  @override
  bool get isExpired;
  @override
  String? get deviceName;
  @override
  String? get deviceMacAddress;

  /// Create a copy of AuthenticationSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthenticationSessionEntityImplCopyWith<_$AuthenticationSessionEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
