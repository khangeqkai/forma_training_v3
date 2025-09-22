// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'seven_day_effort_stats_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$SevenDayEffortStatsEntity {
  List<DailyEffortDataPoint> get dailyEfforts =>
      throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;
  DateTime get lastUpdated => throw _privateConstructorUsedError;

  /// Create a copy of SevenDayEffortStatsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SevenDayEffortStatsEntityCopyWith<SevenDayEffortStatsEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SevenDayEffortStatsEntityCopyWith<$Res> {
  factory $SevenDayEffortStatsEntityCopyWith(SevenDayEffortStatsEntity value,
          $Res Function(SevenDayEffortStatsEntity) then) =
      _$SevenDayEffortStatsEntityCopyWithImpl<$Res, SevenDayEffortStatsEntity>;
  @useResult
  $Res call(
      {List<DailyEffortDataPoint> dailyEfforts,
      DateTime startDate,
      DateTime endDate,
      DateTime lastUpdated});
}

/// @nodoc
class _$SevenDayEffortStatsEntityCopyWithImpl<$Res,
        $Val extends SevenDayEffortStatsEntity>
    implements $SevenDayEffortStatsEntityCopyWith<$Res> {
  _$SevenDayEffortStatsEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SevenDayEffortStatsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dailyEfforts = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? lastUpdated = null,
  }) {
    return _then(_value.copyWith(
      dailyEfforts: null == dailyEfforts
          ? _value.dailyEfforts
          : dailyEfforts // ignore: cast_nullable_to_non_nullable
              as List<DailyEffortDataPoint>,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      lastUpdated: null == lastUpdated
          ? _value.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SevenDayEffortStatsEntityImplCopyWith<$Res>
    implements $SevenDayEffortStatsEntityCopyWith<$Res> {
  factory _$$SevenDayEffortStatsEntityImplCopyWith(
          _$SevenDayEffortStatsEntityImpl value,
          $Res Function(_$SevenDayEffortStatsEntityImpl) then) =
      __$$SevenDayEffortStatsEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<DailyEffortDataPoint> dailyEfforts,
      DateTime startDate,
      DateTime endDate,
      DateTime lastUpdated});
}

/// @nodoc
class __$$SevenDayEffortStatsEntityImplCopyWithImpl<$Res>
    extends _$SevenDayEffortStatsEntityCopyWithImpl<$Res,
        _$SevenDayEffortStatsEntityImpl>
    implements _$$SevenDayEffortStatsEntityImplCopyWith<$Res> {
  __$$SevenDayEffortStatsEntityImplCopyWithImpl(
      _$SevenDayEffortStatsEntityImpl _value,
      $Res Function(_$SevenDayEffortStatsEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of SevenDayEffortStatsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dailyEfforts = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? lastUpdated = null,
  }) {
    return _then(_$SevenDayEffortStatsEntityImpl(
      dailyEfforts: null == dailyEfforts
          ? _value._dailyEfforts
          : dailyEfforts // ignore: cast_nullable_to_non_nullable
              as List<DailyEffortDataPoint>,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      lastUpdated: null == lastUpdated
          ? _value.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$SevenDayEffortStatsEntityImpl extends _SevenDayEffortStatsEntity {
  const _$SevenDayEffortStatsEntityImpl(
      {required final List<DailyEffortDataPoint> dailyEfforts,
      required this.startDate,
      required this.endDate,
      required this.lastUpdated})
      : _dailyEfforts = dailyEfforts,
        super._();

  final List<DailyEffortDataPoint> _dailyEfforts;
  @override
  List<DailyEffortDataPoint> get dailyEfforts {
    if (_dailyEfforts is EqualUnmodifiableListView) return _dailyEfforts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dailyEfforts);
  }

  @override
  final DateTime startDate;
  @override
  final DateTime endDate;
  @override
  final DateTime lastUpdated;

  @override
  String toString() {
    return 'SevenDayEffortStatsEntity(dailyEfforts: $dailyEfforts, startDate: $startDate, endDate: $endDate, lastUpdated: $lastUpdated)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SevenDayEffortStatsEntityImpl &&
            const DeepCollectionEquality()
                .equals(other._dailyEfforts, _dailyEfforts) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.lastUpdated, lastUpdated) ||
                other.lastUpdated == lastUpdated));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_dailyEfforts),
      startDate,
      endDate,
      lastUpdated);

  /// Create a copy of SevenDayEffortStatsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SevenDayEffortStatsEntityImplCopyWith<_$SevenDayEffortStatsEntityImpl>
      get copyWith => __$$SevenDayEffortStatsEntityImplCopyWithImpl<
          _$SevenDayEffortStatsEntityImpl>(this, _$identity);
}

abstract class _SevenDayEffortStatsEntity extends SevenDayEffortStatsEntity {
  const factory _SevenDayEffortStatsEntity(
      {required final List<DailyEffortDataPoint> dailyEfforts,
      required final DateTime startDate,
      required final DateTime endDate,
      required final DateTime lastUpdated}) = _$SevenDayEffortStatsEntityImpl;
  const _SevenDayEffortStatsEntity._() : super._();

  @override
  List<DailyEffortDataPoint> get dailyEfforts;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;
  @override
  DateTime get lastUpdated;

  /// Create a copy of SevenDayEffortStatsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SevenDayEffortStatsEntityImplCopyWith<_$SevenDayEffortStatsEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DailyEffortDataPoint {
  DateTime get date => throw _privateConstructorUsedError;
  double get totalEffort =>
      throw _privateConstructorUsedError; // Combined left + right workload in kg
  int get sessionCount =>
      throw _privateConstructorUsedError; // Number of training sessions on this day
  double? get leftEffort =>
      throw _privateConstructorUsedError; // Optional left-hand effort breakdown
  double? get rightEffort => throw _privateConstructorUsedError;

  /// Create a copy of DailyEffortDataPoint
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DailyEffortDataPointCopyWith<DailyEffortDataPoint> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DailyEffortDataPointCopyWith<$Res> {
  factory $DailyEffortDataPointCopyWith(DailyEffortDataPoint value,
          $Res Function(DailyEffortDataPoint) then) =
      _$DailyEffortDataPointCopyWithImpl<$Res, DailyEffortDataPoint>;
  @useResult
  $Res call(
      {DateTime date,
      double totalEffort,
      int sessionCount,
      double? leftEffort,
      double? rightEffort});
}

/// @nodoc
class _$DailyEffortDataPointCopyWithImpl<$Res,
        $Val extends DailyEffortDataPoint>
    implements $DailyEffortDataPointCopyWith<$Res> {
  _$DailyEffortDataPointCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DailyEffortDataPoint
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? totalEffort = null,
    Object? sessionCount = null,
    Object? leftEffort = freezed,
    Object? rightEffort = freezed,
  }) {
    return _then(_value.copyWith(
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      totalEffort: null == totalEffort
          ? _value.totalEffort
          : totalEffort // ignore: cast_nullable_to_non_nullable
              as double,
      sessionCount: null == sessionCount
          ? _value.sessionCount
          : sessionCount // ignore: cast_nullable_to_non_nullable
              as int,
      leftEffort: freezed == leftEffort
          ? _value.leftEffort
          : leftEffort // ignore: cast_nullable_to_non_nullable
              as double?,
      rightEffort: freezed == rightEffort
          ? _value.rightEffort
          : rightEffort // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DailyEffortDataPointImplCopyWith<$Res>
    implements $DailyEffortDataPointCopyWith<$Res> {
  factory _$$DailyEffortDataPointImplCopyWith(_$DailyEffortDataPointImpl value,
          $Res Function(_$DailyEffortDataPointImpl) then) =
      __$$DailyEffortDataPointImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {DateTime date,
      double totalEffort,
      int sessionCount,
      double? leftEffort,
      double? rightEffort});
}

/// @nodoc
class __$$DailyEffortDataPointImplCopyWithImpl<$Res>
    extends _$DailyEffortDataPointCopyWithImpl<$Res, _$DailyEffortDataPointImpl>
    implements _$$DailyEffortDataPointImplCopyWith<$Res> {
  __$$DailyEffortDataPointImplCopyWithImpl(_$DailyEffortDataPointImpl _value,
      $Res Function(_$DailyEffortDataPointImpl) _then)
      : super(_value, _then);

  /// Create a copy of DailyEffortDataPoint
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? totalEffort = null,
    Object? sessionCount = null,
    Object? leftEffort = freezed,
    Object? rightEffort = freezed,
  }) {
    return _then(_$DailyEffortDataPointImpl(
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      totalEffort: null == totalEffort
          ? _value.totalEffort
          : totalEffort // ignore: cast_nullable_to_non_nullable
              as double,
      sessionCount: null == sessionCount
          ? _value.sessionCount
          : sessionCount // ignore: cast_nullable_to_non_nullable
              as int,
      leftEffort: freezed == leftEffort
          ? _value.leftEffort
          : leftEffort // ignore: cast_nullable_to_non_nullable
              as double?,
      rightEffort: freezed == rightEffort
          ? _value.rightEffort
          : rightEffort // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc

class _$DailyEffortDataPointImpl extends _DailyEffortDataPoint {
  const _$DailyEffortDataPointImpl(
      {required this.date,
      required this.totalEffort,
      required this.sessionCount,
      this.leftEffort,
      this.rightEffort})
      : super._();

  @override
  final DateTime date;
  @override
  final double totalEffort;
// Combined left + right workload in kg
  @override
  final int sessionCount;
// Number of training sessions on this day
  @override
  final double? leftEffort;
// Optional left-hand effort breakdown
  @override
  final double? rightEffort;

  @override
  String toString() {
    return 'DailyEffortDataPoint(date: $date, totalEffort: $totalEffort, sessionCount: $sessionCount, leftEffort: $leftEffort, rightEffort: $rightEffort)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DailyEffortDataPointImpl &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.totalEffort, totalEffort) ||
                other.totalEffort == totalEffort) &&
            (identical(other.sessionCount, sessionCount) ||
                other.sessionCount == sessionCount) &&
            (identical(other.leftEffort, leftEffort) ||
                other.leftEffort == leftEffort) &&
            (identical(other.rightEffort, rightEffort) ||
                other.rightEffort == rightEffort));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, date, totalEffort, sessionCount, leftEffort, rightEffort);

  /// Create a copy of DailyEffortDataPoint
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DailyEffortDataPointImplCopyWith<_$DailyEffortDataPointImpl>
      get copyWith =>
          __$$DailyEffortDataPointImplCopyWithImpl<_$DailyEffortDataPointImpl>(
              this, _$identity);
}

abstract class _DailyEffortDataPoint extends DailyEffortDataPoint {
  const factory _DailyEffortDataPoint(
      {required final DateTime date,
      required final double totalEffort,
      required final int sessionCount,
      final double? leftEffort,
      final double? rightEffort}) = _$DailyEffortDataPointImpl;
  const _DailyEffortDataPoint._() : super._();

  @override
  DateTime get date;
  @override
  double get totalEffort; // Combined left + right workload in kg
  @override
  int get sessionCount; // Number of training sessions on this day
  @override
  double? get leftEffort; // Optional left-hand effort breakdown
  @override
  double? get rightEffort;

  /// Create a copy of DailyEffortDataPoint
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DailyEffortDataPointImplCopyWith<_$DailyEffortDataPointImpl>
      get copyWith => throw _privateConstructorUsedError;
}
