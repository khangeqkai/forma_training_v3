// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'temporal_force_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

TemporalForceData _$TemporalForceDataFromJson(Map<String, dynamic> json) {
  return _TemporalForceData.fromJson(json);
}

/// @nodoc
mixin _$TemporalForceData {
  double get timestampMs => throw _privateConstructorUsedError;
  HandSelection get hand => throw _privateConstructorUsedError;
  double get force => throw _privateConstructorUsedError;

  /// Serializes this TemporalForceData to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TemporalForceData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TemporalForceDataCopyWith<TemporalForceData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TemporalForceDataCopyWith<$Res> {
  factory $TemporalForceDataCopyWith(
          TemporalForceData value, $Res Function(TemporalForceData) then) =
      _$TemporalForceDataCopyWithImpl<$Res, TemporalForceData>;
  @useResult
  $Res call({double timestampMs, HandSelection hand, double force});
}

/// @nodoc
class _$TemporalForceDataCopyWithImpl<$Res, $Val extends TemporalForceData>
    implements $TemporalForceDataCopyWith<$Res> {
  _$TemporalForceDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TemporalForceData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? timestampMs = null,
    Object? hand = null,
    Object? force = null,
  }) {
    return _then(_value.copyWith(
      timestampMs: null == timestampMs
          ? _value.timestampMs
          : timestampMs // ignore: cast_nullable_to_non_nullable
              as double,
      hand: null == hand
          ? _value.hand
          : hand // ignore: cast_nullable_to_non_nullable
              as HandSelection,
      force: null == force
          ? _value.force
          : force // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TemporalForceDataImplCopyWith<$Res>
    implements $TemporalForceDataCopyWith<$Res> {
  factory _$$TemporalForceDataImplCopyWith(_$TemporalForceDataImpl value,
          $Res Function(_$TemporalForceDataImpl) then) =
      __$$TemporalForceDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({double timestampMs, HandSelection hand, double force});
}

/// @nodoc
class __$$TemporalForceDataImplCopyWithImpl<$Res>
    extends _$TemporalForceDataCopyWithImpl<$Res, _$TemporalForceDataImpl>
    implements _$$TemporalForceDataImplCopyWith<$Res> {
  __$$TemporalForceDataImplCopyWithImpl(_$TemporalForceDataImpl _value,
      $Res Function(_$TemporalForceDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of TemporalForceData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? timestampMs = null,
    Object? hand = null,
    Object? force = null,
  }) {
    return _then(_$TemporalForceDataImpl(
      timestampMs: null == timestampMs
          ? _value.timestampMs
          : timestampMs // ignore: cast_nullable_to_non_nullable
              as double,
      hand: null == hand
          ? _value.hand
          : hand // ignore: cast_nullable_to_non_nullable
              as HandSelection,
      force: null == force
          ? _value.force
          : force // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TemporalForceDataImpl implements _TemporalForceData {
  const _$TemporalForceDataImpl(
      {required this.timestampMs, required this.hand, required this.force});

  factory _$TemporalForceDataImpl.fromJson(Map<String, dynamic> json) =>
      _$$TemporalForceDataImplFromJson(json);

  @override
  final double timestampMs;
  @override
  final HandSelection hand;
  @override
  final double force;

  @override
  String toString() {
    return 'TemporalForceData(timestampMs: $timestampMs, hand: $hand, force: $force)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TemporalForceDataImpl &&
            (identical(other.timestampMs, timestampMs) ||
                other.timestampMs == timestampMs) &&
            (identical(other.hand, hand) || other.hand == hand) &&
            (identical(other.force, force) || other.force == force));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, timestampMs, hand, force);

  /// Create a copy of TemporalForceData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TemporalForceDataImplCopyWith<_$TemporalForceDataImpl> get copyWith =>
      __$$TemporalForceDataImplCopyWithImpl<_$TemporalForceDataImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TemporalForceDataImplToJson(
      this,
    );
  }
}

abstract class _TemporalForceData implements TemporalForceData {
  const factory _TemporalForceData(
      {required final double timestampMs,
      required final HandSelection hand,
      required final double force}) = _$TemporalForceDataImpl;

  factory _TemporalForceData.fromJson(Map<String, dynamic> json) =
      _$TemporalForceDataImpl.fromJson;

  @override
  double get timestampMs;
  @override
  HandSelection get hand;
  @override
  double get force;

  /// Create a copy of TemporalForceData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TemporalForceDataImplCopyWith<_$TemporalForceDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RestPeriodData _$RestPeriodDataFromJson(Map<String, dynamic> json) {
  return _RestPeriodData.fromJson(json);
}

/// @nodoc
mixin _$RestPeriodData {
  int get durationSeconds => throw _privateConstructorUsedError;
  DateTime get startTime => throw _privateConstructorUsedError;
  DateTime get endTime => throw _privateConstructorUsedError;

  /// Serializes this RestPeriodData to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RestPeriodData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RestPeriodDataCopyWith<RestPeriodData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RestPeriodDataCopyWith<$Res> {
  factory $RestPeriodDataCopyWith(
          RestPeriodData value, $Res Function(RestPeriodData) then) =
      _$RestPeriodDataCopyWithImpl<$Res, RestPeriodData>;
  @useResult
  $Res call({int durationSeconds, DateTime startTime, DateTime endTime});
}

/// @nodoc
class _$RestPeriodDataCopyWithImpl<$Res, $Val extends RestPeriodData>
    implements $RestPeriodDataCopyWith<$Res> {
  _$RestPeriodDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RestPeriodData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? durationSeconds = null,
    Object? startTime = null,
    Object? endTime = null,
  }) {
    return _then(_value.copyWith(
      durationSeconds: null == durationSeconds
          ? _value.durationSeconds
          : durationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endTime: null == endTime
          ? _value.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RestPeriodDataImplCopyWith<$Res>
    implements $RestPeriodDataCopyWith<$Res> {
  factory _$$RestPeriodDataImplCopyWith(_$RestPeriodDataImpl value,
          $Res Function(_$RestPeriodDataImpl) then) =
      __$$RestPeriodDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int durationSeconds, DateTime startTime, DateTime endTime});
}

/// @nodoc
class __$$RestPeriodDataImplCopyWithImpl<$Res>
    extends _$RestPeriodDataCopyWithImpl<$Res, _$RestPeriodDataImpl>
    implements _$$RestPeriodDataImplCopyWith<$Res> {
  __$$RestPeriodDataImplCopyWithImpl(
      _$RestPeriodDataImpl _value, $Res Function(_$RestPeriodDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of RestPeriodData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? durationSeconds = null,
    Object? startTime = null,
    Object? endTime = null,
  }) {
    return _then(_$RestPeriodDataImpl(
      durationSeconds: null == durationSeconds
          ? _value.durationSeconds
          : durationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endTime: null == endTime
          ? _value.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RestPeriodDataImpl implements _RestPeriodData {
  const _$RestPeriodDataImpl(
      {required this.durationSeconds,
      required this.startTime,
      required this.endTime});

  factory _$RestPeriodDataImpl.fromJson(Map<String, dynamic> json) =>
      _$$RestPeriodDataImplFromJson(json);

  @override
  final int durationSeconds;
  @override
  final DateTime startTime;
  @override
  final DateTime endTime;

  @override
  String toString() {
    return 'RestPeriodData(durationSeconds: $durationSeconds, startTime: $startTime, endTime: $endTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RestPeriodDataImpl &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, durationSeconds, startTime, endTime);

  /// Create a copy of RestPeriodData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RestPeriodDataImplCopyWith<_$RestPeriodDataImpl> get copyWith =>
      __$$RestPeriodDataImplCopyWithImpl<_$RestPeriodDataImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RestPeriodDataImplToJson(
      this,
    );
  }
}

abstract class _RestPeriodData implements RestPeriodData {
  const factory _RestPeriodData(
      {required final int durationSeconds,
      required final DateTime startTime,
      required final DateTime endTime}) = _$RestPeriodDataImpl;

  factory _RestPeriodData.fromJson(Map<String, dynamic> json) =
      _$RestPeriodDataImpl.fromJson;

  @override
  int get durationSeconds;
  @override
  DateTime get startTime;
  @override
  DateTime get endTime;

  /// Create a copy of RestPeriodData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RestPeriodDataImplCopyWith<_$RestPeriodDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TemporalDataSummary _$TemporalDataSummaryFromJson(Map<String, dynamic> json) {
  return _TemporalDataSummary.fromJson(json);
}

/// @nodoc
mixin _$TemporalDataSummary {
  int get totalDataPoints => throw _privateConstructorUsedError;
  int get leftDataPoints => throw _privateConstructorUsedError;
  int get rightDataPoints => throw _privateConstructorUsedError;
  double? get maxLeft => throw _privateConstructorUsedError;
  double? get maxRight => throw _privateConstructorUsedError;
  double? get avgLeft => throw _privateConstructorUsedError;
  double? get avgRight => throw _privateConstructorUsedError;
  double get durationMs =>
      throw _privateConstructorUsedError; // NEW: Rest period analytics
  List<RestPeriodData> get restPeriods => throw _privateConstructorUsedError;
  int get totalRestSeconds => throw _privateConstructorUsedError;
  int get effortPeriods => throw _privateConstructorUsedError;

  /// Serializes this TemporalDataSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TemporalDataSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TemporalDataSummaryCopyWith<TemporalDataSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TemporalDataSummaryCopyWith<$Res> {
  factory $TemporalDataSummaryCopyWith(
          TemporalDataSummary value, $Res Function(TemporalDataSummary) then) =
      _$TemporalDataSummaryCopyWithImpl<$Res, TemporalDataSummary>;
  @useResult
  $Res call(
      {int totalDataPoints,
      int leftDataPoints,
      int rightDataPoints,
      double? maxLeft,
      double? maxRight,
      double? avgLeft,
      double? avgRight,
      double durationMs,
      List<RestPeriodData> restPeriods,
      int totalRestSeconds,
      int effortPeriods});
}

/// @nodoc
class _$TemporalDataSummaryCopyWithImpl<$Res, $Val extends TemporalDataSummary>
    implements $TemporalDataSummaryCopyWith<$Res> {
  _$TemporalDataSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TemporalDataSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalDataPoints = null,
    Object? leftDataPoints = null,
    Object? rightDataPoints = null,
    Object? maxLeft = freezed,
    Object? maxRight = freezed,
    Object? avgLeft = freezed,
    Object? avgRight = freezed,
    Object? durationMs = null,
    Object? restPeriods = null,
    Object? totalRestSeconds = null,
    Object? effortPeriods = null,
  }) {
    return _then(_value.copyWith(
      totalDataPoints: null == totalDataPoints
          ? _value.totalDataPoints
          : totalDataPoints // ignore: cast_nullable_to_non_nullable
              as int,
      leftDataPoints: null == leftDataPoints
          ? _value.leftDataPoints
          : leftDataPoints // ignore: cast_nullable_to_non_nullable
              as int,
      rightDataPoints: null == rightDataPoints
          ? _value.rightDataPoints
          : rightDataPoints // ignore: cast_nullable_to_non_nullable
              as int,
      maxLeft: freezed == maxLeft
          ? _value.maxLeft
          : maxLeft // ignore: cast_nullable_to_non_nullable
              as double?,
      maxRight: freezed == maxRight
          ? _value.maxRight
          : maxRight // ignore: cast_nullable_to_non_nullable
              as double?,
      avgLeft: freezed == avgLeft
          ? _value.avgLeft
          : avgLeft // ignore: cast_nullable_to_non_nullable
              as double?,
      avgRight: freezed == avgRight
          ? _value.avgRight
          : avgRight // ignore: cast_nullable_to_non_nullable
              as double?,
      durationMs: null == durationMs
          ? _value.durationMs
          : durationMs // ignore: cast_nullable_to_non_nullable
              as double,
      restPeriods: null == restPeriods
          ? _value.restPeriods
          : restPeriods // ignore: cast_nullable_to_non_nullable
              as List<RestPeriodData>,
      totalRestSeconds: null == totalRestSeconds
          ? _value.totalRestSeconds
          : totalRestSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      effortPeriods: null == effortPeriods
          ? _value.effortPeriods
          : effortPeriods // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TemporalDataSummaryImplCopyWith<$Res>
    implements $TemporalDataSummaryCopyWith<$Res> {
  factory _$$TemporalDataSummaryImplCopyWith(_$TemporalDataSummaryImpl value,
          $Res Function(_$TemporalDataSummaryImpl) then) =
      __$$TemporalDataSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int totalDataPoints,
      int leftDataPoints,
      int rightDataPoints,
      double? maxLeft,
      double? maxRight,
      double? avgLeft,
      double? avgRight,
      double durationMs,
      List<RestPeriodData> restPeriods,
      int totalRestSeconds,
      int effortPeriods});
}

/// @nodoc
class __$$TemporalDataSummaryImplCopyWithImpl<$Res>
    extends _$TemporalDataSummaryCopyWithImpl<$Res, _$TemporalDataSummaryImpl>
    implements _$$TemporalDataSummaryImplCopyWith<$Res> {
  __$$TemporalDataSummaryImplCopyWithImpl(_$TemporalDataSummaryImpl _value,
      $Res Function(_$TemporalDataSummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of TemporalDataSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalDataPoints = null,
    Object? leftDataPoints = null,
    Object? rightDataPoints = null,
    Object? maxLeft = freezed,
    Object? maxRight = freezed,
    Object? avgLeft = freezed,
    Object? avgRight = freezed,
    Object? durationMs = null,
    Object? restPeriods = null,
    Object? totalRestSeconds = null,
    Object? effortPeriods = null,
  }) {
    return _then(_$TemporalDataSummaryImpl(
      totalDataPoints: null == totalDataPoints
          ? _value.totalDataPoints
          : totalDataPoints // ignore: cast_nullable_to_non_nullable
              as int,
      leftDataPoints: null == leftDataPoints
          ? _value.leftDataPoints
          : leftDataPoints // ignore: cast_nullable_to_non_nullable
              as int,
      rightDataPoints: null == rightDataPoints
          ? _value.rightDataPoints
          : rightDataPoints // ignore: cast_nullable_to_non_nullable
              as int,
      maxLeft: freezed == maxLeft
          ? _value.maxLeft
          : maxLeft // ignore: cast_nullable_to_non_nullable
              as double?,
      maxRight: freezed == maxRight
          ? _value.maxRight
          : maxRight // ignore: cast_nullable_to_non_nullable
              as double?,
      avgLeft: freezed == avgLeft
          ? _value.avgLeft
          : avgLeft // ignore: cast_nullable_to_non_nullable
              as double?,
      avgRight: freezed == avgRight
          ? _value.avgRight
          : avgRight // ignore: cast_nullable_to_non_nullable
              as double?,
      durationMs: null == durationMs
          ? _value.durationMs
          : durationMs // ignore: cast_nullable_to_non_nullable
              as double,
      restPeriods: null == restPeriods
          ? _value._restPeriods
          : restPeriods // ignore: cast_nullable_to_non_nullable
              as List<RestPeriodData>,
      totalRestSeconds: null == totalRestSeconds
          ? _value.totalRestSeconds
          : totalRestSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      effortPeriods: null == effortPeriods
          ? _value.effortPeriods
          : effortPeriods // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TemporalDataSummaryImpl implements _TemporalDataSummary {
  const _$TemporalDataSummaryImpl(
      {required this.totalDataPoints,
      required this.leftDataPoints,
      required this.rightDataPoints,
      required this.maxLeft,
      required this.maxRight,
      required this.avgLeft,
      required this.avgRight,
      required this.durationMs,
      final List<RestPeriodData> restPeriods = const [],
      this.totalRestSeconds = 0,
      this.effortPeriods = 0})
      : _restPeriods = restPeriods;

  factory _$TemporalDataSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$TemporalDataSummaryImplFromJson(json);

  @override
  final int totalDataPoints;
  @override
  final int leftDataPoints;
  @override
  final int rightDataPoints;
  @override
  final double? maxLeft;
  @override
  final double? maxRight;
  @override
  final double? avgLeft;
  @override
  final double? avgRight;
  @override
  final double durationMs;
// NEW: Rest period analytics
  final List<RestPeriodData> _restPeriods;
// NEW: Rest period analytics
  @override
  @JsonKey()
  List<RestPeriodData> get restPeriods {
    if (_restPeriods is EqualUnmodifiableListView) return _restPeriods;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_restPeriods);
  }

  @override
  @JsonKey()
  final int totalRestSeconds;
  @override
  @JsonKey()
  final int effortPeriods;

  @override
  String toString() {
    return 'TemporalDataSummary(totalDataPoints: $totalDataPoints, leftDataPoints: $leftDataPoints, rightDataPoints: $rightDataPoints, maxLeft: $maxLeft, maxRight: $maxRight, avgLeft: $avgLeft, avgRight: $avgRight, durationMs: $durationMs, restPeriods: $restPeriods, totalRestSeconds: $totalRestSeconds, effortPeriods: $effortPeriods)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TemporalDataSummaryImpl &&
            (identical(other.totalDataPoints, totalDataPoints) ||
                other.totalDataPoints == totalDataPoints) &&
            (identical(other.leftDataPoints, leftDataPoints) ||
                other.leftDataPoints == leftDataPoints) &&
            (identical(other.rightDataPoints, rightDataPoints) ||
                other.rightDataPoints == rightDataPoints) &&
            (identical(other.maxLeft, maxLeft) || other.maxLeft == maxLeft) &&
            (identical(other.maxRight, maxRight) ||
                other.maxRight == maxRight) &&
            (identical(other.avgLeft, avgLeft) || other.avgLeft == avgLeft) &&
            (identical(other.avgRight, avgRight) ||
                other.avgRight == avgRight) &&
            (identical(other.durationMs, durationMs) ||
                other.durationMs == durationMs) &&
            const DeepCollectionEquality()
                .equals(other._restPeriods, _restPeriods) &&
            (identical(other.totalRestSeconds, totalRestSeconds) ||
                other.totalRestSeconds == totalRestSeconds) &&
            (identical(other.effortPeriods, effortPeriods) ||
                other.effortPeriods == effortPeriods));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      totalDataPoints,
      leftDataPoints,
      rightDataPoints,
      maxLeft,
      maxRight,
      avgLeft,
      avgRight,
      durationMs,
      const DeepCollectionEquality().hash(_restPeriods),
      totalRestSeconds,
      effortPeriods);

  /// Create a copy of TemporalDataSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TemporalDataSummaryImplCopyWith<_$TemporalDataSummaryImpl> get copyWith =>
      __$$TemporalDataSummaryImplCopyWithImpl<_$TemporalDataSummaryImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TemporalDataSummaryImplToJson(
      this,
    );
  }
}

abstract class _TemporalDataSummary implements TemporalDataSummary {
  const factory _TemporalDataSummary(
      {required final int totalDataPoints,
      required final int leftDataPoints,
      required final int rightDataPoints,
      required final double? maxLeft,
      required final double? maxRight,
      required final double? avgLeft,
      required final double? avgRight,
      required final double durationMs,
      final List<RestPeriodData> restPeriods,
      final int totalRestSeconds,
      final int effortPeriods}) = _$TemporalDataSummaryImpl;

  factory _TemporalDataSummary.fromJson(Map<String, dynamic> json) =
      _$TemporalDataSummaryImpl.fromJson;

  @override
  int get totalDataPoints;
  @override
  int get leftDataPoints;
  @override
  int get rightDataPoints;
  @override
  double? get maxLeft;
  @override
  double? get maxRight;
  @override
  double? get avgLeft;
  @override
  double? get avgRight;
  @override
  double get durationMs; // NEW: Rest period analytics
  @override
  List<RestPeriodData> get restPeriods;
  @override
  int get totalRestSeconds;
  @override
  int get effortPeriods;

  /// Create a copy of TemporalDataSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TemporalDataSummaryImplCopyWith<_$TemporalDataSummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
