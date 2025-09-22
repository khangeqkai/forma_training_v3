// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_sleep_state_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DeviceSleepState _$DeviceSleepStateFromJson(Map<String, dynamic> json) {
  return _DeviceSleepState.fromJson(json);
}

/// @nodoc
mixin _$DeviceSleepState {
  /// Duration of the device's sleep timer (fixed at 150 seconds)
  Duration get deviceSleepTimer => throw _privateConstructorUsedError;

  /// Timestamp when the stop command was sent to the device
  DateTime get stopCommandTimestamp => throw _privateConstructorUsedError;

  /// Whether the back button should be available for navigation
  bool get isBackButtonAvailable => throw _privateConstructorUsedError;

  /// Remaining time before back button becomes disabled (75% threshold)
  Duration get remainingBackButtonTime => throw _privateConstructorUsedError;

  /// Total time window where back button is allowed (75% of sleep timer)
  Duration get allowedBackButtonWindow => throw _privateConstructorUsedError;

  /// Serializes this DeviceSleepState to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DeviceSleepState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DeviceSleepStateCopyWith<DeviceSleepState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DeviceSleepStateCopyWith<$Res> {
  factory $DeviceSleepStateCopyWith(
          DeviceSleepState value, $Res Function(DeviceSleepState) then) =
      _$DeviceSleepStateCopyWithImpl<$Res, DeviceSleepState>;
  @useResult
  $Res call(
      {Duration deviceSleepTimer,
      DateTime stopCommandTimestamp,
      bool isBackButtonAvailable,
      Duration remainingBackButtonTime,
      Duration allowedBackButtonWindow});
}

/// @nodoc
class _$DeviceSleepStateCopyWithImpl<$Res, $Val extends DeviceSleepState>
    implements $DeviceSleepStateCopyWith<$Res> {
  _$DeviceSleepStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DeviceSleepState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceSleepTimer = null,
    Object? stopCommandTimestamp = null,
    Object? isBackButtonAvailable = null,
    Object? remainingBackButtonTime = null,
    Object? allowedBackButtonWindow = null,
  }) {
    return _then(_value.copyWith(
      deviceSleepTimer: null == deviceSleepTimer
          ? _value.deviceSleepTimer
          : deviceSleepTimer // ignore: cast_nullable_to_non_nullable
              as Duration,
      stopCommandTimestamp: null == stopCommandTimestamp
          ? _value.stopCommandTimestamp
          : stopCommandTimestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isBackButtonAvailable: null == isBackButtonAvailable
          ? _value.isBackButtonAvailable
          : isBackButtonAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      remainingBackButtonTime: null == remainingBackButtonTime
          ? _value.remainingBackButtonTime
          : remainingBackButtonTime // ignore: cast_nullable_to_non_nullable
              as Duration,
      allowedBackButtonWindow: null == allowedBackButtonWindow
          ? _value.allowedBackButtonWindow
          : allowedBackButtonWindow // ignore: cast_nullable_to_non_nullable
              as Duration,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DeviceSleepStateImplCopyWith<$Res>
    implements $DeviceSleepStateCopyWith<$Res> {
  factory _$$DeviceSleepStateImplCopyWith(_$DeviceSleepStateImpl value,
          $Res Function(_$DeviceSleepStateImpl) then) =
      __$$DeviceSleepStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {Duration deviceSleepTimer,
      DateTime stopCommandTimestamp,
      bool isBackButtonAvailable,
      Duration remainingBackButtonTime,
      Duration allowedBackButtonWindow});
}

/// @nodoc
class __$$DeviceSleepStateImplCopyWithImpl<$Res>
    extends _$DeviceSleepStateCopyWithImpl<$Res, _$DeviceSleepStateImpl>
    implements _$$DeviceSleepStateImplCopyWith<$Res> {
  __$$DeviceSleepStateImplCopyWithImpl(_$DeviceSleepStateImpl _value,
      $Res Function(_$DeviceSleepStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of DeviceSleepState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceSleepTimer = null,
    Object? stopCommandTimestamp = null,
    Object? isBackButtonAvailable = null,
    Object? remainingBackButtonTime = null,
    Object? allowedBackButtonWindow = null,
  }) {
    return _then(_$DeviceSleepStateImpl(
      deviceSleepTimer: null == deviceSleepTimer
          ? _value.deviceSleepTimer
          : deviceSleepTimer // ignore: cast_nullable_to_non_nullable
              as Duration,
      stopCommandTimestamp: null == stopCommandTimestamp
          ? _value.stopCommandTimestamp
          : stopCommandTimestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isBackButtonAvailable: null == isBackButtonAvailable
          ? _value.isBackButtonAvailable
          : isBackButtonAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      remainingBackButtonTime: null == remainingBackButtonTime
          ? _value.remainingBackButtonTime
          : remainingBackButtonTime // ignore: cast_nullable_to_non_nullable
              as Duration,
      allowedBackButtonWindow: null == allowedBackButtonWindow
          ? _value.allowedBackButtonWindow
          : allowedBackButtonWindow // ignore: cast_nullable_to_non_nullable
              as Duration,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DeviceSleepStateImpl implements _DeviceSleepState {
  const _$DeviceSleepStateImpl(
      {required this.deviceSleepTimer,
      required this.stopCommandTimestamp,
      required this.isBackButtonAvailable,
      required this.remainingBackButtonTime,
      required this.allowedBackButtonWindow});

  factory _$DeviceSleepStateImpl.fromJson(Map<String, dynamic> json) =>
      _$$DeviceSleepStateImplFromJson(json);

  /// Duration of the device's sleep timer (fixed at 150 seconds)
  @override
  final Duration deviceSleepTimer;

  /// Timestamp when the stop command was sent to the device
  @override
  final DateTime stopCommandTimestamp;

  /// Whether the back button should be available for navigation
  @override
  final bool isBackButtonAvailable;

  /// Remaining time before back button becomes disabled (75% threshold)
  @override
  final Duration remainingBackButtonTime;

  /// Total time window where back button is allowed (75% of sleep timer)
  @override
  final Duration allowedBackButtonWindow;

  @override
  String toString() {
    return 'DeviceSleepState(deviceSleepTimer: $deviceSleepTimer, stopCommandTimestamp: $stopCommandTimestamp, isBackButtonAvailable: $isBackButtonAvailable, remainingBackButtonTime: $remainingBackButtonTime, allowedBackButtonWindow: $allowedBackButtonWindow)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DeviceSleepStateImpl &&
            (identical(other.deviceSleepTimer, deviceSleepTimer) ||
                other.deviceSleepTimer == deviceSleepTimer) &&
            (identical(other.stopCommandTimestamp, stopCommandTimestamp) ||
                other.stopCommandTimestamp == stopCommandTimestamp) &&
            (identical(other.isBackButtonAvailable, isBackButtonAvailable) ||
                other.isBackButtonAvailable == isBackButtonAvailable) &&
            (identical(
                    other.remainingBackButtonTime, remainingBackButtonTime) ||
                other.remainingBackButtonTime == remainingBackButtonTime) &&
            (identical(
                    other.allowedBackButtonWindow, allowedBackButtonWindow) ||
                other.allowedBackButtonWindow == allowedBackButtonWindow));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      deviceSleepTimer,
      stopCommandTimestamp,
      isBackButtonAvailable,
      remainingBackButtonTime,
      allowedBackButtonWindow);

  /// Create a copy of DeviceSleepState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DeviceSleepStateImplCopyWith<_$DeviceSleepStateImpl> get copyWith =>
      __$$DeviceSleepStateImplCopyWithImpl<_$DeviceSleepStateImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DeviceSleepStateImplToJson(
      this,
    );
  }
}

abstract class _DeviceSleepState implements DeviceSleepState {
  const factory _DeviceSleepState(
          {required final Duration deviceSleepTimer,
          required final DateTime stopCommandTimestamp,
          required final bool isBackButtonAvailable,
          required final Duration remainingBackButtonTime,
          required final Duration allowedBackButtonWindow}) =
      _$DeviceSleepStateImpl;

  factory _DeviceSleepState.fromJson(Map<String, dynamic> json) =
      _$DeviceSleepStateImpl.fromJson;

  /// Duration of the device's sleep timer (fixed at 150 seconds)
  @override
  Duration get deviceSleepTimer;

  /// Timestamp when the stop command was sent to the device
  @override
  DateTime get stopCommandTimestamp;

  /// Whether the back button should be available for navigation
  @override
  bool get isBackButtonAvailable;

  /// Remaining time before back button becomes disabled (75% threshold)
  @override
  Duration get remainingBackButtonTime;

  /// Total time window where back button is allowed (75% of sleep timer)
  @override
  Duration get allowedBackButtonWindow;

  /// Create a copy of DeviceSleepState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DeviceSleepStateImplCopyWith<_$DeviceSleepStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
