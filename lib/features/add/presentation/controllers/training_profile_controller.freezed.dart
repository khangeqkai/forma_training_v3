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
  bool get isSaving => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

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
      bool isSaving,
      String? error});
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
    Object? isSaving = null,
    Object? error = freezed,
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
      isSaving: null == isSaving
          ? _value.isSaving
          : isSaving // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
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
      bool isSaving,
      String? error});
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
    Object? isSaving = null,
    Object? error = freezed,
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
      isSaving: null == isSaving
          ? _value.isSaving
          : isSaving // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$TrainingProfileStateImpl implements _TrainingProfileState {
  const _$TrainingProfileStateImpl(
      {final List<TrainingProfileEntity> profiles = const [],
      this.isLoading = false,
      this.isSaving = false,
      this.error})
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
  @override
  @JsonKey()
  final bool isSaving;
  @override
  final String? error;

  @override
  String toString() {
    return 'TrainingProfileState(profiles: $profiles, isLoading: $isLoading, isSaving: $isSaving, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingProfileStateImpl &&
            const DeepCollectionEquality().equals(other._profiles, _profiles) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSaving, isSaving) ||
                other.isSaving == isSaving) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_profiles),
      isLoading,
      isSaving,
      error);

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
      final bool isSaving,
      final String? error}) = _$TrainingProfileStateImpl;

  @override
  List<TrainingProfileEntity> get profiles;
  @override
  bool get isLoading;
  @override
  bool get isSaving;
  @override
  String? get error;

  /// Create a copy of TrainingProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingProfileStateImplCopyWith<_$TrainingProfileStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
