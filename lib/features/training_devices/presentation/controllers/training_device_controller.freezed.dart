// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_device_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrainingDeviceState {
  bool get isLoading => throw _privateConstructorUsedError;
  List<TrainingDeviceEntity> get devices => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  /// Set when the user's custom devices could not be loaded. [devices] then
  /// holds only the built-in standard device, which needs no network.
  String? get customDevicesError => throw _privateConstructorUsedError;

  /// Create a copy of TrainingDeviceState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingDeviceStateCopyWith<TrainingDeviceState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingDeviceStateCopyWith<$Res> {
  factory $TrainingDeviceStateCopyWith(
          TrainingDeviceState value, $Res Function(TrainingDeviceState) then) =
      _$TrainingDeviceStateCopyWithImpl<$Res, TrainingDeviceState>;
  @useResult
  $Res call(
      {bool isLoading,
      List<TrainingDeviceEntity> devices,
      String? error,
      String? customDevicesError});
}

/// @nodoc
class _$TrainingDeviceStateCopyWithImpl<$Res, $Val extends TrainingDeviceState>
    implements $TrainingDeviceStateCopyWith<$Res> {
  _$TrainingDeviceStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingDeviceState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? devices = null,
    Object? error = freezed,
    Object? customDevicesError = freezed,
  }) {
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      devices: null == devices
          ? _value.devices
          : devices // ignore: cast_nullable_to_non_nullable
              as List<TrainingDeviceEntity>,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      customDevicesError: freezed == customDevicesError
          ? _value.customDevicesError
          : customDevicesError // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingDeviceStateImplCopyWith<$Res>
    implements $TrainingDeviceStateCopyWith<$Res> {
  factory _$$TrainingDeviceStateImplCopyWith(_$TrainingDeviceStateImpl value,
          $Res Function(_$TrainingDeviceStateImpl) then) =
      __$$TrainingDeviceStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      List<TrainingDeviceEntity> devices,
      String? error,
      String? customDevicesError});
}

/// @nodoc
class __$$TrainingDeviceStateImplCopyWithImpl<$Res>
    extends _$TrainingDeviceStateCopyWithImpl<$Res, _$TrainingDeviceStateImpl>
    implements _$$TrainingDeviceStateImplCopyWith<$Res> {
  __$$TrainingDeviceStateImplCopyWithImpl(_$TrainingDeviceStateImpl _value,
      $Res Function(_$TrainingDeviceStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingDeviceState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? devices = null,
    Object? error = freezed,
    Object? customDevicesError = freezed,
  }) {
    return _then(_$TrainingDeviceStateImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      devices: null == devices
          ? _value._devices
          : devices // ignore: cast_nullable_to_non_nullable
              as List<TrainingDeviceEntity>,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      customDevicesError: freezed == customDevicesError
          ? _value.customDevicesError
          : customDevicesError // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$TrainingDeviceStateImpl implements _TrainingDeviceState {
  const _$TrainingDeviceStateImpl(
      {this.isLoading = false,
      final List<TrainingDeviceEntity> devices = const [],
      this.error,
      this.customDevicesError})
      : _devices = devices;

  @override
  @JsonKey()
  final bool isLoading;
  final List<TrainingDeviceEntity> _devices;
  @override
  @JsonKey()
  List<TrainingDeviceEntity> get devices {
    if (_devices is EqualUnmodifiableListView) return _devices;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_devices);
  }

  @override
  final String? error;

  /// Set when the user's custom devices could not be loaded. [devices] then
  /// holds only the built-in standard device, which needs no network.
  @override
  final String? customDevicesError;

  @override
  String toString() {
    return 'TrainingDeviceState(isLoading: $isLoading, devices: $devices, error: $error, customDevicesError: $customDevicesError)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingDeviceStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            const DeepCollectionEquality().equals(other._devices, _devices) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.customDevicesError, customDevicesError) ||
                other.customDevicesError == customDevicesError));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isLoading,
      const DeepCollectionEquality().hash(_devices), error, customDevicesError);

  /// Create a copy of TrainingDeviceState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingDeviceStateImplCopyWith<_$TrainingDeviceStateImpl> get copyWith =>
      __$$TrainingDeviceStateImplCopyWithImpl<_$TrainingDeviceStateImpl>(
          this, _$identity);
}

abstract class _TrainingDeviceState implements TrainingDeviceState {
  const factory _TrainingDeviceState(
      {final bool isLoading,
      final List<TrainingDeviceEntity> devices,
      final String? error,
      final String? customDevicesError}) = _$TrainingDeviceStateImpl;

  @override
  bool get isLoading;
  @override
  List<TrainingDeviceEntity> get devices;
  @override
  String? get error;

  /// Set when the user's custom devices could not be loaded. [devices] then
  /// holds only the built-in standard device, which needs no network.
  @override
  String? get customDevicesError;

  /// Create a copy of TrainingDeviceState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingDeviceStateImplCopyWith<_$TrainingDeviceStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
