// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_usage_chart_data_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$DeviceUsageDistribution {
  String get deviceId => throw _privateConstructorUsedError;
  String get deviceName => throw _privateConstructorUsedError;
  Color get deviceColor => throw _privateConstructorUsedError;
  int get sessionCount => throw _privateConstructorUsedError;

  /// Create a copy of DeviceUsageDistribution
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DeviceUsageDistributionCopyWith<DeviceUsageDistribution> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DeviceUsageDistributionCopyWith<$Res> {
  factory $DeviceUsageDistributionCopyWith(DeviceUsageDistribution value,
          $Res Function(DeviceUsageDistribution) then) =
      _$DeviceUsageDistributionCopyWithImpl<$Res, DeviceUsageDistribution>;
  @useResult
  $Res call(
      {String deviceId,
      String deviceName,
      Color deviceColor,
      int sessionCount});
}

/// @nodoc
class _$DeviceUsageDistributionCopyWithImpl<$Res,
        $Val extends DeviceUsageDistribution>
    implements $DeviceUsageDistributionCopyWith<$Res> {
  _$DeviceUsageDistributionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DeviceUsageDistribution
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? deviceName = null,
    Object? deviceColor = null,
    Object? sessionCount = null,
  }) {
    return _then(_value.copyWith(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      deviceName: null == deviceName
          ? _value.deviceName
          : deviceName // ignore: cast_nullable_to_non_nullable
              as String,
      deviceColor: null == deviceColor
          ? _value.deviceColor
          : deviceColor // ignore: cast_nullable_to_non_nullable
              as Color,
      sessionCount: null == sessionCount
          ? _value.sessionCount
          : sessionCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DeviceUsageDistributionImplCopyWith<$Res>
    implements $DeviceUsageDistributionCopyWith<$Res> {
  factory _$$DeviceUsageDistributionImplCopyWith(
          _$DeviceUsageDistributionImpl value,
          $Res Function(_$DeviceUsageDistributionImpl) then) =
      __$$DeviceUsageDistributionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String deviceId,
      String deviceName,
      Color deviceColor,
      int sessionCount});
}

/// @nodoc
class __$$DeviceUsageDistributionImplCopyWithImpl<$Res>
    extends _$DeviceUsageDistributionCopyWithImpl<$Res,
        _$DeviceUsageDistributionImpl>
    implements _$$DeviceUsageDistributionImplCopyWith<$Res> {
  __$$DeviceUsageDistributionImplCopyWithImpl(
      _$DeviceUsageDistributionImpl _value,
      $Res Function(_$DeviceUsageDistributionImpl) _then)
      : super(_value, _then);

  /// Create a copy of DeviceUsageDistribution
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? deviceName = null,
    Object? deviceColor = null,
    Object? sessionCount = null,
  }) {
    return _then(_$DeviceUsageDistributionImpl(
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      deviceName: null == deviceName
          ? _value.deviceName
          : deviceName // ignore: cast_nullable_to_non_nullable
              as String,
      deviceColor: null == deviceColor
          ? _value.deviceColor
          : deviceColor // ignore: cast_nullable_to_non_nullable
              as Color,
      sessionCount: null == sessionCount
          ? _value.sessionCount
          : sessionCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$DeviceUsageDistributionImpl extends _DeviceUsageDistribution {
  const _$DeviceUsageDistributionImpl(
      {required this.deviceId,
      required this.deviceName,
      required this.deviceColor,
      required this.sessionCount})
      : super._();

  @override
  final String deviceId;
  @override
  final String deviceName;
  @override
  final Color deviceColor;
  @override
  final int sessionCount;

  @override
  String toString() {
    return 'DeviceUsageDistribution(deviceId: $deviceId, deviceName: $deviceName, deviceColor: $deviceColor, sessionCount: $sessionCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DeviceUsageDistributionImpl &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.deviceName, deviceName) ||
                other.deviceName == deviceName) &&
            (identical(other.deviceColor, deviceColor) ||
                other.deviceColor == deviceColor) &&
            (identical(other.sessionCount, sessionCount) ||
                other.sessionCount == sessionCount));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, deviceId, deviceName, deviceColor, sessionCount);

  /// Create a copy of DeviceUsageDistribution
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DeviceUsageDistributionImplCopyWith<_$DeviceUsageDistributionImpl>
      get copyWith => __$$DeviceUsageDistributionImplCopyWithImpl<
          _$DeviceUsageDistributionImpl>(this, _$identity);
}

abstract class _DeviceUsageDistribution extends DeviceUsageDistribution {
  const factory _DeviceUsageDistribution(
      {required final String deviceId,
      required final String deviceName,
      required final Color deviceColor,
      required final int sessionCount}) = _$DeviceUsageDistributionImpl;
  const _DeviceUsageDistribution._() : super._();

  @override
  String get deviceId;
  @override
  String get deviceName;
  @override
  Color get deviceColor;
  @override
  int get sessionCount;

  /// Create a copy of DeviceUsageDistribution
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DeviceUsageDistributionImplCopyWith<_$DeviceUsageDistributionImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DeviceUsageChartDataEntity {
  List<DeviceUsageDistribution> get distribution =>
      throw _privateConstructorUsedError;
  int get totalSessions => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;
  DeviceUsageDateRange get dateRange => throw _privateConstructorUsedError;

  /// Create a copy of DeviceUsageChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DeviceUsageChartDataEntityCopyWith<DeviceUsageChartDataEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DeviceUsageChartDataEntityCopyWith<$Res> {
  factory $DeviceUsageChartDataEntityCopyWith(DeviceUsageChartDataEntity value,
          $Res Function(DeviceUsageChartDataEntity) then) =
      _$DeviceUsageChartDataEntityCopyWithImpl<$Res,
          DeviceUsageChartDataEntity>;
  @useResult
  $Res call(
      {List<DeviceUsageDistribution> distribution,
      int totalSessions,
      DateTime startDate,
      DateTime endDate,
      DeviceUsageDateRange dateRange});
}

/// @nodoc
class _$DeviceUsageChartDataEntityCopyWithImpl<$Res,
        $Val extends DeviceUsageChartDataEntity>
    implements $DeviceUsageChartDataEntityCopyWith<$Res> {
  _$DeviceUsageChartDataEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DeviceUsageChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? distribution = null,
    Object? totalSessions = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? dateRange = null,
  }) {
    return _then(_value.copyWith(
      distribution: null == distribution
          ? _value.distribution
          : distribution // ignore: cast_nullable_to_non_nullable
              as List<DeviceUsageDistribution>,
      totalSessions: null == totalSessions
          ? _value.totalSessions
          : totalSessions // ignore: cast_nullable_to_non_nullable
              as int,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      dateRange: null == dateRange
          ? _value.dateRange
          : dateRange // ignore: cast_nullable_to_non_nullable
              as DeviceUsageDateRange,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DeviceUsageChartDataEntityImplCopyWith<$Res>
    implements $DeviceUsageChartDataEntityCopyWith<$Res> {
  factory _$$DeviceUsageChartDataEntityImplCopyWith(
          _$DeviceUsageChartDataEntityImpl value,
          $Res Function(_$DeviceUsageChartDataEntityImpl) then) =
      __$$DeviceUsageChartDataEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<DeviceUsageDistribution> distribution,
      int totalSessions,
      DateTime startDate,
      DateTime endDate,
      DeviceUsageDateRange dateRange});
}

/// @nodoc
class __$$DeviceUsageChartDataEntityImplCopyWithImpl<$Res>
    extends _$DeviceUsageChartDataEntityCopyWithImpl<$Res,
        _$DeviceUsageChartDataEntityImpl>
    implements _$$DeviceUsageChartDataEntityImplCopyWith<$Res> {
  __$$DeviceUsageChartDataEntityImplCopyWithImpl(
      _$DeviceUsageChartDataEntityImpl _value,
      $Res Function(_$DeviceUsageChartDataEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of DeviceUsageChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? distribution = null,
    Object? totalSessions = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? dateRange = null,
  }) {
    return _then(_$DeviceUsageChartDataEntityImpl(
      distribution: null == distribution
          ? _value._distribution
          : distribution // ignore: cast_nullable_to_non_nullable
              as List<DeviceUsageDistribution>,
      totalSessions: null == totalSessions
          ? _value.totalSessions
          : totalSessions // ignore: cast_nullable_to_non_nullable
              as int,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      dateRange: null == dateRange
          ? _value.dateRange
          : dateRange // ignore: cast_nullable_to_non_nullable
              as DeviceUsageDateRange,
    ));
  }
}

/// @nodoc

class _$DeviceUsageChartDataEntityImpl extends _DeviceUsageChartDataEntity {
  const _$DeviceUsageChartDataEntityImpl(
      {required final List<DeviceUsageDistribution> distribution,
      required this.totalSessions,
      required this.startDate,
      required this.endDate,
      required this.dateRange})
      : _distribution = distribution,
        super._();

  final List<DeviceUsageDistribution> _distribution;
  @override
  List<DeviceUsageDistribution> get distribution {
    if (_distribution is EqualUnmodifiableListView) return _distribution;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_distribution);
  }

  @override
  final int totalSessions;
  @override
  final DateTime startDate;
  @override
  final DateTime endDate;
  @override
  final DeviceUsageDateRange dateRange;

  @override
  String toString() {
    return 'DeviceUsageChartDataEntity(distribution: $distribution, totalSessions: $totalSessions, startDate: $startDate, endDate: $endDate, dateRange: $dateRange)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DeviceUsageChartDataEntityImpl &&
            const DeepCollectionEquality()
                .equals(other._distribution, _distribution) &&
            (identical(other.totalSessions, totalSessions) ||
                other.totalSessions == totalSessions) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.dateRange, dateRange) ||
                other.dateRange == dateRange));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_distribution),
      totalSessions,
      startDate,
      endDate,
      dateRange);

  /// Create a copy of DeviceUsageChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DeviceUsageChartDataEntityImplCopyWith<_$DeviceUsageChartDataEntityImpl>
      get copyWith => __$$DeviceUsageChartDataEntityImplCopyWithImpl<
          _$DeviceUsageChartDataEntityImpl>(this, _$identity);
}

abstract class _DeviceUsageChartDataEntity extends DeviceUsageChartDataEntity {
  const factory _DeviceUsageChartDataEntity(
          {required final List<DeviceUsageDistribution> distribution,
          required final int totalSessions,
          required final DateTime startDate,
          required final DateTime endDate,
          required final DeviceUsageDateRange dateRange}) =
      _$DeviceUsageChartDataEntityImpl;
  const _DeviceUsageChartDataEntity._() : super._();

  @override
  List<DeviceUsageDistribution> get distribution;
  @override
  int get totalSessions;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;
  @override
  DeviceUsageDateRange get dateRange;

  /// Create a copy of DeviceUsageChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DeviceUsageChartDataEntityImplCopyWith<_$DeviceUsageChartDataEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
