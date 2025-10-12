// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'max_pull_chart_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

MaxPullChartDataModel _$MaxPullChartDataModelFromJson(
    Map<String, dynamic> json) {
  return _MaxPullChartDataModel.fromJson(json);
}

/// @nodoc
mixin _$MaxPullChartDataModel {
  List<MaxPullChartPointModel> get dataPoints =>
      throw _privateConstructorUsedError;
  List<MaxPullDeviceGroupModel> get deviceGroups =>
      throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;

  /// Serializes this MaxPullChartDataModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MaxPullChartDataModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MaxPullChartDataModelCopyWith<MaxPullChartDataModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MaxPullChartDataModelCopyWith<$Res> {
  factory $MaxPullChartDataModelCopyWith(MaxPullChartDataModel value,
          $Res Function(MaxPullChartDataModel) then) =
      _$MaxPullChartDataModelCopyWithImpl<$Res, MaxPullChartDataModel>;
  @useResult
  $Res call(
      {List<MaxPullChartPointModel> dataPoints,
      List<MaxPullDeviceGroupModel> deviceGroups,
      DateTime startDate,
      DateTime endDate});
}

/// @nodoc
class _$MaxPullChartDataModelCopyWithImpl<$Res,
        $Val extends MaxPullChartDataModel>
    implements $MaxPullChartDataModelCopyWith<$Res> {
  _$MaxPullChartDataModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MaxPullChartDataModel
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
              as List<MaxPullChartPointModel>,
      deviceGroups: null == deviceGroups
          ? _value.deviceGroups
          : deviceGroups // ignore: cast_nullable_to_non_nullable
              as List<MaxPullDeviceGroupModel>,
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
abstract class _$$MaxPullChartDataModelImplCopyWith<$Res>
    implements $MaxPullChartDataModelCopyWith<$Res> {
  factory _$$MaxPullChartDataModelImplCopyWith(
          _$MaxPullChartDataModelImpl value,
          $Res Function(_$MaxPullChartDataModelImpl) then) =
      __$$MaxPullChartDataModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<MaxPullChartPointModel> dataPoints,
      List<MaxPullDeviceGroupModel> deviceGroups,
      DateTime startDate,
      DateTime endDate});
}

/// @nodoc
class __$$MaxPullChartDataModelImplCopyWithImpl<$Res>
    extends _$MaxPullChartDataModelCopyWithImpl<$Res,
        _$MaxPullChartDataModelImpl>
    implements _$$MaxPullChartDataModelImplCopyWith<$Res> {
  __$$MaxPullChartDataModelImplCopyWithImpl(_$MaxPullChartDataModelImpl _value,
      $Res Function(_$MaxPullChartDataModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of MaxPullChartDataModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dataPoints = null,
    Object? deviceGroups = null,
    Object? startDate = null,
    Object? endDate = null,
  }) {
    return _then(_$MaxPullChartDataModelImpl(
      dataPoints: null == dataPoints
          ? _value._dataPoints
          : dataPoints // ignore: cast_nullable_to_non_nullable
              as List<MaxPullChartPointModel>,
      deviceGroups: null == deviceGroups
          ? _value._deviceGroups
          : deviceGroups // ignore: cast_nullable_to_non_nullable
              as List<MaxPullDeviceGroupModel>,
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
@JsonSerializable()
class _$MaxPullChartDataModelImpl implements _MaxPullChartDataModel {
  const _$MaxPullChartDataModelImpl(
      {required final List<MaxPullChartPointModel> dataPoints,
      required final List<MaxPullDeviceGroupModel> deviceGroups,
      required this.startDate,
      required this.endDate})
      : _dataPoints = dataPoints,
        _deviceGroups = deviceGroups;

  factory _$MaxPullChartDataModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$MaxPullChartDataModelImplFromJson(json);

  final List<MaxPullChartPointModel> _dataPoints;
  @override
  List<MaxPullChartPointModel> get dataPoints {
    if (_dataPoints is EqualUnmodifiableListView) return _dataPoints;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dataPoints);
  }

  final List<MaxPullDeviceGroupModel> _deviceGroups;
  @override
  List<MaxPullDeviceGroupModel> get deviceGroups {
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
    return 'MaxPullChartDataModel(dataPoints: $dataPoints, deviceGroups: $deviceGroups, startDate: $startDate, endDate: $endDate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MaxPullChartDataModelImpl &&
            const DeepCollectionEquality()
                .equals(other._dataPoints, _dataPoints) &&
            const DeepCollectionEquality()
                .equals(other._deviceGroups, _deviceGroups) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_dataPoints),
      const DeepCollectionEquality().hash(_deviceGroups),
      startDate,
      endDate);

  /// Create a copy of MaxPullChartDataModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MaxPullChartDataModelImplCopyWith<_$MaxPullChartDataModelImpl>
      get copyWith => __$$MaxPullChartDataModelImplCopyWithImpl<
          _$MaxPullChartDataModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MaxPullChartDataModelImplToJson(
      this,
    );
  }
}

abstract class _MaxPullChartDataModel implements MaxPullChartDataModel {
  const factory _MaxPullChartDataModel(
      {required final List<MaxPullChartPointModel> dataPoints,
      required final List<MaxPullDeviceGroupModel> deviceGroups,
      required final DateTime startDate,
      required final DateTime endDate}) = _$MaxPullChartDataModelImpl;

  factory _MaxPullChartDataModel.fromJson(Map<String, dynamic> json) =
      _$MaxPullChartDataModelImpl.fromJson;

  @override
  List<MaxPullChartPointModel> get dataPoints;
  @override
  List<MaxPullDeviceGroupModel> get deviceGroups;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;

  /// Create a copy of MaxPullChartDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MaxPullChartDataModelImplCopyWith<_$MaxPullChartDataModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

MaxPullChartPointModel _$MaxPullChartPointModelFromJson(
    Map<String, dynamic> json) {
  return _MaxPullChartPointModel.fromJson(json);
}

/// @nodoc
mixin _$MaxPullChartPointModel {
  DateTime get date => throw _privateConstructorUsedError;
  @JsonKey(name: 'device_id')
  String get deviceId => throw _privateConstructorUsedError;
  @JsonKey(name: 'device_name')
  String get deviceName => throw _privateConstructorUsedError;
  @JsonKey(name: 'max_pull_left')
  double get maxPullLeft => throw _privateConstructorUsedError;
  @JsonKey(name: 'max_pull_right')
  double get maxPullRight => throw _privateConstructorUsedError;
  @JsonKey(name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
  Color get deviceColor => throw _privateConstructorUsedError;

  /// Serializes this MaxPullChartPointModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MaxPullChartPointModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MaxPullChartPointModelCopyWith<MaxPullChartPointModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MaxPullChartPointModelCopyWith<$Res> {
  factory $MaxPullChartPointModelCopyWith(MaxPullChartPointModel value,
          $Res Function(MaxPullChartPointModel) then) =
      _$MaxPullChartPointModelCopyWithImpl<$Res, MaxPullChartPointModel>;
  @useResult
  $Res call(
      {DateTime date,
      @JsonKey(name: 'device_id') String deviceId,
      @JsonKey(name: 'device_name') String deviceName,
      @JsonKey(name: 'max_pull_left') double maxPullLeft,
      @JsonKey(name: 'max_pull_right') double maxPullRight,
      @JsonKey(
          name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
      Color deviceColor});
}

/// @nodoc
class _$MaxPullChartPointModelCopyWithImpl<$Res,
        $Val extends MaxPullChartPointModel>
    implements $MaxPullChartPointModelCopyWith<$Res> {
  _$MaxPullChartPointModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MaxPullChartPointModel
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
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MaxPullChartPointModelImplCopyWith<$Res>
    implements $MaxPullChartPointModelCopyWith<$Res> {
  factory _$$MaxPullChartPointModelImplCopyWith(
          _$MaxPullChartPointModelImpl value,
          $Res Function(_$MaxPullChartPointModelImpl) then) =
      __$$MaxPullChartPointModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {DateTime date,
      @JsonKey(name: 'device_id') String deviceId,
      @JsonKey(name: 'device_name') String deviceName,
      @JsonKey(name: 'max_pull_left') double maxPullLeft,
      @JsonKey(name: 'max_pull_right') double maxPullRight,
      @JsonKey(
          name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
      Color deviceColor});
}

/// @nodoc
class __$$MaxPullChartPointModelImplCopyWithImpl<$Res>
    extends _$MaxPullChartPointModelCopyWithImpl<$Res,
        _$MaxPullChartPointModelImpl>
    implements _$$MaxPullChartPointModelImplCopyWith<$Res> {
  __$$MaxPullChartPointModelImplCopyWithImpl(
      _$MaxPullChartPointModelImpl _value,
      $Res Function(_$MaxPullChartPointModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of MaxPullChartPointModel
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
  }) {
    return _then(_$MaxPullChartPointModelImpl(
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
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$MaxPullChartPointModelImpl implements _MaxPullChartPointModel {
  const _$MaxPullChartPointModelImpl(
      {required this.date,
      @JsonKey(name: 'device_id') required this.deviceId,
      @JsonKey(name: 'device_name') required this.deviceName,
      @JsonKey(name: 'max_pull_left') required this.maxPullLeft,
      @JsonKey(name: 'max_pull_right') required this.maxPullRight,
      @JsonKey(
          name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
      required this.deviceColor});

  factory _$MaxPullChartPointModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$MaxPullChartPointModelImplFromJson(json);

  @override
  final DateTime date;
  @override
  @JsonKey(name: 'device_id')
  final String deviceId;
  @override
  @JsonKey(name: 'device_name')
  final String deviceName;
  @override
  @JsonKey(name: 'max_pull_left')
  final double maxPullLeft;
  @override
  @JsonKey(name: 'max_pull_right')
  final double maxPullRight;
  @override
  @JsonKey(name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
  final Color deviceColor;

  @override
  String toString() {
    return 'MaxPullChartPointModel(date: $date, deviceId: $deviceId, deviceName: $deviceName, maxPullLeft: $maxPullLeft, maxPullRight: $maxPullRight, deviceColor: $deviceColor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MaxPullChartPointModelImpl &&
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
                other.deviceColor == deviceColor));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, date, deviceId, deviceName,
      maxPullLeft, maxPullRight, deviceColor);

  /// Create a copy of MaxPullChartPointModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MaxPullChartPointModelImplCopyWith<_$MaxPullChartPointModelImpl>
      get copyWith => __$$MaxPullChartPointModelImplCopyWithImpl<
          _$MaxPullChartPointModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MaxPullChartPointModelImplToJson(
      this,
    );
  }
}

abstract class _MaxPullChartPointModel implements MaxPullChartPointModel {
  const factory _MaxPullChartPointModel(
      {required final DateTime date,
      @JsonKey(name: 'device_id') required final String deviceId,
      @JsonKey(name: 'device_name') required final String deviceName,
      @JsonKey(name: 'max_pull_left') required final double maxPullLeft,
      @JsonKey(name: 'max_pull_right') required final double maxPullRight,
      @JsonKey(
          name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
      required final Color deviceColor}) = _$MaxPullChartPointModelImpl;

  factory _MaxPullChartPointModel.fromJson(Map<String, dynamic> json) =
      _$MaxPullChartPointModelImpl.fromJson;

  @override
  DateTime get date;
  @override
  @JsonKey(name: 'device_id')
  String get deviceId;
  @override
  @JsonKey(name: 'device_name')
  String get deviceName;
  @override
  @JsonKey(name: 'max_pull_left')
  double get maxPullLeft;
  @override
  @JsonKey(name: 'max_pull_right')
  double get maxPullRight;
  @override
  @JsonKey(name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
  Color get deviceColor;

  /// Create a copy of MaxPullChartPointModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MaxPullChartPointModelImplCopyWith<_$MaxPullChartPointModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

MaxPullDeviceGroupModel _$MaxPullDeviceGroupModelFromJson(
    Map<String, dynamic> json) {
  return _MaxPullDeviceGroupModel.fromJson(json);
}

/// @nodoc
mixin _$MaxPullDeviceGroupModel {
  @JsonKey(name: 'device_id')
  String get deviceId => throw _privateConstructorUsedError;
  @JsonKey(name: 'device_name')
  String get deviceName => throw _privateConstructorUsedError;
  @JsonKey(name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
  Color get deviceColor => throw _privateConstructorUsedError;
  List<MaxPullChartPointModel> get points => throw _privateConstructorUsedError;

  /// Serializes this MaxPullDeviceGroupModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MaxPullDeviceGroupModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MaxPullDeviceGroupModelCopyWith<MaxPullDeviceGroupModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MaxPullDeviceGroupModelCopyWith<$Res> {
  factory $MaxPullDeviceGroupModelCopyWith(MaxPullDeviceGroupModel value,
          $Res Function(MaxPullDeviceGroupModel) then) =
      _$MaxPullDeviceGroupModelCopyWithImpl<$Res, MaxPullDeviceGroupModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'device_id') String deviceId,
      @JsonKey(name: 'device_name') String deviceName,
      @JsonKey(
          name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
      Color deviceColor,
      List<MaxPullChartPointModel> points});
}

/// @nodoc
class _$MaxPullDeviceGroupModelCopyWithImpl<$Res,
        $Val extends MaxPullDeviceGroupModel>
    implements $MaxPullDeviceGroupModelCopyWith<$Res> {
  _$MaxPullDeviceGroupModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MaxPullDeviceGroupModel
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
              as List<MaxPullChartPointModel>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MaxPullDeviceGroupModelImplCopyWith<$Res>
    implements $MaxPullDeviceGroupModelCopyWith<$Res> {
  factory _$$MaxPullDeviceGroupModelImplCopyWith(
          _$MaxPullDeviceGroupModelImpl value,
          $Res Function(_$MaxPullDeviceGroupModelImpl) then) =
      __$$MaxPullDeviceGroupModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'device_id') String deviceId,
      @JsonKey(name: 'device_name') String deviceName,
      @JsonKey(
          name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
      Color deviceColor,
      List<MaxPullChartPointModel> points});
}

/// @nodoc
class __$$MaxPullDeviceGroupModelImplCopyWithImpl<$Res>
    extends _$MaxPullDeviceGroupModelCopyWithImpl<$Res,
        _$MaxPullDeviceGroupModelImpl>
    implements _$$MaxPullDeviceGroupModelImplCopyWith<$Res> {
  __$$MaxPullDeviceGroupModelImplCopyWithImpl(
      _$MaxPullDeviceGroupModelImpl _value,
      $Res Function(_$MaxPullDeviceGroupModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of MaxPullDeviceGroupModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deviceId = null,
    Object? deviceName = null,
    Object? deviceColor = null,
    Object? points = null,
  }) {
    return _then(_$MaxPullDeviceGroupModelImpl(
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
              as List<MaxPullChartPointModel>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$MaxPullDeviceGroupModelImpl implements _MaxPullDeviceGroupModel {
  const _$MaxPullDeviceGroupModelImpl(
      {@JsonKey(name: 'device_id') required this.deviceId,
      @JsonKey(name: 'device_name') required this.deviceName,
      @JsonKey(
          name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
      required this.deviceColor,
      required final List<MaxPullChartPointModel> points})
      : _points = points;

  factory _$MaxPullDeviceGroupModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$MaxPullDeviceGroupModelImplFromJson(json);

  @override
  @JsonKey(name: 'device_id')
  final String deviceId;
  @override
  @JsonKey(name: 'device_name')
  final String deviceName;
  @override
  @JsonKey(name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
  final Color deviceColor;
  final List<MaxPullChartPointModel> _points;
  @override
  List<MaxPullChartPointModel> get points {
    if (_points is EqualUnmodifiableListView) return _points;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_points);
  }

  @override
  String toString() {
    return 'MaxPullDeviceGroupModel(deviceId: $deviceId, deviceName: $deviceName, deviceColor: $deviceColor, points: $points)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MaxPullDeviceGroupModelImpl &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.deviceName, deviceName) ||
                other.deviceName == deviceName) &&
            (identical(other.deviceColor, deviceColor) ||
                other.deviceColor == deviceColor) &&
            const DeepCollectionEquality().equals(other._points, _points));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, deviceId, deviceName,
      deviceColor, const DeepCollectionEquality().hash(_points));

  /// Create a copy of MaxPullDeviceGroupModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MaxPullDeviceGroupModelImplCopyWith<_$MaxPullDeviceGroupModelImpl>
      get copyWith => __$$MaxPullDeviceGroupModelImplCopyWithImpl<
          _$MaxPullDeviceGroupModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MaxPullDeviceGroupModelImplToJson(
      this,
    );
  }
}

abstract class _MaxPullDeviceGroupModel implements MaxPullDeviceGroupModel {
  const factory _MaxPullDeviceGroupModel(
          {@JsonKey(name: 'device_id') required final String deviceId,
          @JsonKey(name: 'device_name') required final String deviceName,
          @JsonKey(
              name: 'device_color',
              fromJson: _colorFromHex,
              toJson: _colorToHex)
          required final Color deviceColor,
          required final List<MaxPullChartPointModel> points}) =
      _$MaxPullDeviceGroupModelImpl;

  factory _MaxPullDeviceGroupModel.fromJson(Map<String, dynamic> json) =
      _$MaxPullDeviceGroupModelImpl.fromJson;

  @override
  @JsonKey(name: 'device_id')
  String get deviceId;
  @override
  @JsonKey(name: 'device_name')
  String get deviceName;
  @override
  @JsonKey(name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
  Color get deviceColor;
  @override
  List<MaxPullChartPointModel> get points;

  /// Create a copy of MaxPullDeviceGroupModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MaxPullDeviceGroupModelImplCopyWith<_$MaxPullDeviceGroupModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
