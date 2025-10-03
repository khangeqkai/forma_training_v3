// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'endurance_profile_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$EnduranceProfileState {
  bool get isLoading => throw _privateConstructorUsedError;
  List<EnduranceProfileEntity> get profiles =>
      throw _privateConstructorUsedError;
  EnduranceProfileEntity? get selectedProfile =>
      throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  /// Create a copy of EnduranceProfileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EnduranceProfileStateCopyWith<EnduranceProfileState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EnduranceProfileStateCopyWith<$Res> {
  factory $EnduranceProfileStateCopyWith(EnduranceProfileState value,
          $Res Function(EnduranceProfileState) then) =
      _$EnduranceProfileStateCopyWithImpl<$Res, EnduranceProfileState>;
  @useResult
  $Res call(
      {bool isLoading,
      List<EnduranceProfileEntity> profiles,
      EnduranceProfileEntity? selectedProfile,
      String? error});

  $EnduranceProfileEntityCopyWith<$Res>? get selectedProfile;
}

/// @nodoc
class _$EnduranceProfileStateCopyWithImpl<$Res,
        $Val extends EnduranceProfileState>
    implements $EnduranceProfileStateCopyWith<$Res> {
  _$EnduranceProfileStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EnduranceProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? profiles = null,
    Object? selectedProfile = freezed,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      profiles: null == profiles
          ? _value.profiles
          : profiles // ignore: cast_nullable_to_non_nullable
              as List<EnduranceProfileEntity>,
      selectedProfile: freezed == selectedProfile
          ? _value.selectedProfile
          : selectedProfile // ignore: cast_nullable_to_non_nullable
              as EnduranceProfileEntity?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of EnduranceProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $EnduranceProfileEntityCopyWith<$Res>? get selectedProfile {
    if (_value.selectedProfile == null) {
      return null;
    }

    return $EnduranceProfileEntityCopyWith<$Res>(_value.selectedProfile!,
        (value) {
      return _then(_value.copyWith(selectedProfile: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$EnduranceProfileStateImplCopyWith<$Res>
    implements $EnduranceProfileStateCopyWith<$Res> {
  factory _$$EnduranceProfileStateImplCopyWith(
          _$EnduranceProfileStateImpl value,
          $Res Function(_$EnduranceProfileStateImpl) then) =
      __$$EnduranceProfileStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      List<EnduranceProfileEntity> profiles,
      EnduranceProfileEntity? selectedProfile,
      String? error});

  @override
  $EnduranceProfileEntityCopyWith<$Res>? get selectedProfile;
}

/// @nodoc
class __$$EnduranceProfileStateImplCopyWithImpl<$Res>
    extends _$EnduranceProfileStateCopyWithImpl<$Res,
        _$EnduranceProfileStateImpl>
    implements _$$EnduranceProfileStateImplCopyWith<$Res> {
  __$$EnduranceProfileStateImplCopyWithImpl(_$EnduranceProfileStateImpl _value,
      $Res Function(_$EnduranceProfileStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of EnduranceProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? profiles = null,
    Object? selectedProfile = freezed,
    Object? error = freezed,
  }) {
    return _then(_$EnduranceProfileStateImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      profiles: null == profiles
          ? _value._profiles
          : profiles // ignore: cast_nullable_to_non_nullable
              as List<EnduranceProfileEntity>,
      selectedProfile: freezed == selectedProfile
          ? _value.selectedProfile
          : selectedProfile // ignore: cast_nullable_to_non_nullable
              as EnduranceProfileEntity?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$EnduranceProfileStateImpl implements _EnduranceProfileState {
  const _$EnduranceProfileStateImpl(
      {this.isLoading = false,
      final List<EnduranceProfileEntity> profiles = const [],
      this.selectedProfile,
      this.error})
      : _profiles = profiles;

  @override
  @JsonKey()
  final bool isLoading;
  final List<EnduranceProfileEntity> _profiles;
  @override
  @JsonKey()
  List<EnduranceProfileEntity> get profiles {
    if (_profiles is EqualUnmodifiableListView) return _profiles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_profiles);
  }

  @override
  final EnduranceProfileEntity? selectedProfile;
  @override
  final String? error;

  @override
  String toString() {
    return 'EnduranceProfileState(isLoading: $isLoading, profiles: $profiles, selectedProfile: $selectedProfile, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EnduranceProfileStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            const DeepCollectionEquality().equals(other._profiles, _profiles) &&
            (identical(other.selectedProfile, selectedProfile) ||
                other.selectedProfile == selectedProfile) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isLoading,
      const DeepCollectionEquality().hash(_profiles), selectedProfile, error);

  /// Create a copy of EnduranceProfileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EnduranceProfileStateImplCopyWith<_$EnduranceProfileStateImpl>
      get copyWith => __$$EnduranceProfileStateImplCopyWithImpl<
          _$EnduranceProfileStateImpl>(this, _$identity);
}

abstract class _EnduranceProfileState implements EnduranceProfileState {
  const factory _EnduranceProfileState(
      {final bool isLoading,
      final List<EnduranceProfileEntity> profiles,
      final EnduranceProfileEntity? selectedProfile,
      final String? error}) = _$EnduranceProfileStateImpl;

  @override
  bool get isLoading;
  @override
  List<EnduranceProfileEntity> get profiles;
  @override
  EnduranceProfileEntity? get selectedProfile;
  @override
  String? get error;

  /// Create a copy of EnduranceProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EnduranceProfileStateImplCopyWith<_$EnduranceProfileStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
