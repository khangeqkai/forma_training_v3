// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_profile_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrainingProfileState {
  List<TrainingProfileEntity> get profiles =>
      throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;

  /// False until the first load has finished (with workouts or a
  /// [loadError]); the list shows loading, not "no workouts", before that.
  bool get hasLoaded => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;

  /// Why the list could not be loaded; the list shows it in place of
  /// "no workouts"
  String? get loadError => throw _privateConstructorUsedError;

  /// Stored workouts that could not be read and are not listed
  int get unreadableCount => throw _privateConstructorUsedError;

  /// Create a copy of TrainingProfileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingProfileStateCopyWith<TrainingProfileState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingProfileStateCopyWith<$Res> {
  factory $TrainingProfileStateCopyWith(TrainingProfileState value,
          $Res Function(TrainingProfileState) then) =
      _$TrainingProfileStateCopyWithImpl<$Res, TrainingProfileState>;
  @useResult
  $Res call(
      {List<TrainingProfileEntity> profiles,
      bool isLoading,
      bool hasLoaded,
      String? errorMessage,
      String? loadError,
      int unreadableCount});
}

/// @nodoc
class _$TrainingProfileStateCopyWithImpl<$Res,
        $Val extends TrainingProfileState>
    implements $TrainingProfileStateCopyWith<$Res> {
  _$TrainingProfileStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? profiles = null,
    Object? isLoading = null,
    Object? hasLoaded = null,
    Object? errorMessage = freezed,
    Object? loadError = freezed,
    Object? unreadableCount = null,
  }) {
    return _then(_value.copyWith(
      profiles: null == profiles
          ? _value.profiles
          : profiles // ignore: cast_nullable_to_non_nullable
              as List<TrainingProfileEntity>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      hasLoaded: null == hasLoaded
          ? _value.hasLoaded
          : hasLoaded // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      loadError: freezed == loadError
          ? _value.loadError
          : loadError // ignore: cast_nullable_to_non_nullable
              as String?,
      unreadableCount: null == unreadableCount
          ? _value.unreadableCount
          : unreadableCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingProfileStateImplCopyWith<$Res>
    implements $TrainingProfileStateCopyWith<$Res> {
  factory _$$TrainingProfileStateImplCopyWith(_$TrainingProfileStateImpl value,
          $Res Function(_$TrainingProfileStateImpl) then) =
      __$$TrainingProfileStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<TrainingProfileEntity> profiles,
      bool isLoading,
      bool hasLoaded,
      String? errorMessage,
      String? loadError,
      int unreadableCount});
}

/// @nodoc
class __$$TrainingProfileStateImplCopyWithImpl<$Res>
    extends _$TrainingProfileStateCopyWithImpl<$Res, _$TrainingProfileStateImpl>
    implements _$$TrainingProfileStateImplCopyWith<$Res> {
  __$$TrainingProfileStateImplCopyWithImpl(_$TrainingProfileStateImpl _value,
      $Res Function(_$TrainingProfileStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? profiles = null,
    Object? isLoading = null,
    Object? hasLoaded = null,
    Object? errorMessage = freezed,
    Object? loadError = freezed,
    Object? unreadableCount = null,
  }) {
    return _then(_$TrainingProfileStateImpl(
      profiles: null == profiles
          ? _value._profiles
          : profiles // ignore: cast_nullable_to_non_nullable
              as List<TrainingProfileEntity>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      hasLoaded: null == hasLoaded
          ? _value.hasLoaded
          : hasLoaded // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      loadError: freezed == loadError
          ? _value.loadError
          : loadError // ignore: cast_nullable_to_non_nullable
              as String?,
      unreadableCount: null == unreadableCount
          ? _value.unreadableCount
          : unreadableCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$TrainingProfileStateImpl implements _TrainingProfileState {
  const _$TrainingProfileStateImpl(
      {final List<TrainingProfileEntity> profiles = const [],
      this.isLoading = false,
      this.hasLoaded = false,
      this.errorMessage,
      this.loadError,
      this.unreadableCount = 0})
      : _profiles = profiles;

  final List<TrainingProfileEntity> _profiles;
  @override
  @JsonKey()
  List<TrainingProfileEntity> get profiles {
    if (_profiles is EqualUnmodifiableListView) return _profiles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_profiles);
  }

  @override
  @JsonKey()
  final bool isLoading;

  /// False until the first load has finished (with workouts or a
  /// [loadError]); the list shows loading, not "no workouts", before that.
  @override
  @JsonKey()
  final bool hasLoaded;
  @override
  final String? errorMessage;

  /// Why the list could not be loaded; the list shows it in place of
  /// "no workouts"
  @override
  final String? loadError;

  /// Stored workouts that could not be read and are not listed
  @override
  @JsonKey()
  final int unreadableCount;

  @override
  String toString() {
    return 'TrainingProfileState(profiles: $profiles, isLoading: $isLoading, hasLoaded: $hasLoaded, errorMessage: $errorMessage, loadError: $loadError, unreadableCount: $unreadableCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingProfileStateImpl &&
            const DeepCollectionEquality().equals(other._profiles, _profiles) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.hasLoaded, hasLoaded) ||
                other.hasLoaded == hasLoaded) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.loadError, loadError) ||
                other.loadError == loadError) &&
            (identical(other.unreadableCount, unreadableCount) ||
                other.unreadableCount == unreadableCount));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_profiles),
      isLoading,
      hasLoaded,
      errorMessage,
      loadError,
      unreadableCount);

  /// Create a copy of TrainingProfileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingProfileStateImplCopyWith<_$TrainingProfileStateImpl>
      get copyWith =>
          __$$TrainingProfileStateImplCopyWithImpl<_$TrainingProfileStateImpl>(
              this, _$identity);
}

abstract class _TrainingProfileState implements TrainingProfileState {
  const factory _TrainingProfileState(
      {final List<TrainingProfileEntity> profiles,
      final bool isLoading,
      final bool hasLoaded,
      final String? errorMessage,
      final String? loadError,
      final int unreadableCount}) = _$TrainingProfileStateImpl;

  @override
  List<TrainingProfileEntity> get profiles;
  @override
  bool get isLoading;

  /// False until the first load has finished (with workouts or a
  /// [loadError]); the list shows loading, not "no workouts", before that.
  @override
  bool get hasLoaded;
  @override
  String? get errorMessage;

  /// Why the list could not be loaded; the list shows it in place of
  /// "no workouts"
  @override
  String? get loadError;

  /// Stored workouts that could not be read and are not listed
  @override
  int get unreadableCount;

  /// Create a copy of TrainingProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingProfileStateImplCopyWith<_$TrainingProfileStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
