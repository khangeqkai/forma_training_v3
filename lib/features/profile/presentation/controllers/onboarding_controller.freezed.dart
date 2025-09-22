// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$OnboardingState {
  String get fullName => throw _privateConstructorUsedError;
  String get username => throw _privateConstructorUsedError;
  DateTime? get birthDate => throw _privateConstructorUsedError;
  Gender? get gender => throw _privateConstructorUsedError;
  double? get height => throw _privateConstructorUsedError;
  double? get weight => throw _privateConstructorUsedError;
  String? get boulderingScale => throw _privateConstructorUsedError;
  String? get boulderingGrade => throw _privateConstructorUsedError;
  String? get sportClimbingScale => throw _privateConstructorUsedError;
  String? get sportClimbingGrade => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  bool get isMetric => throw _privateConstructorUsedError;
  Map<ClimbingType, Map<String, List<String>>>? get climbingGrades =>
      throw _privateConstructorUsedError;
  bool get isFormValid => throw _privateConstructorUsedError;
  bool get isCheckingUsername => throw _privateConstructorUsedError;
  bool get isUsernameAvailable => throw _privateConstructorUsedError;
  String? get usernameError => throw _privateConstructorUsedError;

  /// Create a copy of OnboardingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OnboardingStateCopyWith<OnboardingState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OnboardingStateCopyWith<$Res> {
  factory $OnboardingStateCopyWith(
          OnboardingState value, $Res Function(OnboardingState) then) =
      _$OnboardingStateCopyWithImpl<$Res, OnboardingState>;
  @useResult
  $Res call(
      {String fullName,
      String username,
      DateTime? birthDate,
      Gender? gender,
      double? height,
      double? weight,
      String? boulderingScale,
      String? boulderingGrade,
      String? sportClimbingScale,
      String? sportClimbingGrade,
      bool isLoading,
      String? error,
      bool isMetric,
      Map<ClimbingType, Map<String, List<String>>>? climbingGrades,
      bool isFormValid,
      bool isCheckingUsername,
      bool isUsernameAvailable,
      String? usernameError});

  $GenderCopyWith<$Res>? get gender;
}

/// @nodoc
class _$OnboardingStateCopyWithImpl<$Res, $Val extends OnboardingState>
    implements $OnboardingStateCopyWith<$Res> {
  _$OnboardingStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OnboardingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fullName = null,
    Object? username = null,
    Object? birthDate = freezed,
    Object? gender = freezed,
    Object? height = freezed,
    Object? weight = freezed,
    Object? boulderingScale = freezed,
    Object? boulderingGrade = freezed,
    Object? sportClimbingScale = freezed,
    Object? sportClimbingGrade = freezed,
    Object? isLoading = null,
    Object? error = freezed,
    Object? isMetric = null,
    Object? climbingGrades = freezed,
    Object? isFormValid = null,
    Object? isCheckingUsername = null,
    Object? isUsernameAvailable = null,
    Object? usernameError = freezed,
  }) {
    return _then(_value.copyWith(
      fullName: null == fullName
          ? _value.fullName
          : fullName // ignore: cast_nullable_to_non_nullable
              as String,
      username: null == username
          ? _value.username
          : username // ignore: cast_nullable_to_non_nullable
              as String,
      birthDate: freezed == birthDate
          ? _value.birthDate
          : birthDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      gender: freezed == gender
          ? _value.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as Gender?,
      height: freezed == height
          ? _value.height
          : height // ignore: cast_nullable_to_non_nullable
              as double?,
      weight: freezed == weight
          ? _value.weight
          : weight // ignore: cast_nullable_to_non_nullable
              as double?,
      boulderingScale: freezed == boulderingScale
          ? _value.boulderingScale
          : boulderingScale // ignore: cast_nullable_to_non_nullable
              as String?,
      boulderingGrade: freezed == boulderingGrade
          ? _value.boulderingGrade
          : boulderingGrade // ignore: cast_nullable_to_non_nullable
              as String?,
      sportClimbingScale: freezed == sportClimbingScale
          ? _value.sportClimbingScale
          : sportClimbingScale // ignore: cast_nullable_to_non_nullable
              as String?,
      sportClimbingGrade: freezed == sportClimbingGrade
          ? _value.sportClimbingGrade
          : sportClimbingGrade // ignore: cast_nullable_to_non_nullable
              as String?,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      isMetric: null == isMetric
          ? _value.isMetric
          : isMetric // ignore: cast_nullable_to_non_nullable
              as bool,
      climbingGrades: freezed == climbingGrades
          ? _value.climbingGrades
          : climbingGrades // ignore: cast_nullable_to_non_nullable
              as Map<ClimbingType, Map<String, List<String>>>?,
      isFormValid: null == isFormValid
          ? _value.isFormValid
          : isFormValid // ignore: cast_nullable_to_non_nullable
              as bool,
      isCheckingUsername: null == isCheckingUsername
          ? _value.isCheckingUsername
          : isCheckingUsername // ignore: cast_nullable_to_non_nullable
              as bool,
      isUsernameAvailable: null == isUsernameAvailable
          ? _value.isUsernameAvailable
          : isUsernameAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      usernameError: freezed == usernameError
          ? _value.usernameError
          : usernameError // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of OnboardingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GenderCopyWith<$Res>? get gender {
    if (_value.gender == null) {
      return null;
    }

    return $GenderCopyWith<$Res>(_value.gender!, (value) {
      return _then(_value.copyWith(gender: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$OnboardingStateImplCopyWith<$Res>
    implements $OnboardingStateCopyWith<$Res> {
  factory _$$OnboardingStateImplCopyWith(_$OnboardingStateImpl value,
          $Res Function(_$OnboardingStateImpl) then) =
      __$$OnboardingStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String fullName,
      String username,
      DateTime? birthDate,
      Gender? gender,
      double? height,
      double? weight,
      String? boulderingScale,
      String? boulderingGrade,
      String? sportClimbingScale,
      String? sportClimbingGrade,
      bool isLoading,
      String? error,
      bool isMetric,
      Map<ClimbingType, Map<String, List<String>>>? climbingGrades,
      bool isFormValid,
      bool isCheckingUsername,
      bool isUsernameAvailable,
      String? usernameError});

  @override
  $GenderCopyWith<$Res>? get gender;
}

/// @nodoc
class __$$OnboardingStateImplCopyWithImpl<$Res>
    extends _$OnboardingStateCopyWithImpl<$Res, _$OnboardingStateImpl>
    implements _$$OnboardingStateImplCopyWith<$Res> {
  __$$OnboardingStateImplCopyWithImpl(
      _$OnboardingStateImpl _value, $Res Function(_$OnboardingStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of OnboardingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fullName = null,
    Object? username = null,
    Object? birthDate = freezed,
    Object? gender = freezed,
    Object? height = freezed,
    Object? weight = freezed,
    Object? boulderingScale = freezed,
    Object? boulderingGrade = freezed,
    Object? sportClimbingScale = freezed,
    Object? sportClimbingGrade = freezed,
    Object? isLoading = null,
    Object? error = freezed,
    Object? isMetric = null,
    Object? climbingGrades = freezed,
    Object? isFormValid = null,
    Object? isCheckingUsername = null,
    Object? isUsernameAvailable = null,
    Object? usernameError = freezed,
  }) {
    return _then(_$OnboardingStateImpl(
      fullName: null == fullName
          ? _value.fullName
          : fullName // ignore: cast_nullable_to_non_nullable
              as String,
      username: null == username
          ? _value.username
          : username // ignore: cast_nullable_to_non_nullable
              as String,
      birthDate: freezed == birthDate
          ? _value.birthDate
          : birthDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      gender: freezed == gender
          ? _value.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as Gender?,
      height: freezed == height
          ? _value.height
          : height // ignore: cast_nullable_to_non_nullable
              as double?,
      weight: freezed == weight
          ? _value.weight
          : weight // ignore: cast_nullable_to_non_nullable
              as double?,
      boulderingScale: freezed == boulderingScale
          ? _value.boulderingScale
          : boulderingScale // ignore: cast_nullable_to_non_nullable
              as String?,
      boulderingGrade: freezed == boulderingGrade
          ? _value.boulderingGrade
          : boulderingGrade // ignore: cast_nullable_to_non_nullable
              as String?,
      sportClimbingScale: freezed == sportClimbingScale
          ? _value.sportClimbingScale
          : sportClimbingScale // ignore: cast_nullable_to_non_nullable
              as String?,
      sportClimbingGrade: freezed == sportClimbingGrade
          ? _value.sportClimbingGrade
          : sportClimbingGrade // ignore: cast_nullable_to_non_nullable
              as String?,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      isMetric: null == isMetric
          ? _value.isMetric
          : isMetric // ignore: cast_nullable_to_non_nullable
              as bool,
      climbingGrades: freezed == climbingGrades
          ? _value._climbingGrades
          : climbingGrades // ignore: cast_nullable_to_non_nullable
              as Map<ClimbingType, Map<String, List<String>>>?,
      isFormValid: null == isFormValid
          ? _value.isFormValid
          : isFormValid // ignore: cast_nullable_to_non_nullable
              as bool,
      isCheckingUsername: null == isCheckingUsername
          ? _value.isCheckingUsername
          : isCheckingUsername // ignore: cast_nullable_to_non_nullable
              as bool,
      isUsernameAvailable: null == isUsernameAvailable
          ? _value.isUsernameAvailable
          : isUsernameAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      usernameError: freezed == usernameError
          ? _value.usernameError
          : usernameError // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$OnboardingStateImpl extends _OnboardingState {
  const _$OnboardingStateImpl(
      {this.fullName = '',
      this.username = '',
      this.birthDate,
      this.gender,
      this.height,
      this.weight,
      this.boulderingScale,
      this.boulderingGrade,
      this.sportClimbingScale,
      this.sportClimbingGrade,
      this.isLoading = false,
      this.error,
      this.isMetric = true,
      final Map<ClimbingType, Map<String, List<String>>>? climbingGrades,
      this.isFormValid = false,
      this.isCheckingUsername = false,
      this.isUsernameAvailable = true,
      this.usernameError})
      : _climbingGrades = climbingGrades,
        super._();

  @override
  @JsonKey()
  final String fullName;
  @override
  @JsonKey()
  final String username;
  @override
  final DateTime? birthDate;
  @override
  final Gender? gender;
  @override
  final double? height;
  @override
  final double? weight;
  @override
  final String? boulderingScale;
  @override
  final String? boulderingGrade;
  @override
  final String? sportClimbingScale;
  @override
  final String? sportClimbingGrade;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  final String? error;
  @override
  @JsonKey()
  final bool isMetric;
  final Map<ClimbingType, Map<String, List<String>>>? _climbingGrades;
  @override
  Map<ClimbingType, Map<String, List<String>>>? get climbingGrades {
    final value = _climbingGrades;
    if (value == null) return null;
    if (_climbingGrades is EqualUnmodifiableMapView) return _climbingGrades;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  @JsonKey()
  final bool isFormValid;
  @override
  @JsonKey()
  final bool isCheckingUsername;
  @override
  @JsonKey()
  final bool isUsernameAvailable;
  @override
  final String? usernameError;

  @override
  String toString() {
    return 'OnboardingState(fullName: $fullName, username: $username, birthDate: $birthDate, gender: $gender, height: $height, weight: $weight, boulderingScale: $boulderingScale, boulderingGrade: $boulderingGrade, sportClimbingScale: $sportClimbingScale, sportClimbingGrade: $sportClimbingGrade, isLoading: $isLoading, error: $error, isMetric: $isMetric, climbingGrades: $climbingGrades, isFormValid: $isFormValid, isCheckingUsername: $isCheckingUsername, isUsernameAvailable: $isUsernameAvailable, usernameError: $usernameError)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OnboardingStateImpl &&
            (identical(other.fullName, fullName) ||
                other.fullName == fullName) &&
            (identical(other.username, username) ||
                other.username == username) &&
            (identical(other.birthDate, birthDate) ||
                other.birthDate == birthDate) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.height, height) || other.height == height) &&
            (identical(other.weight, weight) || other.weight == weight) &&
            (identical(other.boulderingScale, boulderingScale) ||
                other.boulderingScale == boulderingScale) &&
            (identical(other.boulderingGrade, boulderingGrade) ||
                other.boulderingGrade == boulderingGrade) &&
            (identical(other.sportClimbingScale, sportClimbingScale) ||
                other.sportClimbingScale == sportClimbingScale) &&
            (identical(other.sportClimbingGrade, sportClimbingGrade) ||
                other.sportClimbingGrade == sportClimbingGrade) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.isMetric, isMetric) ||
                other.isMetric == isMetric) &&
            const DeepCollectionEquality()
                .equals(other._climbingGrades, _climbingGrades) &&
            (identical(other.isFormValid, isFormValid) ||
                other.isFormValid == isFormValid) &&
            (identical(other.isCheckingUsername, isCheckingUsername) ||
                other.isCheckingUsername == isCheckingUsername) &&
            (identical(other.isUsernameAvailable, isUsernameAvailable) ||
                other.isUsernameAvailable == isUsernameAvailable) &&
            (identical(other.usernameError, usernameError) ||
                other.usernameError == usernameError));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      fullName,
      username,
      birthDate,
      gender,
      height,
      weight,
      boulderingScale,
      boulderingGrade,
      sportClimbingScale,
      sportClimbingGrade,
      isLoading,
      error,
      isMetric,
      const DeepCollectionEquality().hash(_climbingGrades),
      isFormValid,
      isCheckingUsername,
      isUsernameAvailable,
      usernameError);

  /// Create a copy of OnboardingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OnboardingStateImplCopyWith<_$OnboardingStateImpl> get copyWith =>
      __$$OnboardingStateImplCopyWithImpl<_$OnboardingStateImpl>(
          this, _$identity);
}

abstract class _OnboardingState extends OnboardingState {
  const factory _OnboardingState(
      {final String fullName,
      final String username,
      final DateTime? birthDate,
      final Gender? gender,
      final double? height,
      final double? weight,
      final String? boulderingScale,
      final String? boulderingGrade,
      final String? sportClimbingScale,
      final String? sportClimbingGrade,
      final bool isLoading,
      final String? error,
      final bool isMetric,
      final Map<ClimbingType, Map<String, List<String>>>? climbingGrades,
      final bool isFormValid,
      final bool isCheckingUsername,
      final bool isUsernameAvailable,
      final String? usernameError}) = _$OnboardingStateImpl;
  const _OnboardingState._() : super._();

  @override
  String get fullName;
  @override
  String get username;
  @override
  DateTime? get birthDate;
  @override
  Gender? get gender;
  @override
  double? get height;
  @override
  double? get weight;
  @override
  String? get boulderingScale;
  @override
  String? get boulderingGrade;
  @override
  String? get sportClimbingScale;
  @override
  String? get sportClimbingGrade;
  @override
  bool get isLoading;
  @override
  String? get error;
  @override
  bool get isMetric;
  @override
  Map<ClimbingType, Map<String, List<String>>>? get climbingGrades;
  @override
  bool get isFormValid;
  @override
  bool get isCheckingUsername;
  @override
  bool get isUsernameAvailable;
  @override
  String? get usernameError;

  /// Create a copy of OnboardingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OnboardingStateImplCopyWith<_$OnboardingStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
