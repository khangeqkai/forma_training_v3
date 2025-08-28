// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'calibration_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$CalibrationData {
  int get zeroOffset =>
      throw _privateConstructorUsedError; // Bytes 0-3: Zero offset (tare reading)
  double get calibratedWeight =>
      throw _privateConstructorUsedError; // Bytes 4-7: Calibrated weight in kg
  int get rawReading =>
      throw _privateConstructorUsedError; // Bytes 8-11: Raw reading with known weight
  double get calibrationFactor => throw _privateConstructorUsedError;

  /// Create a copy of CalibrationData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CalibrationDataCopyWith<CalibrationData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CalibrationDataCopyWith<$Res> {
  factory $CalibrationDataCopyWith(
          CalibrationData value, $Res Function(CalibrationData) then) =
      _$CalibrationDataCopyWithImpl<$Res, CalibrationData>;
  @useResult
  $Res call(
      {int zeroOffset,
      double calibratedWeight,
      int rawReading,
      double calibrationFactor});
}

/// @nodoc
class _$CalibrationDataCopyWithImpl<$Res, $Val extends CalibrationData>
    implements $CalibrationDataCopyWith<$Res> {
  _$CalibrationDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CalibrationData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? zeroOffset = null,
    Object? calibratedWeight = null,
    Object? rawReading = null,
    Object? calibrationFactor = null,
  }) {
    return _then(_value.copyWith(
      zeroOffset: null == zeroOffset
          ? _value.zeroOffset
          : zeroOffset // ignore: cast_nullable_to_non_nullable
              as int,
      calibratedWeight: null == calibratedWeight
          ? _value.calibratedWeight
          : calibratedWeight // ignore: cast_nullable_to_non_nullable
              as double,
      rawReading: null == rawReading
          ? _value.rawReading
          : rawReading // ignore: cast_nullable_to_non_nullable
              as int,
      calibrationFactor: null == calibrationFactor
          ? _value.calibrationFactor
          : calibrationFactor // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CalibrationDataImplCopyWith<$Res>
    implements $CalibrationDataCopyWith<$Res> {
  factory _$$CalibrationDataImplCopyWith(_$CalibrationDataImpl value,
          $Res Function(_$CalibrationDataImpl) then) =
      __$$CalibrationDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int zeroOffset,
      double calibratedWeight,
      int rawReading,
      double calibrationFactor});
}

/// @nodoc
class __$$CalibrationDataImplCopyWithImpl<$Res>
    extends _$CalibrationDataCopyWithImpl<$Res, _$CalibrationDataImpl>
    implements _$$CalibrationDataImplCopyWith<$Res> {
  __$$CalibrationDataImplCopyWithImpl(
      _$CalibrationDataImpl _value, $Res Function(_$CalibrationDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of CalibrationData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? zeroOffset = null,
    Object? calibratedWeight = null,
    Object? rawReading = null,
    Object? calibrationFactor = null,
  }) {
    return _then(_$CalibrationDataImpl(
      zeroOffset: null == zeroOffset
          ? _value.zeroOffset
          : zeroOffset // ignore: cast_nullable_to_non_nullable
              as int,
      calibratedWeight: null == calibratedWeight
          ? _value.calibratedWeight
          : calibratedWeight // ignore: cast_nullable_to_non_nullable
              as double,
      rawReading: null == rawReading
          ? _value.rawReading
          : rawReading // ignore: cast_nullable_to_non_nullable
              as int,
      calibrationFactor: null == calibrationFactor
          ? _value.calibrationFactor
          : calibrationFactor // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc

class _$CalibrationDataImpl extends _CalibrationData {
  const _$CalibrationDataImpl(
      {this.zeroOffset = 0,
      this.calibratedWeight = 0.0,
      this.rawReading = 0,
      this.calibrationFactor = 0.0})
      : super._();

  @override
  @JsonKey()
  final int zeroOffset;
// Bytes 0-3: Zero offset (tare reading)
  @override
  @JsonKey()
  final double calibratedWeight;
// Bytes 4-7: Calibrated weight in kg
  @override
  @JsonKey()
  final int rawReading;
// Bytes 8-11: Raw reading with known weight
  @override
  @JsonKey()
  final double calibrationFactor;

  @override
  String toString() {
    return 'CalibrationData(zeroOffset: $zeroOffset, calibratedWeight: $calibratedWeight, rawReading: $rawReading, calibrationFactor: $calibrationFactor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CalibrationDataImpl &&
            (identical(other.zeroOffset, zeroOffset) ||
                other.zeroOffset == zeroOffset) &&
            (identical(other.calibratedWeight, calibratedWeight) ||
                other.calibratedWeight == calibratedWeight) &&
            (identical(other.rawReading, rawReading) ||
                other.rawReading == rawReading) &&
            (identical(other.calibrationFactor, calibrationFactor) ||
                other.calibrationFactor == calibrationFactor));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, zeroOffset, calibratedWeight, rawReading, calibrationFactor);

  /// Create a copy of CalibrationData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CalibrationDataImplCopyWith<_$CalibrationDataImpl> get copyWith =>
      __$$CalibrationDataImplCopyWithImpl<_$CalibrationDataImpl>(
          this, _$identity);
}

abstract class _CalibrationData extends CalibrationData {
  const factory _CalibrationData(
      {final int zeroOffset,
      final double calibratedWeight,
      final int rawReading,
      final double calibrationFactor}) = _$CalibrationDataImpl;
  const _CalibrationData._() : super._();

  @override
  int get zeroOffset; // Bytes 0-3: Zero offset (tare reading)
  @override
  double get calibratedWeight; // Bytes 4-7: Calibrated weight in kg
  @override
  int get rawReading; // Bytes 8-11: Raw reading with known weight
  @override
  double get calibrationFactor;

  /// Create a copy of CalibrationData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CalibrationDataImplCopyWith<_$CalibrationDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$CalibrationEntity {
  CalibrationStatus get status => throw _privateConstructorUsedError;
  CalibrationPhase get phase => throw _privateConstructorUsedError;
  double get progress =>
      throw _privateConstructorUsedError; // Progress from 0.0 to 1.0 for current phase
  int get remainingSeconds =>
      throw _privateConstructorUsedError; // Countdown for sampling phases
  bool get isConnected =>
      throw _privateConstructorUsedError; // BLE device connection status
  double get knownWeight =>
      throw _privateConstructorUsedError; // Weight value for calibration phase
  CalibrationData? get calibrationData =>
      throw _privateConstructorUsedError; // Final calibration results
  String? get errorMessage =>
      throw _privateConstructorUsedError; // Error details for user display
  DateTime? get lastUpdated => throw _privateConstructorUsedError;

  /// Create a copy of CalibrationEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CalibrationEntityCopyWith<CalibrationEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CalibrationEntityCopyWith<$Res> {
  factory $CalibrationEntityCopyWith(
          CalibrationEntity value, $Res Function(CalibrationEntity) then) =
      _$CalibrationEntityCopyWithImpl<$Res, CalibrationEntity>;
  @useResult
  $Res call(
      {CalibrationStatus status,
      CalibrationPhase phase,
      double progress,
      int remainingSeconds,
      bool isConnected,
      double knownWeight,
      CalibrationData? calibrationData,
      String? errorMessage,
      DateTime? lastUpdated});

  $CalibrationDataCopyWith<$Res>? get calibrationData;
}

/// @nodoc
class _$CalibrationEntityCopyWithImpl<$Res, $Val extends CalibrationEntity>
    implements $CalibrationEntityCopyWith<$Res> {
  _$CalibrationEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CalibrationEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? phase = null,
    Object? progress = null,
    Object? remainingSeconds = null,
    Object? isConnected = null,
    Object? knownWeight = null,
    Object? calibrationData = freezed,
    Object? errorMessage = freezed,
    Object? lastUpdated = freezed,
  }) {
    return _then(_value.copyWith(
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as CalibrationStatus,
      phase: null == phase
          ? _value.phase
          : phase // ignore: cast_nullable_to_non_nullable
              as CalibrationPhase,
      progress: null == progress
          ? _value.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      remainingSeconds: null == remainingSeconds
          ? _value.remainingSeconds
          : remainingSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      isConnected: null == isConnected
          ? _value.isConnected
          : isConnected // ignore: cast_nullable_to_non_nullable
              as bool,
      knownWeight: null == knownWeight
          ? _value.knownWeight
          : knownWeight // ignore: cast_nullable_to_non_nullable
              as double,
      calibrationData: freezed == calibrationData
          ? _value.calibrationData
          : calibrationData // ignore: cast_nullable_to_non_nullable
              as CalibrationData?,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      lastUpdated: freezed == lastUpdated
          ? _value.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }

  /// Create a copy of CalibrationEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CalibrationDataCopyWith<$Res>? get calibrationData {
    if (_value.calibrationData == null) {
      return null;
    }

    return $CalibrationDataCopyWith<$Res>(_value.calibrationData!, (value) {
      return _then(_value.copyWith(calibrationData: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$CalibrationEntityImplCopyWith<$Res>
    implements $CalibrationEntityCopyWith<$Res> {
  factory _$$CalibrationEntityImplCopyWith(_$CalibrationEntityImpl value,
          $Res Function(_$CalibrationEntityImpl) then) =
      __$$CalibrationEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {CalibrationStatus status,
      CalibrationPhase phase,
      double progress,
      int remainingSeconds,
      bool isConnected,
      double knownWeight,
      CalibrationData? calibrationData,
      String? errorMessage,
      DateTime? lastUpdated});

  @override
  $CalibrationDataCopyWith<$Res>? get calibrationData;
}

/// @nodoc
class __$$CalibrationEntityImplCopyWithImpl<$Res>
    extends _$CalibrationEntityCopyWithImpl<$Res, _$CalibrationEntityImpl>
    implements _$$CalibrationEntityImplCopyWith<$Res> {
  __$$CalibrationEntityImplCopyWithImpl(_$CalibrationEntityImpl _value,
      $Res Function(_$CalibrationEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of CalibrationEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? phase = null,
    Object? progress = null,
    Object? remainingSeconds = null,
    Object? isConnected = null,
    Object? knownWeight = null,
    Object? calibrationData = freezed,
    Object? errorMessage = freezed,
    Object? lastUpdated = freezed,
  }) {
    return _then(_$CalibrationEntityImpl(
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as CalibrationStatus,
      phase: null == phase
          ? _value.phase
          : phase // ignore: cast_nullable_to_non_nullable
              as CalibrationPhase,
      progress: null == progress
          ? _value.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      remainingSeconds: null == remainingSeconds
          ? _value.remainingSeconds
          : remainingSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      isConnected: null == isConnected
          ? _value.isConnected
          : isConnected // ignore: cast_nullable_to_non_nullable
              as bool,
      knownWeight: null == knownWeight
          ? _value.knownWeight
          : knownWeight // ignore: cast_nullable_to_non_nullable
              as double,
      calibrationData: freezed == calibrationData
          ? _value.calibrationData
          : calibrationData // ignore: cast_nullable_to_non_nullable
              as CalibrationData?,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      lastUpdated: freezed == lastUpdated
          ? _value.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$CalibrationEntityImpl extends _CalibrationEntity {
  const _$CalibrationEntityImpl(
      {this.status = CalibrationStatus.idle,
      this.phase = CalibrationPhase.none,
      this.progress = 0.0,
      this.remainingSeconds = 0,
      this.isConnected = false,
      this.knownWeight = 0.0,
      this.calibrationData,
      this.errorMessage,
      this.lastUpdated})
      : super._();

  @override
  @JsonKey()
  final CalibrationStatus status;
  @override
  @JsonKey()
  final CalibrationPhase phase;
  @override
  @JsonKey()
  final double progress;
// Progress from 0.0 to 1.0 for current phase
  @override
  @JsonKey()
  final int remainingSeconds;
// Countdown for sampling phases
  @override
  @JsonKey()
  final bool isConnected;
// BLE device connection status
  @override
  @JsonKey()
  final double knownWeight;
// Weight value for calibration phase
  @override
  final CalibrationData? calibrationData;
// Final calibration results
  @override
  final String? errorMessage;
// Error details for user display
  @override
  final DateTime? lastUpdated;

  @override
  String toString() {
    return 'CalibrationEntity(status: $status, phase: $phase, progress: $progress, remainingSeconds: $remainingSeconds, isConnected: $isConnected, knownWeight: $knownWeight, calibrationData: $calibrationData, errorMessage: $errorMessage, lastUpdated: $lastUpdated)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CalibrationEntityImpl &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.phase, phase) || other.phase == phase) &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            (identical(other.remainingSeconds, remainingSeconds) ||
                other.remainingSeconds == remainingSeconds) &&
            (identical(other.isConnected, isConnected) ||
                other.isConnected == isConnected) &&
            (identical(other.knownWeight, knownWeight) ||
                other.knownWeight == knownWeight) &&
            (identical(other.calibrationData, calibrationData) ||
                other.calibrationData == calibrationData) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.lastUpdated, lastUpdated) ||
                other.lastUpdated == lastUpdated));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      status,
      phase,
      progress,
      remainingSeconds,
      isConnected,
      knownWeight,
      calibrationData,
      errorMessage,
      lastUpdated);

  /// Create a copy of CalibrationEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CalibrationEntityImplCopyWith<_$CalibrationEntityImpl> get copyWith =>
      __$$CalibrationEntityImplCopyWithImpl<_$CalibrationEntityImpl>(
          this, _$identity);
}

abstract class _CalibrationEntity extends CalibrationEntity {
  const factory _CalibrationEntity(
      {final CalibrationStatus status,
      final CalibrationPhase phase,
      final double progress,
      final int remainingSeconds,
      final bool isConnected,
      final double knownWeight,
      final CalibrationData? calibrationData,
      final String? errorMessage,
      final DateTime? lastUpdated}) = _$CalibrationEntityImpl;
  const _CalibrationEntity._() : super._();

  @override
  CalibrationStatus get status;
  @override
  CalibrationPhase get phase;
  @override
  double get progress; // Progress from 0.0 to 1.0 for current phase
  @override
  int get remainingSeconds; // Countdown for sampling phases
  @override
  bool get isConnected; // BLE device connection status
  @override
  double get knownWeight; // Weight value for calibration phase
  @override
  CalibrationData? get calibrationData; // Final calibration results
  @override
  String? get errorMessage; // Error details for user display
  @override
  DateTime? get lastUpdated;

  /// Create a copy of CalibrationEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CalibrationEntityImplCopyWith<_$CalibrationEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
