// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pull_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$PullEntity {
  /// Sequential index of this pull in the session (1-based)
  int get pullNumber => throw _privateConstructorUsedError;

  /// Hand used for this pull
  HandSelection get hand => throw _privateConstructorUsedError;

  /// All temporal data points for this pull
  List<TemporalForceData> get dataPoints => throw _privateConstructorUsedError;

  /// Maximum force achieved during this pull
  double get maxForce => throw _privateConstructorUsedError;

  /// Average force during this pull (excluding zeros)
  double get avgForce => throw _privateConstructorUsedError;

  /// Duration of the pull in milliseconds
  double get durationMs => throw _privateConstructorUsedError;

  /// Start timestamp relative to session start
  double get startTimestampMs => throw _privateConstructorUsedError;

  /// End timestamp relative to session start
  double get endTimestampMs => throw _privateConstructorUsedError;

  /// Sustainable force analysis (calculated for current window)
  SustainableForceResult? get sustainableForceResult =>
      throw _privateConstructorUsedError;

  /// Contact Strength (Early RFD at 100ms/200ms)
  ContactStrengthResult? get contactStrengthResult =>
      throw _privateConstructorUsedError;

  /// Rate of Force Development analysis (Rising phase 70%-100%)
  RfdResult? get rfdResult => throw _privateConstructorUsedError;

  /// Sustain duration analysis (time above 90% of peak)
  SustainDurationResult? get sustainDurationResult =>
      throw _privateConstructorUsedError;

  /// Pull classification result
  PullClassificationResult? get classificationResult =>
      throw _privateConstructorUsedError;

  /// Hold time above 80% of peak (seconds)
  double? get holdTime => throw _privateConstructorUsedError;

  /// Create a copy of PullEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PullEntityCopyWith<PullEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PullEntityCopyWith<$Res> {
  factory $PullEntityCopyWith(
          PullEntity value, $Res Function(PullEntity) then) =
      _$PullEntityCopyWithImpl<$Res, PullEntity>;
  @useResult
  $Res call(
      {int pullNumber,
      HandSelection hand,
      List<TemporalForceData> dataPoints,
      double maxForce,
      double avgForce,
      double durationMs,
      double startTimestampMs,
      double endTimestampMs,
      SustainableForceResult? sustainableForceResult,
      ContactStrengthResult? contactStrengthResult,
      RfdResult? rfdResult,
      SustainDurationResult? sustainDurationResult,
      PullClassificationResult? classificationResult,
      double? holdTime});
}

/// @nodoc
class _$PullEntityCopyWithImpl<$Res, $Val extends PullEntity>
    implements $PullEntityCopyWith<$Res> {
  _$PullEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PullEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? pullNumber = null,
    Object? hand = null,
    Object? dataPoints = null,
    Object? maxForce = null,
    Object? avgForce = null,
    Object? durationMs = null,
    Object? startTimestampMs = null,
    Object? endTimestampMs = null,
    Object? sustainableForceResult = freezed,
    Object? contactStrengthResult = freezed,
    Object? rfdResult = freezed,
    Object? sustainDurationResult = freezed,
    Object? classificationResult = freezed,
    Object? holdTime = freezed,
  }) {
    return _then(_value.copyWith(
      pullNumber: null == pullNumber
          ? _value.pullNumber
          : pullNumber // ignore: cast_nullable_to_non_nullable
              as int,
      hand: null == hand
          ? _value.hand
          : hand // ignore: cast_nullable_to_non_nullable
              as HandSelection,
      dataPoints: null == dataPoints
          ? _value.dataPoints
          : dataPoints // ignore: cast_nullable_to_non_nullable
              as List<TemporalForceData>,
      maxForce: null == maxForce
          ? _value.maxForce
          : maxForce // ignore: cast_nullable_to_non_nullable
              as double,
      avgForce: null == avgForce
          ? _value.avgForce
          : avgForce // ignore: cast_nullable_to_non_nullable
              as double,
      durationMs: null == durationMs
          ? _value.durationMs
          : durationMs // ignore: cast_nullable_to_non_nullable
              as double,
      startTimestampMs: null == startTimestampMs
          ? _value.startTimestampMs
          : startTimestampMs // ignore: cast_nullable_to_non_nullable
              as double,
      endTimestampMs: null == endTimestampMs
          ? _value.endTimestampMs
          : endTimestampMs // ignore: cast_nullable_to_non_nullable
              as double,
      sustainableForceResult: freezed == sustainableForceResult
          ? _value.sustainableForceResult
          : sustainableForceResult // ignore: cast_nullable_to_non_nullable
              as SustainableForceResult?,
      contactStrengthResult: freezed == contactStrengthResult
          ? _value.contactStrengthResult
          : contactStrengthResult // ignore: cast_nullable_to_non_nullable
              as ContactStrengthResult?,
      rfdResult: freezed == rfdResult
          ? _value.rfdResult
          : rfdResult // ignore: cast_nullable_to_non_nullable
              as RfdResult?,
      sustainDurationResult: freezed == sustainDurationResult
          ? _value.sustainDurationResult
          : sustainDurationResult // ignore: cast_nullable_to_non_nullable
              as SustainDurationResult?,
      classificationResult: freezed == classificationResult
          ? _value.classificationResult
          : classificationResult // ignore: cast_nullable_to_non_nullable
              as PullClassificationResult?,
      holdTime: freezed == holdTime
          ? _value.holdTime
          : holdTime // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PullEntityImplCopyWith<$Res>
    implements $PullEntityCopyWith<$Res> {
  factory _$$PullEntityImplCopyWith(
          _$PullEntityImpl value, $Res Function(_$PullEntityImpl) then) =
      __$$PullEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int pullNumber,
      HandSelection hand,
      List<TemporalForceData> dataPoints,
      double maxForce,
      double avgForce,
      double durationMs,
      double startTimestampMs,
      double endTimestampMs,
      SustainableForceResult? sustainableForceResult,
      ContactStrengthResult? contactStrengthResult,
      RfdResult? rfdResult,
      SustainDurationResult? sustainDurationResult,
      PullClassificationResult? classificationResult,
      double? holdTime});
}

/// @nodoc
class __$$PullEntityImplCopyWithImpl<$Res>
    extends _$PullEntityCopyWithImpl<$Res, _$PullEntityImpl>
    implements _$$PullEntityImplCopyWith<$Res> {
  __$$PullEntityImplCopyWithImpl(
      _$PullEntityImpl _value, $Res Function(_$PullEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of PullEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? pullNumber = null,
    Object? hand = null,
    Object? dataPoints = null,
    Object? maxForce = null,
    Object? avgForce = null,
    Object? durationMs = null,
    Object? startTimestampMs = null,
    Object? endTimestampMs = null,
    Object? sustainableForceResult = freezed,
    Object? contactStrengthResult = freezed,
    Object? rfdResult = freezed,
    Object? sustainDurationResult = freezed,
    Object? classificationResult = freezed,
    Object? holdTime = freezed,
  }) {
    return _then(_$PullEntityImpl(
      pullNumber: null == pullNumber
          ? _value.pullNumber
          : pullNumber // ignore: cast_nullable_to_non_nullable
              as int,
      hand: null == hand
          ? _value.hand
          : hand // ignore: cast_nullable_to_non_nullable
              as HandSelection,
      dataPoints: null == dataPoints
          ? _value._dataPoints
          : dataPoints // ignore: cast_nullable_to_non_nullable
              as List<TemporalForceData>,
      maxForce: null == maxForce
          ? _value.maxForce
          : maxForce // ignore: cast_nullable_to_non_nullable
              as double,
      avgForce: null == avgForce
          ? _value.avgForce
          : avgForce // ignore: cast_nullable_to_non_nullable
              as double,
      durationMs: null == durationMs
          ? _value.durationMs
          : durationMs // ignore: cast_nullable_to_non_nullable
              as double,
      startTimestampMs: null == startTimestampMs
          ? _value.startTimestampMs
          : startTimestampMs // ignore: cast_nullable_to_non_nullable
              as double,
      endTimestampMs: null == endTimestampMs
          ? _value.endTimestampMs
          : endTimestampMs // ignore: cast_nullable_to_non_nullable
              as double,
      sustainableForceResult: freezed == sustainableForceResult
          ? _value.sustainableForceResult
          : sustainableForceResult // ignore: cast_nullable_to_non_nullable
              as SustainableForceResult?,
      contactStrengthResult: freezed == contactStrengthResult
          ? _value.contactStrengthResult
          : contactStrengthResult // ignore: cast_nullable_to_non_nullable
              as ContactStrengthResult?,
      rfdResult: freezed == rfdResult
          ? _value.rfdResult
          : rfdResult // ignore: cast_nullable_to_non_nullable
              as RfdResult?,
      sustainDurationResult: freezed == sustainDurationResult
          ? _value.sustainDurationResult
          : sustainDurationResult // ignore: cast_nullable_to_non_nullable
              as SustainDurationResult?,
      classificationResult: freezed == classificationResult
          ? _value.classificationResult
          : classificationResult // ignore: cast_nullable_to_non_nullable
              as PullClassificationResult?,
      holdTime: freezed == holdTime
          ? _value.holdTime
          : holdTime // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc

class _$PullEntityImpl extends _PullEntity {
  const _$PullEntityImpl(
      {required this.pullNumber,
      required this.hand,
      required final List<TemporalForceData> dataPoints,
      required this.maxForce,
      required this.avgForce,
      required this.durationMs,
      required this.startTimestampMs,
      required this.endTimestampMs,
      this.sustainableForceResult,
      this.contactStrengthResult,
      this.rfdResult,
      this.sustainDurationResult,
      this.classificationResult,
      this.holdTime})
      : _dataPoints = dataPoints,
        super._();

  /// Sequential index of this pull in the session (1-based)
  @override
  final int pullNumber;

  /// Hand used for this pull
  @override
  final HandSelection hand;

  /// All temporal data points for this pull
  final List<TemporalForceData> _dataPoints;

  /// All temporal data points for this pull
  @override
  List<TemporalForceData> get dataPoints {
    if (_dataPoints is EqualUnmodifiableListView) return _dataPoints;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dataPoints);
  }

  /// Maximum force achieved during this pull
  @override
  final double maxForce;

  /// Average force during this pull (excluding zeros)
  @override
  final double avgForce;

  /// Duration of the pull in milliseconds
  @override
  final double durationMs;

  /// Start timestamp relative to session start
  @override
  final double startTimestampMs;

  /// End timestamp relative to session start
  @override
  final double endTimestampMs;

  /// Sustainable force analysis (calculated for current window)
  @override
  final SustainableForceResult? sustainableForceResult;

  /// Contact Strength (Early RFD at 100ms/200ms)
  @override
  final ContactStrengthResult? contactStrengthResult;

  /// Rate of Force Development analysis (Rising phase 70%-100%)
  @override
  final RfdResult? rfdResult;

  /// Sustain duration analysis (time above 90% of peak)
  @override
  final SustainDurationResult? sustainDurationResult;

  /// Pull classification result
  @override
  final PullClassificationResult? classificationResult;

  /// Hold time above 80% of peak (seconds)
  @override
  final double? holdTime;

  @override
  String toString() {
    return 'PullEntity(pullNumber: $pullNumber, hand: $hand, dataPoints: $dataPoints, maxForce: $maxForce, avgForce: $avgForce, durationMs: $durationMs, startTimestampMs: $startTimestampMs, endTimestampMs: $endTimestampMs, sustainableForceResult: $sustainableForceResult, contactStrengthResult: $contactStrengthResult, rfdResult: $rfdResult, sustainDurationResult: $sustainDurationResult, classificationResult: $classificationResult, holdTime: $holdTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PullEntityImpl &&
            (identical(other.pullNumber, pullNumber) ||
                other.pullNumber == pullNumber) &&
            (identical(other.hand, hand) || other.hand == hand) &&
            const DeepCollectionEquality()
                .equals(other._dataPoints, _dataPoints) &&
            (identical(other.maxForce, maxForce) ||
                other.maxForce == maxForce) &&
            (identical(other.avgForce, avgForce) ||
                other.avgForce == avgForce) &&
            (identical(other.durationMs, durationMs) ||
                other.durationMs == durationMs) &&
            (identical(other.startTimestampMs, startTimestampMs) ||
                other.startTimestampMs == startTimestampMs) &&
            (identical(other.endTimestampMs, endTimestampMs) ||
                other.endTimestampMs == endTimestampMs) &&
            (identical(other.sustainableForceResult, sustainableForceResult) ||
                other.sustainableForceResult == sustainableForceResult) &&
            (identical(other.contactStrengthResult, contactStrengthResult) ||
                other.contactStrengthResult == contactStrengthResult) &&
            (identical(other.rfdResult, rfdResult) ||
                other.rfdResult == rfdResult) &&
            (identical(other.sustainDurationResult, sustainDurationResult) ||
                other.sustainDurationResult == sustainDurationResult) &&
            (identical(other.classificationResult, classificationResult) ||
                other.classificationResult == classificationResult) &&
            (identical(other.holdTime, holdTime) ||
                other.holdTime == holdTime));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      pullNumber,
      hand,
      const DeepCollectionEquality().hash(_dataPoints),
      maxForce,
      avgForce,
      durationMs,
      startTimestampMs,
      endTimestampMs,
      sustainableForceResult,
      contactStrengthResult,
      rfdResult,
      sustainDurationResult,
      classificationResult,
      holdTime);

  /// Create a copy of PullEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PullEntityImplCopyWith<_$PullEntityImpl> get copyWith =>
      __$$PullEntityImplCopyWithImpl<_$PullEntityImpl>(this, _$identity);
}

abstract class _PullEntity extends PullEntity {
  const factory _PullEntity(
      {required final int pullNumber,
      required final HandSelection hand,
      required final List<TemporalForceData> dataPoints,
      required final double maxForce,
      required final double avgForce,
      required final double durationMs,
      required final double startTimestampMs,
      required final double endTimestampMs,
      final SustainableForceResult? sustainableForceResult,
      final ContactStrengthResult? contactStrengthResult,
      final RfdResult? rfdResult,
      final SustainDurationResult? sustainDurationResult,
      final PullClassificationResult? classificationResult,
      final double? holdTime}) = _$PullEntityImpl;
  const _PullEntity._() : super._();

  /// Sequential index of this pull in the session (1-based)
  @override
  int get pullNumber;

  /// Hand used for this pull
  @override
  HandSelection get hand;

  /// All temporal data points for this pull
  @override
  List<TemporalForceData> get dataPoints;

  /// Maximum force achieved during this pull
  @override
  double get maxForce;

  /// Average force during this pull (excluding zeros)
  @override
  double get avgForce;

  /// Duration of the pull in milliseconds
  @override
  double get durationMs;

  /// Start timestamp relative to session start
  @override
  double get startTimestampMs;

  /// End timestamp relative to session start
  @override
  double get endTimestampMs;

  /// Sustainable force analysis (calculated for current window)
  @override
  SustainableForceResult? get sustainableForceResult;

  /// Contact Strength (Early RFD at 100ms/200ms)
  @override
  ContactStrengthResult? get contactStrengthResult;

  /// Rate of Force Development analysis (Rising phase 70%-100%)
  @override
  RfdResult? get rfdResult;

  /// Sustain duration analysis (time above 90% of peak)
  @override
  SustainDurationResult? get sustainDurationResult;

  /// Pull classification result
  @override
  PullClassificationResult? get classificationResult;

  /// Hold time above 80% of peak (seconds)
  @override
  double? get holdTime;

  /// Create a copy of PullEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PullEntityImplCopyWith<_$PullEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
