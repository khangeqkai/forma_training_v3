// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'max_pull_chart_data_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$MaxPullChartDataEntity {
  List<MaxPullChartPointEntity> get dataPoints =>
      throw _privateConstructorUsedError;
  List<MaxPullDeviceGroupEntity> get deviceGroups =>
      throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;

  /// Create a copy of MaxPullChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MaxPullChartDataEntityCopyWith<MaxPullChartDataEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MaxPullChartDataEntityCopyWith<$Res> {
  factory $MaxPullChartDataEntityCopyWith(MaxPullChartDataEntity value,
          $Res Function(MaxPullChartDataEntity) then) =
      _$MaxPullChartDataEntityCopyWithImpl<$Res, MaxPullChartDataEntity>;
  @useResult
  $Res call(
      {List<MaxPullChartPointEntity> dataPoints,
      List<MaxPullDeviceGroupEntity> deviceGroups,
      DateTime startDate,
      DateTime endDate});
}

/// @nodoc
class _$MaxPullChartDataEntityCopyWithImpl<$Res,
        $Val extends MaxPullChartDataEntity>
    implements $MaxPullChartDataEntityCopyWith<$Res> {
  _$MaxPullChartDataEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MaxPullChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dataPoints = null,
    Object? deviceGroups = null,
    Object? startDate = null,
    Object? endDate = null,
  }) {
    return _then(_value.copyWith(
      dataPoints: null == dataPoints
          ? _value.dataPoints
          : dataPoints // ignore: cast_nullable_to_non_nullable
              as List<MaxPullChartPointEntity>,
      deviceGroups: null == deviceGroups
          ? _value.deviceGroups
          : deviceGroups // ignore: cast_nullable_to_non_nullable
              as List<MaxPullDeviceGroupEntity>,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MaxPullChartDataEntityImplCopyWith<$Res>
    implements $MaxPullChartDataEntityCopyWith<$Res> {
  factory _$$MaxPullChartDataEntityImplCopyWith(
          _$MaxPullChartDataEntityImpl value,
          $Res Function(_$MaxPullChartDataEntityImpl) then) =
      __$$MaxPullChartDataEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<MaxPullChartPointEntity> dataPoints,
      List<MaxPullDeviceGroupEntity> deviceGroups,
      DateTime startDate,
      DateTime endDate});
}

/// @nodoc
class __$$MaxPullChartDataEntityImplCopyWithImpl<$Res>
    extends _$MaxPullChartDataEntityCopyWithImpl<$Res,
        _$MaxPullChartDataEntityImpl>
    implements _$$MaxPullChartDataEntityImplCopyWith<$Res> {
  __$$MaxPullChartDataEntityImplCopyWithImpl(
      _$MaxPullChartDataEntityImpl _value,
      $Res Function(_$MaxPullChartDataEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of MaxPullChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dataPoints = null,
    Object? deviceGroups = null,
    Object? startDate = null,
    Object? endDate = null,
  }) {
    return _then(_$MaxPullChartDataEntityImpl(
      dataPoints: null == dataPoints
          ? _value._dataPoints
          : dataPoints // ignore: cast_nullable_to_non_nullable
              as List<MaxPullChartPointEntity>,
      deviceGroups: null == deviceGroups
          ? _value._deviceGroups
          : deviceGroups // ignore: cast_nullable_to_non_nullable
              as List<MaxPullDeviceGroupEntity>,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$MaxPullChartDataEntityImpl extends _MaxPullChartDataEntity {
  const _$MaxPullChartDataEntityImpl(
      {required final List<MaxPullChartPointEntity> dataPoints,
      required final List<MaxPullDeviceGroupEntity> deviceGroups,
      required this.startDate,
      required this.endDate})
      : _dataPoints = dataPoints,
        _deviceGroups = deviceGroups,
        super._();

  final List<MaxPullChartPointEntity> _dataPoints;
  @override
  List<MaxPullChartPointEntity> get dataPoints {
    if (_dataPoints is EqualUnmodifiableListView) return _dataPoints;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dataPoints);
  }

  final List<MaxPullDeviceGroupEntity> _deviceGroups;
  @override
  List<MaxPullDeviceGroupEntity> get deviceGroups {
    if (_deviceGroups is EqualUnmodifiableListView) return _deviceGroups;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_deviceGroups);
  }

  @override
  final DateTime startDate;
  @override
  final DateTime endDate;

  @override
  String toString() {
    return 'MaxPullChartDataEntity(dataPoints: $dataPoints, deviceGroups: $deviceGroups, startDate: $startDate, endDate: $endDate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MaxPullChartDataEntityImpl &&
            const DeepCollectionEquality()
                .equals(other._dataPoints, _dataPoints) &&
            const DeepCollectionEquality()
                .equals(other._deviceGroups, _deviceGroups) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_dataPoints),
      const DeepCollectionEquality().hash(_deviceGroups),
      startDate,
      endDate);

  /// Create a copy of MaxPullChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MaxPullChartDataEntityImplCopyWith<_$MaxPullChartDataEntityImpl>
      get copyWith => __$$MaxPullChartDataEntityImplCopyWithImpl<
          _$MaxPullChartDataEntityImpl>(this, _$identity);
}

abstract class _MaxPullChartDataEntity extends MaxPullChartDataEntity {
  const factory _MaxPullChartDataEntity(
      {required final List<MaxPullChartPointEntity> dataPoints,
      required final List<MaxPullDeviceGroupEntity> deviceGroups,
      required final DateTime startDate,
      required final DateTime endDate}) = _$MaxPullChartDataEntityImpl;
  const _MaxPullChartDataEntity._() : super._();

  @override
  List<MaxPullChartPointEntity> get dataPoints;
  @override
  List<MaxPullDeviceGroupEntity> get deviceGroups;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;

  /// Create a copy of MaxPullChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MaxPullChartDataEntityImplCopyWith<_$MaxPullChartDataEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$MaxPullChartPointEntity {
  DateTime get date => throw _privateConstructorUsedError;
  String get deviceId => throw _privateConstructorUsedError;
  String get deviceName => throw _privateConstructorUsedError;
  double get maxPullLeft => throw _privateConstructorUsedError;
  double get maxPullRight => throw _privateConstructorUsedError;
  Color get deviceColor => throw _privateConstructorUsedError;

  /// Body weight saved with the day's strongest test (the test with the
  /// highest best-hand max); null when that test has none.
  double? get bodyWeightKg => throw _privateConstructorUsedError;

  /// Notes written on the day's tests, oldest first.
  List<MaxPullNoteEntity> get notes => throw _privateConstructorUsedError;

  /// Create a copy of MaxPullChartPointEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MaxPullChartPointEntityCopyWith<MaxPullChartPointEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MaxPullChartPointEntityCopyWith<$Res> {
  factory $MaxPullChartPointEntityCopyWith(MaxPullChartPointEntity value,
          $Res Function(MaxPullChartPointEntity) then) =
      _$MaxPullChartPointEntityCopyWithImpl<$Res, MaxPullChartPointEntity>;
  @useResult
  $Res call(
      {DateTime date,
      String deviceId,
      String deviceName,
      double maxPullLeft,
      double maxPullRight,
      Color deviceColor,
      double? bodyWeightKg,
      List<MaxPullNoteEntity> notes});
}

/// @nodoc
class _$MaxPullChartPointEntityCopyWithImpl<$Res,
        $Val extends MaxPullChartPointEntity>
    implements $MaxPullChartPointEntityCopyWith<$Res> {
  _$MaxPullChartPointEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MaxPullChartPointEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? deviceId = null,
    Object? deviceName = null,
    Object? maxPullLeft = null,
    Object? maxPullRight = null,
    Object? deviceColor = null,
    Object? bodyWeightKg = freezed,
    Object? notes = null,
  }) {
    return _then(_value.copyWith(
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      deviceName: null == deviceName
          ? _value.deviceName
          : deviceName // ignore: cast_nullable_to_non_nullable
              as String,
      maxPullLeft: null == maxPullLeft
          ? _value.maxPullLeft
          : maxPullLeft // ignore: cast_nullable_to_non_nullable
              as double,
      maxPullRight: null == maxPullRight
          ? _value.maxPullRight
          : maxPullRight // ignore: cast_nullable_to_non_nullable
              as double,
      deviceColor: null == deviceColor
          ? _value.deviceColor
          : deviceColor // ignore: cast_nullable_to_non_nullable
              as Color,
      bodyWeightKg: freezed == bodyWeightKg
          ? _value.bodyWeightKg
          : bodyWeightKg // ignore: cast_nullable_to_non_nullable
              as double?,
      notes: null == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as List<MaxPullNoteEntity>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MaxPullChartPointEntityImplCopyWith<$Res>
    implements $MaxPullChartPointEntityCopyWith<$Res> {
  factory _$$MaxPullChartPointEntityImplCopyWith(
          _$MaxPullChartPointEntityImpl value,
          $Res Function(_$MaxPullChartPointEntityImpl) then) =
      __$$MaxPullChartPointEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {DateTime date,
      String deviceId,
      String deviceName,
      double maxPullLeft,
      double maxPullRight,
      Color deviceColor,
      double? bodyWeightKg,
      List<MaxPullNoteEntity> notes});
}

/// @nodoc
class __$$MaxPullChartPointEntityImplCopyWithImpl<$Res>
    extends _$MaxPullChartPointEntityCopyWithImpl<$Res,
        _$MaxPullChartPointEntityImpl>
    implements _$$MaxPullChartPointEntityImplCopyWith<$Res> {
  __$$MaxPullChartPointEntityImplCopyWithImpl(
      _$MaxPullChartPointEntityImpl _value,
      $Res Function(_$MaxPullChartPointEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of MaxPullChartPointEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? deviceId = null,
    Object? deviceName = null,
    Object? maxPullLeft = null,
    Object? maxPullRight = null,
    Object? deviceColor = null,
    Object? bodyWeightKg = freezed,
    Object? notes = null,
  }) {
    return _then(_$MaxPullChartPointEntityImpl(
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      deviceName: null == deviceName
          ? _value.deviceName
          : deviceName // ignore: cast_nullable_to_non_nullable
              as String,
      maxPullLeft: null == maxPullLeft
          ? _value.maxPullLeft
          : maxPullLeft // ignore: cast_nullable_to_non_nullable
              as double,
      maxPullRight: null == maxPullRight
          ? _value.maxPullRight
          : maxPullRight // ignore: cast_nullable_to_non_nullable
              as double,
      deviceColor: null == deviceColor
          ? _value.deviceColor
          : deviceColor // ignore: cast_nullable_to_non_nullable
              as Color,
      bodyWeightKg: freezed == bodyWeightKg
          ? _value.bodyWeightKg
          : bodyWeightKg // ignore: cast_nullable_to_non_nullable
              as double?,
      notes: null == notes
          ? _value._notes
          : notes // ignore: cast_nullable_to_non_nullable
              as List<MaxPullNoteEntity>,
    ));
  }
}

/// @nodoc

class _$MaxPullChartPointEntityImpl extends _MaxPullChartPointEntity {
  const _$MaxPullChartPointEntityImpl(
      {required this.date,
      required this.deviceId,
      required this.deviceName,
      required this.maxPullLeft,
      required this.maxPullRight,
      required this.deviceColor,
      this.bodyWeightKg,
      final List<MaxPullNoteEntity> notes = const []})
      : _notes = notes,
        super._();

  @override
  final DateTime date;
  @override
  final String deviceId;
  @override
  final String deviceName;
  @override
  final double maxPullLeft;
  @override
  final double maxPullRight;
  @override
  final Color deviceColor;

  /// Body weight saved with the day's strongest test (the test with the
  /// highest best-hand max); null when that test has none.
  @override
  final double? bodyWeightKg;

  /// Notes written on the day's tests, oldest first.
  final List<MaxPullNoteEntity> _notes;

  /// Notes written on the day's tests, oldest first.
  @override
  @JsonKey()
  List<MaxPullNoteEntity> get notes {
    if (_notes is EqualUnmodifiableListView) return _notes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_notes);
  }

  @override
  String toString() {
    return 'MaxPullChartPointEntity(date: $date, deviceId: $deviceId, deviceName: $deviceName, maxPullLeft: $maxPullLeft, maxPullRight: $maxPullRight, deviceColor: $deviceColor, bodyWeightKg: $bodyWeightKg, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MaxPullChartPointEntityImpl &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.deviceName, deviceName) ||
                other.deviceName == deviceName) &&
            (identical(other.maxPullLeft, maxPullLeft) ||
                other.maxPullLeft == maxPullLeft) &&
            (identical(other.maxPullRight, maxPullRight) ||
                other.maxPullRight == maxPullRight) &&
            (identical(other.deviceColor, deviceColor) ||
                other.deviceColor == deviceColor) &&
            (identical(other.bodyWeightKg, bodyWeightKg) ||
                other.bodyWeightKg == bodyWeightKg) &&
            const DeepCollectionEquality().equals(other._notes, _notes));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      date,
      deviceId,
      deviceName,
      maxPullLeft,
      maxPullRight,
      deviceColor,
      bodyWeightKg,
      const DeepCollectionEquality().hash(_notes));

  /// Create a copy of MaxPullChartPointEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MaxPullChartPointEntityImplCopyWith<_$MaxPullChartPointEntityImpl>
      get copyWith => __$$MaxPullChartPointEntityImplCopyWithImpl<
          _$MaxPullChartPointEntityImpl>(this, _$identity);
}

abstract class _MaxPullChartPointEntity extends MaxPullChartPointEntity {
  const factory _MaxPullChartPointEntity(
      {required final DateTime date,
      required final String deviceId,
      required final String deviceName,
      required final double maxPullLeft,
      required final double maxPullRight,
      required final Color deviceColor,
      final double? bodyWeightKg,
      final List<MaxPullNoteEntity> notes}) = _$MaxPullChartPointEntityImpl;
  const _MaxPullChartPointEntity._() : super._();

  @override
  DateTime get date;
  @override
  String get deviceId;
  @override
  String get deviceName;
  @override
  double get maxPullLeft;
  @override
  double get maxPullRight;
  @override
  Color get deviceColor;

  /// Body weight saved with the day's strongest test (the test with the
  /// highest best-hand max); null when that test has none.
  @override
  double? get bodyWeightKg;

  /// Notes written on the day's tests, oldest first.
  @override
  List<MaxPullNoteEntity> get notes;

  /// Create a copy of MaxPullChartPointEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MaxPullChartPointEntityImplCopyWith<_$MaxPullChartPointEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$MaxPullDeviceGroupEntity {
  String get deviceId => throw _privateConstructorUsedError;
  String get deviceName => throw _privateConstructorUsedError;
  Color get deviceColor => throw _privateConstructorUsedError;
  List<MaxPullChartPointEntity> get points =>
      throw _privateConstructorUsedError;

  /// Create a copy of MaxPullDeviceGroupEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MaxPullDeviceGroupEntityCopyWith<MaxPullDeviceGroupEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MaxPullDeviceGroupEntityCopyWith<$Res> {
  factory $MaxPullDeviceGroupEntityCopyWith(MaxPullDeviceGroupEntity value,
          $Res Function(MaxPullDeviceGroupEntity) then) =
      _$MaxPullDeviceGroupEntityCopyWithImpl<$Res, MaxPullDeviceGroupEntity>;
  @useResult
  $Res call(
      {String deviceId,
      String deviceName,
      Color deviceColor,
      List<MaxPullChartPointEntity> points});
}

/// @nodoc
class _$MaxPullDeviceGroupEntityCopyWithImpl<$Res,
        $Val extends MaxPullDeviceGroupEntity>
    implements $MaxPullDeviceGroupEntityCopyWith<$Res> {
  _$MaxPullDeviceGroupEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MaxPullDeviceGroupEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? deviceName = null,
    Object? deviceColor = null,
    Object? points = null,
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
      points: null == points
          ? _value.points
          : points // ignore: cast_nullable_to_non_nullable
              as List<MaxPullChartPointEntity>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MaxPullDeviceGroupEntityImplCopyWith<$Res>
    implements $MaxPullDeviceGroupEntityCopyWith<$Res> {
  factory _$$MaxPullDeviceGroupEntityImplCopyWith(
          _$MaxPullDeviceGroupEntityImpl value,
          $Res Function(_$MaxPullDeviceGroupEntityImpl) then) =
      __$$MaxPullDeviceGroupEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String deviceId,
      String deviceName,
      Color deviceColor,
      List<MaxPullChartPointEntity> points});
}

/// @nodoc
class __$$MaxPullDeviceGroupEntityImplCopyWithImpl<$Res>
    extends _$MaxPullDeviceGroupEntityCopyWithImpl<$Res,
        _$MaxPullDeviceGroupEntityImpl>
    implements _$$MaxPullDeviceGroupEntityImplCopyWith<$Res> {
  __$$MaxPullDeviceGroupEntityImplCopyWithImpl(
      _$MaxPullDeviceGroupEntityImpl _value,
      $Res Function(_$MaxPullDeviceGroupEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of MaxPullDeviceGroupEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? deviceName = null,
    Object? deviceColor = null,
    Object? points = null,
  }) {
    return _then(_$MaxPullDeviceGroupEntityImpl(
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
      points: null == points
          ? _value._points
          : points // ignore: cast_nullable_to_non_nullable
              as List<MaxPullChartPointEntity>,
    ));
  }
}

/// @nodoc

class _$MaxPullDeviceGroupEntityImpl extends _MaxPullDeviceGroupEntity {
  const _$MaxPullDeviceGroupEntityImpl(
      {required this.deviceId,
      required this.deviceName,
      required this.deviceColor,
      required final List<MaxPullChartPointEntity> points})
      : _points = points,
        super._();

  @override
  final String deviceId;
  @override
  final String deviceName;
  @override
  final Color deviceColor;
  final List<MaxPullChartPointEntity> _points;
  @override
  List<MaxPullChartPointEntity> get points {
    if (_points is EqualUnmodifiableListView) return _points;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_points);
  }

  @override
  String toString() {
    return 'MaxPullDeviceGroupEntity(deviceId: $deviceId, deviceName: $deviceName, deviceColor: $deviceColor, points: $points)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MaxPullDeviceGroupEntityImpl &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.deviceName, deviceName) ||
                other.deviceName == deviceName) &&
            (identical(other.deviceColor, deviceColor) ||
                other.deviceColor == deviceColor) &&
            const DeepCollectionEquality().equals(other._points, _points));
  }

  @override
  int get hashCode => Object.hash(runtimeType, deviceId, deviceName,
      deviceColor, const DeepCollectionEquality().hash(_points));

  /// Create a copy of MaxPullDeviceGroupEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MaxPullDeviceGroupEntityImplCopyWith<_$MaxPullDeviceGroupEntityImpl>
      get copyWith => __$$MaxPullDeviceGroupEntityImplCopyWithImpl<
          _$MaxPullDeviceGroupEntityImpl>(this, _$identity);
}

abstract class _MaxPullDeviceGroupEntity extends MaxPullDeviceGroupEntity {
  const factory _MaxPullDeviceGroupEntity(
          {required final String deviceId,
          required final String deviceName,
          required final Color deviceColor,
          required final List<MaxPullChartPointEntity> points}) =
      _$MaxPullDeviceGroupEntityImpl;
  const _MaxPullDeviceGroupEntity._() : super._();

  @override
  String get deviceId;
  @override
  String get deviceName;
  @override
  Color get deviceColor;
  @override
  List<MaxPullChartPointEntity> get points;

  /// Create a copy of MaxPullDeviceGroupEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MaxPullDeviceGroupEntityImplCopyWith<_$MaxPullDeviceGroupEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$MaxPullNoteEntity {
  String get sessionId => throw _privateConstructorUsedError;
  DateTime get takenAt => throw _privateConstructorUsedError;
  String get text => throw _privateConstructorUsedError;

  /// Create a copy of MaxPullNoteEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MaxPullNoteEntityCopyWith<MaxPullNoteEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MaxPullNoteEntityCopyWith<$Res> {
  factory $MaxPullNoteEntityCopyWith(
          MaxPullNoteEntity value, $Res Function(MaxPullNoteEntity) then) =
      _$MaxPullNoteEntityCopyWithImpl<$Res, MaxPullNoteEntity>;
  @useResult
  $Res call({String sessionId, DateTime takenAt, String text});
}

/// @nodoc
class _$MaxPullNoteEntityCopyWithImpl<$Res, $Val extends MaxPullNoteEntity>
    implements $MaxPullNoteEntityCopyWith<$Res> {
  _$MaxPullNoteEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MaxPullNoteEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? takenAt = null,
    Object? text = null,
  }) {
    return _then(_value.copyWith(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      takenAt: null == takenAt
          ? _value.takenAt
          : takenAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      text: null == text
          ? _value.text
          : text // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MaxPullNoteEntityImplCopyWith<$Res>
    implements $MaxPullNoteEntityCopyWith<$Res> {
  factory _$$MaxPullNoteEntityImplCopyWith(_$MaxPullNoteEntityImpl value,
          $Res Function(_$MaxPullNoteEntityImpl) then) =
      __$$MaxPullNoteEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String sessionId, DateTime takenAt, String text});
}

/// @nodoc
class __$$MaxPullNoteEntityImplCopyWithImpl<$Res>
    extends _$MaxPullNoteEntityCopyWithImpl<$Res, _$MaxPullNoteEntityImpl>
    implements _$$MaxPullNoteEntityImplCopyWith<$Res> {
  __$$MaxPullNoteEntityImplCopyWithImpl(_$MaxPullNoteEntityImpl _value,
      $Res Function(_$MaxPullNoteEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of MaxPullNoteEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? takenAt = null,
    Object? text = null,
  }) {
    return _then(_$MaxPullNoteEntityImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      takenAt: null == takenAt
          ? _value.takenAt
          : takenAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      text: null == text
          ? _value.text
          : text // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$MaxPullNoteEntityImpl implements _MaxPullNoteEntity {
  const _$MaxPullNoteEntityImpl(
      {required this.sessionId, required this.takenAt, required this.text});

  @override
  final String sessionId;
  @override
  final DateTime takenAt;
  @override
  final String text;

  @override
  String toString() {
    return 'MaxPullNoteEntity(sessionId: $sessionId, takenAt: $takenAt, text: $text)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MaxPullNoteEntityImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.takenAt, takenAt) || other.takenAt == takenAt) &&
            (identical(other.text, text) || other.text == text));
  }

  @override
  int get hashCode => Object.hash(runtimeType, sessionId, takenAt, text);

  /// Create a copy of MaxPullNoteEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MaxPullNoteEntityImplCopyWith<_$MaxPullNoteEntityImpl> get copyWith =>
      __$$MaxPullNoteEntityImplCopyWithImpl<_$MaxPullNoteEntityImpl>(
          this, _$identity);
}

abstract class _MaxPullNoteEntity implements MaxPullNoteEntity {
  const factory _MaxPullNoteEntity(
      {required final String sessionId,
      required final DateTime takenAt,
      required final String text}) = _$MaxPullNoteEntityImpl;

  @override
  String get sessionId;
  @override
  DateTime get takenAt;
  @override
  String get text;

  /// Create a copy of MaxPullNoteEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MaxPullNoteEntityImplCopyWith<_$MaxPullNoteEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
