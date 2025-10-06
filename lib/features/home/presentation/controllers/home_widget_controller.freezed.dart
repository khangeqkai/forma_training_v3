// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_widget_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$HomeWidgetState {
  List<HomeWidgetEntity> get widgets => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isSaving => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  /// Create a copy of HomeWidgetState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HomeWidgetStateCopyWith<HomeWidgetState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HomeWidgetStateCopyWith<$Res> {
  factory $HomeWidgetStateCopyWith(
          HomeWidgetState value, $Res Function(HomeWidgetState) then) =
      _$HomeWidgetStateCopyWithImpl<$Res, HomeWidgetState>;
  @useResult
  $Res call(
      {List<HomeWidgetEntity> widgets,
      bool isLoading,
      bool isSaving,
      String? error});
}

/// @nodoc
class _$HomeWidgetStateCopyWithImpl<$Res, $Val extends HomeWidgetState>
    implements $HomeWidgetStateCopyWith<$Res> {
  _$HomeWidgetStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HomeWidgetState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? widgets = null,
    Object? isLoading = null,
    Object? isSaving = null,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      widgets: null == widgets
          ? _value.widgets
          : widgets // ignore: cast_nullable_to_non_nullable
              as List<HomeWidgetEntity>,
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
abstract class _$$HomeWidgetStateImplCopyWith<$Res>
    implements $HomeWidgetStateCopyWith<$Res> {
  factory _$$HomeWidgetStateImplCopyWith(_$HomeWidgetStateImpl value,
          $Res Function(_$HomeWidgetStateImpl) then) =
      __$$HomeWidgetStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<HomeWidgetEntity> widgets,
      bool isLoading,
      bool isSaving,
      String? error});
}

/// @nodoc
class __$$HomeWidgetStateImplCopyWithImpl<$Res>
    extends _$HomeWidgetStateCopyWithImpl<$Res, _$HomeWidgetStateImpl>
    implements _$$HomeWidgetStateImplCopyWith<$Res> {
  __$$HomeWidgetStateImplCopyWithImpl(
      _$HomeWidgetStateImpl _value, $Res Function(_$HomeWidgetStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of HomeWidgetState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? widgets = null,
    Object? isLoading = null,
    Object? isSaving = null,
    Object? error = freezed,
  }) {
    return _then(_$HomeWidgetStateImpl(
      widgets: null == widgets
          ? _value._widgets
          : widgets // ignore: cast_nullable_to_non_nullable
              as List<HomeWidgetEntity>,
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

class _$HomeWidgetStateImpl implements _HomeWidgetState {
  const _$HomeWidgetStateImpl(
      {final List<HomeWidgetEntity> widgets = const [],
      this.isLoading = false,
      this.isSaving = false,
      this.error})
      : _widgets = widgets;

  final List<HomeWidgetEntity> _widgets;
  @override
  @JsonKey()
  List<HomeWidgetEntity> get widgets {
    if (_widgets is EqualUnmodifiableListView) return _widgets;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_widgets);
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
    return 'HomeWidgetState(widgets: $widgets, isLoading: $isLoading, isSaving: $isSaving, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HomeWidgetStateImpl &&
            const DeepCollectionEquality().equals(other._widgets, _widgets) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSaving, isSaving) ||
                other.isSaving == isSaving) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_widgets),
      isLoading,
      isSaving,
      error);

  /// Create a copy of HomeWidgetState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HomeWidgetStateImplCopyWith<_$HomeWidgetStateImpl> get copyWith =>
      __$$HomeWidgetStateImplCopyWithImpl<_$HomeWidgetStateImpl>(
          this, _$identity);
}

abstract class _HomeWidgetState implements HomeWidgetState {
  const factory _HomeWidgetState(
      {final List<HomeWidgetEntity> widgets,
      final bool isLoading,
      final bool isSaving,
      final String? error}) = _$HomeWidgetStateImpl;

  @override
  List<HomeWidgetEntity> get widgets;
  @override
  bool get isLoading;
  @override
  bool get isSaving;
  @override
  String? get error;

  /// Create a copy of HomeWidgetState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HomeWidgetStateImplCopyWith<_$HomeWidgetStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
