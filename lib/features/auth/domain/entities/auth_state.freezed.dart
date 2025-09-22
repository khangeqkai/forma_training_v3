// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AuthState {
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isAuthenticated => throw _privateConstructorUsedError;
  AuthStep get currentStep => throw _privateConstructorUsedError;
  UserEntity? get user => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  int get otpCountdown => throw _privateConstructorUsedError;
  bool get canResendOtp => throw _privateConstructorUsedError;
  int get failedOtpAttempts => throw _privateConstructorUsedError;
  int get failedEmailAttempts => throw _privateConstructorUsedError;
  DateTime? get lastFailedAttemptTime => throw _privateConstructorUsedError;
  DateTime? get rateLimitUntil => throw _privateConstructorUsedError;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthStateCopyWith<AuthState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthStateCopyWith<$Res> {
  factory $AuthStateCopyWith(AuthState value, $Res Function(AuthState) then) =
      _$AuthStateCopyWithImpl<$Res, AuthState>;
  @useResult
  $Res call(
      {bool isLoading,
      bool isAuthenticated,
      AuthStep currentStep,
      UserEntity? user,
      String? email,
      String? error,
      int otpCountdown,
      bool canResendOtp,
      int failedOtpAttempts,
      int failedEmailAttempts,
      DateTime? lastFailedAttemptTime,
      DateTime? rateLimitUntil});

  $UserEntityCopyWith<$Res>? get user;
}

/// @nodoc
class _$AuthStateCopyWithImpl<$Res, $Val extends AuthState>
    implements $AuthStateCopyWith<$Res> {
  _$AuthStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isAuthenticated = null,
    Object? currentStep = null,
    Object? user = freezed,
    Object? email = freezed,
    Object? error = freezed,
    Object? otpCountdown = null,
    Object? canResendOtp = null,
    Object? failedOtpAttempts = null,
    Object? failedEmailAttempts = null,
    Object? lastFailedAttemptTime = freezed,
    Object? rateLimitUntil = freezed,
  }) {
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isAuthenticated: null == isAuthenticated
          ? _value.isAuthenticated
          : isAuthenticated // ignore: cast_nullable_to_non_nullable
              as bool,
      currentStep: null == currentStep
          ? _value.currentStep
          : currentStep // ignore: cast_nullable_to_non_nullable
              as AuthStep,
      user: freezed == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserEntity?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      otpCountdown: null == otpCountdown
          ? _value.otpCountdown
          : otpCountdown // ignore: cast_nullable_to_non_nullable
              as int,
      canResendOtp: null == canResendOtp
          ? _value.canResendOtp
          : canResendOtp // ignore: cast_nullable_to_non_nullable
              as bool,
      failedOtpAttempts: null == failedOtpAttempts
          ? _value.failedOtpAttempts
          : failedOtpAttempts // ignore: cast_nullable_to_non_nullable
              as int,
      failedEmailAttempts: null == failedEmailAttempts
          ? _value.failedEmailAttempts
          : failedEmailAttempts // ignore: cast_nullable_to_non_nullable
              as int,
      lastFailedAttemptTime: freezed == lastFailedAttemptTime
          ? _value.lastFailedAttemptTime
          : lastFailedAttemptTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      rateLimitUntil: freezed == rateLimitUntil
          ? _value.rateLimitUntil
          : rateLimitUntil // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserEntityCopyWith<$Res>? get user {
    if (_value.user == null) {
      return null;
    }

    return $UserEntityCopyWith<$Res>(_value.user!, (value) {
      return _then(_value.copyWith(user: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$AuthStateImplCopyWith<$Res>
    implements $AuthStateCopyWith<$Res> {
  factory _$$AuthStateImplCopyWith(
          _$AuthStateImpl value, $Res Function(_$AuthStateImpl) then) =
      __$$AuthStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isAuthenticated,
      AuthStep currentStep,
      UserEntity? user,
      String? email,
      String? error,
      int otpCountdown,
      bool canResendOtp,
      int failedOtpAttempts,
      int failedEmailAttempts,
      DateTime? lastFailedAttemptTime,
      DateTime? rateLimitUntil});

  @override
  $UserEntityCopyWith<$Res>? get user;
}

/// @nodoc
class __$$AuthStateImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$AuthStateImpl>
    implements _$$AuthStateImplCopyWith<$Res> {
  __$$AuthStateImplCopyWithImpl(
      _$AuthStateImpl _value, $Res Function(_$AuthStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isAuthenticated = null,
    Object? currentStep = null,
    Object? user = freezed,
    Object? email = freezed,
    Object? error = freezed,
    Object? otpCountdown = null,
    Object? canResendOtp = null,
    Object? failedOtpAttempts = null,
    Object? failedEmailAttempts = null,
    Object? lastFailedAttemptTime = freezed,
    Object? rateLimitUntil = freezed,
  }) {
    return _then(_$AuthStateImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isAuthenticated: null == isAuthenticated
          ? _value.isAuthenticated
          : isAuthenticated // ignore: cast_nullable_to_non_nullable
              as bool,
      currentStep: null == currentStep
          ? _value.currentStep
          : currentStep // ignore: cast_nullable_to_non_nullable
              as AuthStep,
      user: freezed == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserEntity?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      otpCountdown: null == otpCountdown
          ? _value.otpCountdown
          : otpCountdown // ignore: cast_nullable_to_non_nullable
              as int,
      canResendOtp: null == canResendOtp
          ? _value.canResendOtp
          : canResendOtp // ignore: cast_nullable_to_non_nullable
              as bool,
      failedOtpAttempts: null == failedOtpAttempts
          ? _value.failedOtpAttempts
          : failedOtpAttempts // ignore: cast_nullable_to_non_nullable
              as int,
      failedEmailAttempts: null == failedEmailAttempts
          ? _value.failedEmailAttempts
          : failedEmailAttempts // ignore: cast_nullable_to_non_nullable
              as int,
      lastFailedAttemptTime: freezed == lastFailedAttemptTime
          ? _value.lastFailedAttemptTime
          : lastFailedAttemptTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      rateLimitUntil: freezed == rateLimitUntil
          ? _value.rateLimitUntil
          : rateLimitUntil // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$AuthStateImpl implements _AuthState {
  const _$AuthStateImpl(
      {this.isLoading = false,
      this.isAuthenticated = false,
      this.currentStep = AuthStep.emailInput,
      this.user,
      this.email,
      this.error,
      this.otpCountdown = 60,
      this.canResendOtp = false,
      this.failedOtpAttempts = 0,
      this.failedEmailAttempts = 0,
      this.lastFailedAttemptTime,
      this.rateLimitUntil});

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isAuthenticated;
  @override
  @JsonKey()
  final AuthStep currentStep;
  @override
  final UserEntity? user;
  @override
  final String? email;
  @override
  final String? error;
  @override
  @JsonKey()
  final int otpCountdown;
  @override
  @JsonKey()
  final bool canResendOtp;
  @override
  @JsonKey()
  final int failedOtpAttempts;
  @override
  @JsonKey()
  final int failedEmailAttempts;
  @override
  final DateTime? lastFailedAttemptTime;
  @override
  final DateTime? rateLimitUntil;

  @override
  String toString() {
    return 'AuthState(isLoading: $isLoading, isAuthenticated: $isAuthenticated, currentStep: $currentStep, user: $user, email: $email, error: $error, otpCountdown: $otpCountdown, canResendOtp: $canResendOtp, failedOtpAttempts: $failedOtpAttempts, failedEmailAttempts: $failedEmailAttempts, lastFailedAttemptTime: $lastFailedAttemptTime, rateLimitUntil: $rateLimitUntil)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isAuthenticated, isAuthenticated) ||
                other.isAuthenticated == isAuthenticated) &&
            (identical(other.currentStep, currentStep) ||
                other.currentStep == currentStep) &&
            (identical(other.user, user) || other.user == user) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.otpCountdown, otpCountdown) ||
                other.otpCountdown == otpCountdown) &&
            (identical(other.canResendOtp, canResendOtp) ||
                other.canResendOtp == canResendOtp) &&
            (identical(other.failedOtpAttempts, failedOtpAttempts) ||
                other.failedOtpAttempts == failedOtpAttempts) &&
            (identical(other.failedEmailAttempts, failedEmailAttempts) ||
                other.failedEmailAttempts == failedEmailAttempts) &&
            (identical(other.lastFailedAttemptTime, lastFailedAttemptTime) ||
                other.lastFailedAttemptTime == lastFailedAttemptTime) &&
            (identical(other.rateLimitUntil, rateLimitUntil) ||
                other.rateLimitUntil == rateLimitUntil));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isAuthenticated,
      currentStep,
      user,
      email,
      error,
      otpCountdown,
      canResendOtp,
      failedOtpAttempts,
      failedEmailAttempts,
      lastFailedAttemptTime,
      rateLimitUntil);

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthStateImplCopyWith<_$AuthStateImpl> get copyWith =>
      __$$AuthStateImplCopyWithImpl<_$AuthStateImpl>(this, _$identity);
}

abstract class _AuthState implements AuthState {
  const factory _AuthState(
      {final bool isLoading,
      final bool isAuthenticated,
      final AuthStep currentStep,
      final UserEntity? user,
      final String? email,
      final String? error,
      final int otpCountdown,
      final bool canResendOtp,
      final int failedOtpAttempts,
      final int failedEmailAttempts,
      final DateTime? lastFailedAttemptTime,
      final DateTime? rateLimitUntil}) = _$AuthStateImpl;

  @override
  bool get isLoading;
  @override
  bool get isAuthenticated;
  @override
  AuthStep get currentStep;
  @override
  UserEntity? get user;
  @override
  String? get email;
  @override
  String? get error;
  @override
  int get otpCountdown;
  @override
  bool get canResendOtp;
  @override
  int get failedOtpAttempts;
  @override
  int get failedEmailAttempts;
  @override
  DateTime? get lastFailedAttemptTime;
  @override
  DateTime? get rateLimitUntil;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthStateImplCopyWith<_$AuthStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
