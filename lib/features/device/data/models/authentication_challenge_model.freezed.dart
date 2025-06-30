// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authentication_challenge_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AuthenticationChallengeModel _$AuthenticationChallengeModelFromJson(
    Map<String, dynamic> json) {
  return _AuthenticationChallengeModel.fromJson(json);
}

/// @nodoc
mixin _$AuthenticationChallengeModel {
  String get deviceId => throw _privateConstructorUsedError;
  String get type =>
      throw _privateConstructorUsedError; // 'deviceToApp' or 'appToDevice'
  String get challenge => throw _privateConstructorUsedError; // Base64 encoded
  String get timestamp => throw _privateConstructorUsedError;
  String? get response => throw _privateConstructorUsedError; // Base64 encoded
  String? get deviceIdBytes =>
      throw _privateConstructorUsedError; // Base64 encoded
  bool get isValid => throw _privateConstructorUsedError;
  bool get isProcessed => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  /// Serializes this AuthenticationChallengeModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AuthenticationChallengeModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthenticationChallengeModelCopyWith<AuthenticationChallengeModel>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthenticationChallengeModelCopyWith<$Res> {
  factory $AuthenticationChallengeModelCopyWith(
          AuthenticationChallengeModel value,
          $Res Function(AuthenticationChallengeModel) then) =
      _$AuthenticationChallengeModelCopyWithImpl<$Res,
          AuthenticationChallengeModel>;
  @useResult
  $Res call(
      {String deviceId,
      String type,
      String challenge,
      String timestamp,
      String? response,
      String? deviceIdBytes,
      bool isValid,
      bool isProcessed,
      String? error});
}

/// @nodoc
class _$AuthenticationChallengeModelCopyWithImpl<$Res,
        $Val extends AuthenticationChallengeModel>
    implements $AuthenticationChallengeModelCopyWith<$Res> {
  _$AuthenticationChallengeModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthenticationChallengeModel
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
              as String,
      challenge: null == challenge
          ? _value.challenge
          : challenge // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as String,
      response: freezed == response
          ? _value.response
          : response // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceIdBytes: freezed == deviceIdBytes
          ? _value.deviceIdBytes
          : deviceIdBytes // ignore: cast_nullable_to_non_nullable
              as String?,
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
abstract class _$$AuthenticationChallengeModelImplCopyWith<$Res>
    implements $AuthenticationChallengeModelCopyWith<$Res> {
  factory _$$AuthenticationChallengeModelImplCopyWith(
          _$AuthenticationChallengeModelImpl value,
          $Res Function(_$AuthenticationChallengeModelImpl) then) =
      __$$AuthenticationChallengeModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String deviceId,
      String type,
      String challenge,
      String timestamp,
      String? response,
      String? deviceIdBytes,
      bool isValid,
      bool isProcessed,
      String? error});
}

/// @nodoc
class __$$AuthenticationChallengeModelImplCopyWithImpl<$Res>
    extends _$AuthenticationChallengeModelCopyWithImpl<$Res,
        _$AuthenticationChallengeModelImpl>
    implements _$$AuthenticationChallengeModelImplCopyWith<$Res> {
  __$$AuthenticationChallengeModelImplCopyWithImpl(
      _$AuthenticationChallengeModelImpl _value,
      $Res Function(_$AuthenticationChallengeModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthenticationChallengeModel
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
    return _then(_$AuthenticationChallengeModelImpl(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      challenge: null == challenge
          ? _value.challenge
          : challenge // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as String,
      response: freezed == response
          ? _value.response
          : response // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceIdBytes: freezed == deviceIdBytes
          ? _value.deviceIdBytes
          : deviceIdBytes // ignore: cast_nullable_to_non_nullable
              as String?,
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
@JsonSerializable()
class _$AuthenticationChallengeModelImpl
    implements _AuthenticationChallengeModel {
  const _$AuthenticationChallengeModelImpl(
      {required this.deviceId,
      required this.type,
      required this.challenge,
      required this.timestamp,
      this.response,
      this.deviceIdBytes,
      this.isValid = false,
      this.isProcessed = false,
      this.error});

  factory _$AuthenticationChallengeModelImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$AuthenticationChallengeModelImplFromJson(json);

  @override
  final String deviceId;
  @override
  final String type;
// 'deviceToApp' or 'appToDevice'
  @override
  final String challenge;
// Base64 encoded
  @override
  final String timestamp;
  @override
  final String? response;
// Base64 encoded
  @override
  final String? deviceIdBytes;
// Base64 encoded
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
    return 'AuthenticationChallengeModel(deviceId: $deviceId, type: $type, challenge: $challenge, timestamp: $timestamp, response: $response, deviceIdBytes: $deviceIdBytes, isValid: $isValid, isProcessed: $isProcessed, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthenticationChallengeModelImpl &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.challenge, challenge) ||
                other.challenge == challenge) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.response, response) ||
                other.response == response) &&
            (identical(other.deviceIdBytes, deviceIdBytes) ||
                other.deviceIdBytes == deviceIdBytes) &&
            (identical(other.isValid, isValid) || other.isValid == isValid) &&
            (identical(other.isProcessed, isProcessed) ||
                other.isProcessed == isProcessed) &&
            (identical(other.error, error) || other.error == error));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, deviceId, type, challenge,
      timestamp, response, deviceIdBytes, isValid, isProcessed, error);

  /// Create a copy of AuthenticationChallengeModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthenticationChallengeModelImplCopyWith<
          _$AuthenticationChallengeModelImpl>
      get copyWith => __$$AuthenticationChallengeModelImplCopyWithImpl<
          _$AuthenticationChallengeModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AuthenticationChallengeModelImplToJson(
      this,
    );
  }
}

abstract class _AuthenticationChallengeModel
    implements AuthenticationChallengeModel {
  const factory _AuthenticationChallengeModel(
      {required final String deviceId,
      required final String type,
      required final String challenge,
      required final String timestamp,
      final String? response,
      final String? deviceIdBytes,
      final bool isValid,
      final bool isProcessed,
      final String? error}) = _$AuthenticationChallengeModelImpl;

  factory _AuthenticationChallengeModel.fromJson(Map<String, dynamic> json) =
      _$AuthenticationChallengeModelImpl.fromJson;

  @override
  String get deviceId;
  @override
  String get type; // 'deviceToApp' or 'appToDevice'
  @override
  String get challenge; // Base64 encoded
  @override
  String get timestamp;
  @override
  String? get response; // Base64 encoded
  @override
  String? get deviceIdBytes; // Base64 encoded
  @override
  bool get isValid;
  @override
  bool get isProcessed;
  @override
  String? get error;

  /// Create a copy of AuthenticationChallengeModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthenticationChallengeModelImplCopyWith<
          _$AuthenticationChallengeModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
