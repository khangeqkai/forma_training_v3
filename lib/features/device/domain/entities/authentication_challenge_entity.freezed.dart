// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authentication_challenge_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AuthenticationChallengeEntity {
  String get deviceId => throw _privateConstructorUsedError;
  ChallengeType get type => throw _privateConstructorUsedError;
  Uint8List get challenge => throw _privateConstructorUsedError;
  DateTime get timestamp => throw _privateConstructorUsedError;
  Uint8List? get response => throw _privateConstructorUsedError;
  Uint8List? get deviceIdBytes => throw _privateConstructorUsedError;
  bool get isValid => throw _privateConstructorUsedError;
  bool get isProcessed => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  /// Create a copy of AuthenticationChallengeEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthenticationChallengeEntityCopyWith<AuthenticationChallengeEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthenticationChallengeEntityCopyWith<$Res> {
  factory $AuthenticationChallengeEntityCopyWith(
          AuthenticationChallengeEntity value,
          $Res Function(AuthenticationChallengeEntity) then) =
      _$AuthenticationChallengeEntityCopyWithImpl<$Res,
          AuthenticationChallengeEntity>;
  @useResult
  $Res call(
      {String deviceId,
      ChallengeType type,
      Uint8List challenge,
      DateTime timestamp,
      Uint8List? response,
      Uint8List? deviceIdBytes,
      bool isValid,
      bool isProcessed,
      String? error});
}

/// @nodoc
class _$AuthenticationChallengeEntityCopyWithImpl<$Res,
        $Val extends AuthenticationChallengeEntity>
    implements $AuthenticationChallengeEntityCopyWith<$Res> {
  _$AuthenticationChallengeEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthenticationChallengeEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? type = null,
    Object? challenge = null,
    Object? timestamp = null,
    Object? response = freezed,
    Object? deviceIdBytes = freezed,
    Object? isValid = null,
    Object? isProcessed = null,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as ChallengeType,
      challenge: null == challenge
          ? _value.challenge
          : challenge // ignore: cast_nullable_to_non_nullable
              as Uint8List,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      response: freezed == response
          ? _value.response
          : response // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      deviceIdBytes: freezed == deviceIdBytes
          ? _value.deviceIdBytes
          : deviceIdBytes // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      isValid: null == isValid
          ? _value.isValid
          : isValid // ignore: cast_nullable_to_non_nullable
              as bool,
      isProcessed: null == isProcessed
          ? _value.isProcessed
          : isProcessed // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AuthenticationChallengeEntityImplCopyWith<$Res>
    implements $AuthenticationChallengeEntityCopyWith<$Res> {
  factory _$$AuthenticationChallengeEntityImplCopyWith(
          _$AuthenticationChallengeEntityImpl value,
          $Res Function(_$AuthenticationChallengeEntityImpl) then) =
      __$$AuthenticationChallengeEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String deviceId,
      ChallengeType type,
      Uint8List challenge,
      DateTime timestamp,
      Uint8List? response,
      Uint8List? deviceIdBytes,
      bool isValid,
      bool isProcessed,
      String? error});
}

/// @nodoc
class __$$AuthenticationChallengeEntityImplCopyWithImpl<$Res>
    extends _$AuthenticationChallengeEntityCopyWithImpl<$Res,
        _$AuthenticationChallengeEntityImpl>
    implements _$$AuthenticationChallengeEntityImplCopyWith<$Res> {
  __$$AuthenticationChallengeEntityImplCopyWithImpl(
      _$AuthenticationChallengeEntityImpl _value,
      $Res Function(_$AuthenticationChallengeEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthenticationChallengeEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? type = null,
    Object? challenge = null,
    Object? timestamp = null,
    Object? response = freezed,
    Object? deviceIdBytes = freezed,
    Object? isValid = null,
    Object? isProcessed = null,
    Object? error = freezed,
  }) {
    return _then(_$AuthenticationChallengeEntityImpl(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as ChallengeType,
      challenge: null == challenge
          ? _value.challenge
          : challenge // ignore: cast_nullable_to_non_nullable
              as Uint8List,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      response: freezed == response
          ? _value.response
          : response // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      deviceIdBytes: freezed == deviceIdBytes
          ? _value.deviceIdBytes
          : deviceIdBytes // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      isValid: null == isValid
          ? _value.isValid
          : isValid // ignore: cast_nullable_to_non_nullable
              as bool,
      isProcessed: null == isProcessed
          ? _value.isProcessed
          : isProcessed // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$AuthenticationChallengeEntityImpl
    implements _AuthenticationChallengeEntity {
  const _$AuthenticationChallengeEntityImpl(
      {required this.deviceId,
      required this.type,
      required this.challenge,
      required this.timestamp,
      this.response,
      this.deviceIdBytes,
      this.isValid = false,
      this.isProcessed = false,
      this.error});

  @override
  final String deviceId;
  @override
  final ChallengeType type;
  @override
  final Uint8List challenge;
  @override
  final DateTime timestamp;
  @override
  final Uint8List? response;
  @override
  final Uint8List? deviceIdBytes;
  @override
  @JsonKey()
  final bool isValid;
  @override
  @JsonKey()
  final bool isProcessed;
  @override
  final String? error;

  @override
  String toString() {
    return 'AuthenticationChallengeEntity(deviceId: $deviceId, type: $type, challenge: $challenge, timestamp: $timestamp, response: $response, deviceIdBytes: $deviceIdBytes, isValid: $isValid, isProcessed: $isProcessed, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthenticationChallengeEntityImpl &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other.challenge, challenge) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            const DeepCollectionEquality().equals(other.response, response) &&
            const DeepCollectionEquality()
                .equals(other.deviceIdBytes, deviceIdBytes) &&
            (identical(other.isValid, isValid) || other.isValid == isValid) &&
            (identical(other.isProcessed, isProcessed) ||
                other.isProcessed == isProcessed) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      deviceId,
      type,
      const DeepCollectionEquality().hash(challenge),
      timestamp,
      const DeepCollectionEquality().hash(response),
      const DeepCollectionEquality().hash(deviceIdBytes),
      isValid,
      isProcessed,
      error);

  /// Create a copy of AuthenticationChallengeEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthenticationChallengeEntityImplCopyWith<
          _$AuthenticationChallengeEntityImpl>
      get copyWith => __$$AuthenticationChallengeEntityImplCopyWithImpl<
          _$AuthenticationChallengeEntityImpl>(this, _$identity);
}

abstract class _AuthenticationChallengeEntity
    implements AuthenticationChallengeEntity {
  const factory _AuthenticationChallengeEntity(
      {required final String deviceId,
      required final ChallengeType type,
      required final Uint8List challenge,
      required final DateTime timestamp,
      final Uint8List? response,
      final Uint8List? deviceIdBytes,
      final bool isValid,
      final bool isProcessed,
      final String? error}) = _$AuthenticationChallengeEntityImpl;

  @override
  String get deviceId;
  @override
  ChallengeType get type;
  @override
  Uint8List get challenge;
  @override
  DateTime get timestamp;
  @override
  Uint8List? get response;
  @override
  Uint8List? get deviceIdBytes;
  @override
  bool get isValid;
  @override
  bool get isProcessed;
  @override
  String? get error;

  /// Create a copy of AuthenticationChallengeEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthenticationChallengeEntityImplCopyWith<
          _$AuthenticationChallengeEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
