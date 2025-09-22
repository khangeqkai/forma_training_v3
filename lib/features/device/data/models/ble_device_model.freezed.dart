// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ble_device_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

BleDeviceModel _$BleDeviceModelFromJson(Map<String, dynamic> json) {
  return _BleDeviceModel.fromJson(json);
}

/// @nodoc
mixin _$BleDeviceModel {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get platformName => throw _privateConstructorUsedError;
  int get rssi => throw _privateConstructorUsedError;
  bool get isConnectable => throw _privateConstructorUsedError;
  bool get isConnected => throw _privateConstructorUsedError;
  List<String> get serviceUuids => throw _privateConstructorUsedError;
  DateTime? get lastSeen => throw _privateConstructorUsedError;
  Map<String, dynamic>? get manufacturerData =>
      throw _privateConstructorUsedError;
  int? get batteryLevel => throw _privateConstructorUsedError;

  /// Serializes this BleDeviceModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BleDeviceModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BleDeviceModelCopyWith<BleDeviceModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BleDeviceModelCopyWith<$Res> {
  factory $BleDeviceModelCopyWith(
          BleDeviceModel value, $Res Function(BleDeviceModel) then) =
      _$BleDeviceModelCopyWithImpl<$Res, BleDeviceModel>;
  @useResult
  $Res call(
      {String id,
      String name,
      String platformName,
      int rssi,
      bool isConnectable,
      bool isConnected,
      List<String> serviceUuids,
      DateTime? lastSeen,
      Map<String, dynamic>? manufacturerData,
      int? batteryLevel});
}

/// @nodoc
class _$BleDeviceModelCopyWithImpl<$Res, $Val extends BleDeviceModel>
    implements $BleDeviceModelCopyWith<$Res> {
  _$BleDeviceModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BleDeviceModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? platformName = null,
    Object? rssi = null,
    Object? isConnectable = null,
    Object? isConnected = null,
    Object? serviceUuids = null,
    Object? lastSeen = freezed,
    Object? manufacturerData = freezed,
    Object? batteryLevel = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      platformName: null == platformName
          ? _value.platformName
          : platformName // ignore: cast_nullable_to_non_nullable
              as String,
      rssi: null == rssi
          ? _value.rssi
          : rssi // ignore: cast_nullable_to_non_nullable
              as int,
      isConnectable: null == isConnectable
          ? _value.isConnectable
          : isConnectable // ignore: cast_nullable_to_non_nullable
              as bool,
      isConnected: null == isConnected
          ? _value.isConnected
          : isConnected // ignore: cast_nullable_to_non_nullable
              as bool,
      serviceUuids: null == serviceUuids
          ? _value.serviceUuids
          : serviceUuids // ignore: cast_nullable_to_non_nullable
              as List<String>,
      lastSeen: freezed == lastSeen
          ? _value.lastSeen
          : lastSeen // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      manufacturerData: freezed == manufacturerData
          ? _value.manufacturerData
          : manufacturerData // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      batteryLevel: freezed == batteryLevel
          ? _value.batteryLevel
          : batteryLevel // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BleDeviceModelImplCopyWith<$Res>
    implements $BleDeviceModelCopyWith<$Res> {
  factory _$$BleDeviceModelImplCopyWith(_$BleDeviceModelImpl value,
          $Res Function(_$BleDeviceModelImpl) then) =
      __$$BleDeviceModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String platformName,
      int rssi,
      bool isConnectable,
      bool isConnected,
      List<String> serviceUuids,
      DateTime? lastSeen,
      Map<String, dynamic>? manufacturerData,
      int? batteryLevel});
}

/// @nodoc
class __$$BleDeviceModelImplCopyWithImpl<$Res>
    extends _$BleDeviceModelCopyWithImpl<$Res, _$BleDeviceModelImpl>
    implements _$$BleDeviceModelImplCopyWith<$Res> {
  __$$BleDeviceModelImplCopyWithImpl(
      _$BleDeviceModelImpl _value, $Res Function(_$BleDeviceModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of BleDeviceModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? platformName = null,
    Object? rssi = null,
    Object? isConnectable = null,
    Object? isConnected = null,
    Object? serviceUuids = null,
    Object? lastSeen = freezed,
    Object? manufacturerData = freezed,
    Object? batteryLevel = freezed,
  }) {
    return _then(_$BleDeviceModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      platformName: null == platformName
          ? _value.platformName
          : platformName // ignore: cast_nullable_to_non_nullable
              as String,
      rssi: null == rssi
          ? _value.rssi
          : rssi // ignore: cast_nullable_to_non_nullable
              as int,
      isConnectable: null == isConnectable
          ? _value.isConnectable
          : isConnectable // ignore: cast_nullable_to_non_nullable
              as bool,
      isConnected: null == isConnected
          ? _value.isConnected
          : isConnected // ignore: cast_nullable_to_non_nullable
              as bool,
      serviceUuids: null == serviceUuids
          ? _value._serviceUuids
          : serviceUuids // ignore: cast_nullable_to_non_nullable
              as List<String>,
      lastSeen: freezed == lastSeen
          ? _value.lastSeen
          : lastSeen // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      manufacturerData: freezed == manufacturerData
          ? _value._manufacturerData
          : manufacturerData // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      batteryLevel: freezed == batteryLevel
          ? _value.batteryLevel
          : batteryLevel // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BleDeviceModelImpl implements _BleDeviceModel {
  const _$BleDeviceModelImpl(
      {required this.id,
      required this.name,
      required this.platformName,
      required this.rssi,
      required this.isConnectable,
      required this.isConnected,
      final List<String> serviceUuids = const [],
      this.lastSeen,
      final Map<String, dynamic>? manufacturerData,
      this.batteryLevel})
      : _serviceUuids = serviceUuids,
        _manufacturerData = manufacturerData;

  factory _$BleDeviceModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$BleDeviceModelImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String platformName;
  @override
  final int rssi;
  @override
  final bool isConnectable;
  @override
  final bool isConnected;
  final List<String> _serviceUuids;
  @override
  @JsonKey()
  List<String> get serviceUuids {
    if (_serviceUuids is EqualUnmodifiableListView) return _serviceUuids;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_serviceUuids);
  }

  @override
  final DateTime? lastSeen;
  final Map<String, dynamic>? _manufacturerData;
  @override
  Map<String, dynamic>? get manufacturerData {
    final value = _manufacturerData;
    if (value == null) return null;
    if (_manufacturerData is EqualUnmodifiableMapView) return _manufacturerData;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  final int? batteryLevel;

  @override
  String toString() {
    return 'BleDeviceModel(id: $id, name: $name, platformName: $platformName, rssi: $rssi, isConnectable: $isConnectable, isConnected: $isConnected, serviceUuids: $serviceUuids, lastSeen: $lastSeen, manufacturerData: $manufacturerData, batteryLevel: $batteryLevel)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BleDeviceModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.platformName, platformName) ||
                other.platformName == platformName) &&
            (identical(other.rssi, rssi) || other.rssi == rssi) &&
            (identical(other.isConnectable, isConnectable) ||
                other.isConnectable == isConnectable) &&
            (identical(other.isConnected, isConnected) ||
                other.isConnected == isConnected) &&
            const DeepCollectionEquality()
                .equals(other._serviceUuids, _serviceUuids) &&
            (identical(other.lastSeen, lastSeen) ||
                other.lastSeen == lastSeen) &&
            const DeepCollectionEquality()
                .equals(other._manufacturerData, _manufacturerData) &&
            (identical(other.batteryLevel, batteryLevel) ||
                other.batteryLevel == batteryLevel));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      platformName,
      rssi,
      isConnectable,
      isConnected,
      const DeepCollectionEquality().hash(_serviceUuids),
      lastSeen,
      const DeepCollectionEquality().hash(_manufacturerData),
      batteryLevel);

  /// Create a copy of BleDeviceModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BleDeviceModelImplCopyWith<_$BleDeviceModelImpl> get copyWith =>
      __$$BleDeviceModelImplCopyWithImpl<_$BleDeviceModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BleDeviceModelImplToJson(
      this,
    );
  }
}

abstract class _BleDeviceModel implements BleDeviceModel {
  const factory _BleDeviceModel(
      {required final String id,
      required final String name,
      required final String platformName,
      required final int rssi,
      required final bool isConnectable,
      required final bool isConnected,
      final List<String> serviceUuids,
      final DateTime? lastSeen,
      final Map<String, dynamic>? manufacturerData,
      final int? batteryLevel}) = _$BleDeviceModelImpl;

  factory _BleDeviceModel.fromJson(Map<String, dynamic> json) =
      _$BleDeviceModelImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get platformName;
  @override
  int get rssi;
  @override
  bool get isConnectable;
  @override
  bool get isConnected;
  @override
  List<String> get serviceUuids;
  @override
  DateTime? get lastSeen;
  @override
  Map<String, dynamic>? get manufacturerData;
  @override
  int? get batteryLevel;

  /// Create a copy of BleDeviceModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BleDeviceModelImplCopyWith<_$BleDeviceModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
