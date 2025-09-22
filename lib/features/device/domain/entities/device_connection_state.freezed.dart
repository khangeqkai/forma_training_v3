// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_connection_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$DeviceConnectionState {
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isBluetoothEnabled => throw _privateConstructorUsedError;
  bool get hasLocationPermission => throw _privateConstructorUsedError;
  bool get hasBluetoothPermission => throw _privateConstructorUsedError;
  BleConnectionStep get connectionStep => throw _privateConstructorUsedError;
  BleScanState get scanState => throw _privateConstructorUsedError;
  List<BleDeviceEntity> get discoveredDevices =>
      throw _privateConstructorUsedError;
  List<BleDeviceEntity> get connectedDevices =>
      throw _privateConstructorUsedError;
  BleDeviceEntity? get selectedDevice => throw _privateConstructorUsedError;
  BleDeviceEntity? get connectingDevice => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  int get scanTimeoutSeconds => throw _privateConstructorUsedError;
  bool get isScanning => throw _privateConstructorUsedError;
  int get connectionAttempts => throw _privateConstructorUsedError;
  DateTime? get lastScanTime => throw _privateConstructorUsedError;
  DateTime? get lastConnectionTime => throw _privateConstructorUsedError;

  /// Create a copy of DeviceConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DeviceConnectionStateCopyWith<DeviceConnectionState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DeviceConnectionStateCopyWith<$Res> {
  factory $DeviceConnectionStateCopyWith(DeviceConnectionState value,
          $Res Function(DeviceConnectionState) then) =
      _$DeviceConnectionStateCopyWithImpl<$Res, DeviceConnectionState>;
  @useResult
  $Res call(
      {bool isLoading,
      bool isBluetoothEnabled,
      bool hasLocationPermission,
      bool hasBluetoothPermission,
      BleConnectionStep connectionStep,
      BleScanState scanState,
      List<BleDeviceEntity> discoveredDevices,
      List<BleDeviceEntity> connectedDevices,
      BleDeviceEntity? selectedDevice,
      BleDeviceEntity? connectingDevice,
      String? error,
      int scanTimeoutSeconds,
      bool isScanning,
      int connectionAttempts,
      DateTime? lastScanTime,
      DateTime? lastConnectionTime});

  $BleDeviceEntityCopyWith<$Res>? get selectedDevice;
  $BleDeviceEntityCopyWith<$Res>? get connectingDevice;
}

/// @nodoc
class _$DeviceConnectionStateCopyWithImpl<$Res,
        $Val extends DeviceConnectionState>
    implements $DeviceConnectionStateCopyWith<$Res> {
  _$DeviceConnectionStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DeviceConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isBluetoothEnabled = null,
    Object? hasLocationPermission = null,
    Object? hasBluetoothPermission = null,
    Object? connectionStep = null,
    Object? scanState = null,
    Object? discoveredDevices = null,
    Object? connectedDevices = null,
    Object? selectedDevice = freezed,
    Object? connectingDevice = freezed,
    Object? error = freezed,
    Object? scanTimeoutSeconds = null,
    Object? isScanning = null,
    Object? connectionAttempts = null,
    Object? lastScanTime = freezed,
    Object? lastConnectionTime = freezed,
  }) {
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isBluetoothEnabled: null == isBluetoothEnabled
          ? _value.isBluetoothEnabled
          : isBluetoothEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      hasLocationPermission: null == hasLocationPermission
          ? _value.hasLocationPermission
          : hasLocationPermission // ignore: cast_nullable_to_non_nullable
              as bool,
      hasBluetoothPermission: null == hasBluetoothPermission
          ? _value.hasBluetoothPermission
          : hasBluetoothPermission // ignore: cast_nullable_to_non_nullable
              as bool,
      connectionStep: null == connectionStep
          ? _value.connectionStep
          : connectionStep // ignore: cast_nullable_to_non_nullable
              as BleConnectionStep,
      scanState: null == scanState
          ? _value.scanState
          : scanState // ignore: cast_nullable_to_non_nullable
              as BleScanState,
      discoveredDevices: null == discoveredDevices
          ? _value.discoveredDevices
          : discoveredDevices // ignore: cast_nullable_to_non_nullable
              as List<BleDeviceEntity>,
      connectedDevices: null == connectedDevices
          ? _value.connectedDevices
          : connectedDevices // ignore: cast_nullable_to_non_nullable
              as List<BleDeviceEntity>,
      selectedDevice: freezed == selectedDevice
          ? _value.selectedDevice
          : selectedDevice // ignore: cast_nullable_to_non_nullable
              as BleDeviceEntity?,
      connectingDevice: freezed == connectingDevice
          ? _value.connectingDevice
          : connectingDevice // ignore: cast_nullable_to_non_nullable
              as BleDeviceEntity?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      scanTimeoutSeconds: null == scanTimeoutSeconds
          ? _value.scanTimeoutSeconds
          : scanTimeoutSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      isScanning: null == isScanning
          ? _value.isScanning
          : isScanning // ignore: cast_nullable_to_non_nullable
              as bool,
      connectionAttempts: null == connectionAttempts
          ? _value.connectionAttempts
          : connectionAttempts // ignore: cast_nullable_to_non_nullable
              as int,
      lastScanTime: freezed == lastScanTime
          ? _value.lastScanTime
          : lastScanTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastConnectionTime: freezed == lastConnectionTime
          ? _value.lastConnectionTime
          : lastConnectionTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }

  /// Create a copy of DeviceConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BleDeviceEntityCopyWith<$Res>? get selectedDevice {
    if (_value.selectedDevice == null) {
      return null;
    }

    return $BleDeviceEntityCopyWith<$Res>(_value.selectedDevice!, (value) {
      return _then(_value.copyWith(selectedDevice: value) as $Val);
    });
  }

  /// Create a copy of DeviceConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BleDeviceEntityCopyWith<$Res>? get connectingDevice {
    if (_value.connectingDevice == null) {
      return null;
    }

    return $BleDeviceEntityCopyWith<$Res>(_value.connectingDevice!, (value) {
      return _then(_value.copyWith(connectingDevice: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$DeviceConnectionStateImplCopyWith<$Res>
    implements $DeviceConnectionStateCopyWith<$Res> {
  factory _$$DeviceConnectionStateImplCopyWith(
          _$DeviceConnectionStateImpl value,
          $Res Function(_$DeviceConnectionStateImpl) then) =
      __$$DeviceConnectionStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isBluetoothEnabled,
      bool hasLocationPermission,
      bool hasBluetoothPermission,
      BleConnectionStep connectionStep,
      BleScanState scanState,
      List<BleDeviceEntity> discoveredDevices,
      List<BleDeviceEntity> connectedDevices,
      BleDeviceEntity? selectedDevice,
      BleDeviceEntity? connectingDevice,
      String? error,
      int scanTimeoutSeconds,
      bool isScanning,
      int connectionAttempts,
      DateTime? lastScanTime,
      DateTime? lastConnectionTime});

  @override
  $BleDeviceEntityCopyWith<$Res>? get selectedDevice;
  @override
  $BleDeviceEntityCopyWith<$Res>? get connectingDevice;
}

/// @nodoc
class __$$DeviceConnectionStateImplCopyWithImpl<$Res>
    extends _$DeviceConnectionStateCopyWithImpl<$Res,
        _$DeviceConnectionStateImpl>
    implements _$$DeviceConnectionStateImplCopyWith<$Res> {
  __$$DeviceConnectionStateImplCopyWithImpl(_$DeviceConnectionStateImpl _value,
      $Res Function(_$DeviceConnectionStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of DeviceConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isBluetoothEnabled = null,
    Object? hasLocationPermission = null,
    Object? hasBluetoothPermission = null,
    Object? connectionStep = null,
    Object? scanState = null,
    Object? discoveredDevices = null,
    Object? connectedDevices = null,
    Object? selectedDevice = freezed,
    Object? connectingDevice = freezed,
    Object? error = freezed,
    Object? scanTimeoutSeconds = null,
    Object? isScanning = null,
    Object? connectionAttempts = null,
    Object? lastScanTime = freezed,
    Object? lastConnectionTime = freezed,
  }) {
    return _then(_$DeviceConnectionStateImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isBluetoothEnabled: null == isBluetoothEnabled
          ? _value.isBluetoothEnabled
          : isBluetoothEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      hasLocationPermission: null == hasLocationPermission
          ? _value.hasLocationPermission
          : hasLocationPermission // ignore: cast_nullable_to_non_nullable
              as bool,
      hasBluetoothPermission: null == hasBluetoothPermission
          ? _value.hasBluetoothPermission
          : hasBluetoothPermission // ignore: cast_nullable_to_non_nullable
              as bool,
      connectionStep: null == connectionStep
          ? _value.connectionStep
          : connectionStep // ignore: cast_nullable_to_non_nullable
              as BleConnectionStep,
      scanState: null == scanState
          ? _value.scanState
          : scanState // ignore: cast_nullable_to_non_nullable
              as BleScanState,
      discoveredDevices: null == discoveredDevices
          ? _value._discoveredDevices
          : discoveredDevices // ignore: cast_nullable_to_non_nullable
              as List<BleDeviceEntity>,
      connectedDevices: null == connectedDevices
          ? _value._connectedDevices
          : connectedDevices // ignore: cast_nullable_to_non_nullable
              as List<BleDeviceEntity>,
      selectedDevice: freezed == selectedDevice
          ? _value.selectedDevice
          : selectedDevice // ignore: cast_nullable_to_non_nullable
              as BleDeviceEntity?,
      connectingDevice: freezed == connectingDevice
          ? _value.connectingDevice
          : connectingDevice // ignore: cast_nullable_to_non_nullable
              as BleDeviceEntity?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      scanTimeoutSeconds: null == scanTimeoutSeconds
          ? _value.scanTimeoutSeconds
          : scanTimeoutSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      isScanning: null == isScanning
          ? _value.isScanning
          : isScanning // ignore: cast_nullable_to_non_nullable
              as bool,
      connectionAttempts: null == connectionAttempts
          ? _value.connectionAttempts
          : connectionAttempts // ignore: cast_nullable_to_non_nullable
              as int,
      lastScanTime: freezed == lastScanTime
          ? _value.lastScanTime
          : lastScanTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastConnectionTime: freezed == lastConnectionTime
          ? _value.lastConnectionTime
          : lastConnectionTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$DeviceConnectionStateImpl implements _DeviceConnectionState {
  const _$DeviceConnectionStateImpl(
      {this.isLoading = false,
      this.isBluetoothEnabled = false,
      this.hasLocationPermission = false,
      this.hasBluetoothPermission = false,
      this.connectionStep = BleConnectionStep.disconnected,
      this.scanState = BleScanState.idle,
      final List<BleDeviceEntity> discoveredDevices = const [],
      final List<BleDeviceEntity> connectedDevices = const [],
      this.selectedDevice,
      this.connectingDevice,
      this.error,
      this.scanTimeoutSeconds = 0,
      this.isScanning = false,
      this.connectionAttempts = 0,
      this.lastScanTime,
      this.lastConnectionTime})
      : _discoveredDevices = discoveredDevices,
        _connectedDevices = connectedDevices;

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isBluetoothEnabled;
  @override
  @JsonKey()
  final bool hasLocationPermission;
  @override
  @JsonKey()
  final bool hasBluetoothPermission;
  @override
  @JsonKey()
  final BleConnectionStep connectionStep;
  @override
  @JsonKey()
  final BleScanState scanState;
  final List<BleDeviceEntity> _discoveredDevices;
  @override
  @JsonKey()
  List<BleDeviceEntity> get discoveredDevices {
    if (_discoveredDevices is EqualUnmodifiableListView)
      return _discoveredDevices;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_discoveredDevices);
  }

  final List<BleDeviceEntity> _connectedDevices;
  @override
  @JsonKey()
  List<BleDeviceEntity> get connectedDevices {
    if (_connectedDevices is EqualUnmodifiableListView)
      return _connectedDevices;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_connectedDevices);
  }

  @override
  final BleDeviceEntity? selectedDevice;
  @override
  final BleDeviceEntity? connectingDevice;
  @override
  final String? error;
  @override
  @JsonKey()
  final int scanTimeoutSeconds;
  @override
  @JsonKey()
  final bool isScanning;
  @override
  @JsonKey()
  final int connectionAttempts;
  @override
  final DateTime? lastScanTime;
  @override
  final DateTime? lastConnectionTime;

  @override
  String toString() {
    return 'DeviceConnectionState(isLoading: $isLoading, isBluetoothEnabled: $isBluetoothEnabled, hasLocationPermission: $hasLocationPermission, hasBluetoothPermission: $hasBluetoothPermission, connectionStep: $connectionStep, scanState: $scanState, discoveredDevices: $discoveredDevices, connectedDevices: $connectedDevices, selectedDevice: $selectedDevice, connectingDevice: $connectingDevice, error: $error, scanTimeoutSeconds: $scanTimeoutSeconds, isScanning: $isScanning, connectionAttempts: $connectionAttempts, lastScanTime: $lastScanTime, lastConnectionTime: $lastConnectionTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DeviceConnectionStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isBluetoothEnabled, isBluetoothEnabled) ||
                other.isBluetoothEnabled == isBluetoothEnabled) &&
            (identical(other.hasLocationPermission, hasLocationPermission) ||
                other.hasLocationPermission == hasLocationPermission) &&
            (identical(other.hasBluetoothPermission, hasBluetoothPermission) ||
                other.hasBluetoothPermission == hasBluetoothPermission) &&
            (identical(other.connectionStep, connectionStep) ||
                other.connectionStep == connectionStep) &&
            (identical(other.scanState, scanState) ||
                other.scanState == scanState) &&
            const DeepCollectionEquality()
                .equals(other._discoveredDevices, _discoveredDevices) &&
            const DeepCollectionEquality()
                .equals(other._connectedDevices, _connectedDevices) &&
            (identical(other.selectedDevice, selectedDevice) ||
                other.selectedDevice == selectedDevice) &&
            (identical(other.connectingDevice, connectingDevice) ||
                other.connectingDevice == connectingDevice) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.scanTimeoutSeconds, scanTimeoutSeconds) ||
                other.scanTimeoutSeconds == scanTimeoutSeconds) &&
            (identical(other.isScanning, isScanning) ||
                other.isScanning == isScanning) &&
            (identical(other.connectionAttempts, connectionAttempts) ||
                other.connectionAttempts == connectionAttempts) &&
            (identical(other.lastScanTime, lastScanTime) ||
                other.lastScanTime == lastScanTime) &&
            (identical(other.lastConnectionTime, lastConnectionTime) ||
                other.lastConnectionTime == lastConnectionTime));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isBluetoothEnabled,
      hasLocationPermission,
      hasBluetoothPermission,
      connectionStep,
      scanState,
      const DeepCollectionEquality().hash(_discoveredDevices),
      const DeepCollectionEquality().hash(_connectedDevices),
      selectedDevice,
      connectingDevice,
      error,
      scanTimeoutSeconds,
      isScanning,
      connectionAttempts,
      lastScanTime,
      lastConnectionTime);

  /// Create a copy of DeviceConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DeviceConnectionStateImplCopyWith<_$DeviceConnectionStateImpl>
      get copyWith => __$$DeviceConnectionStateImplCopyWithImpl<
          _$DeviceConnectionStateImpl>(this, _$identity);
}

abstract class _DeviceConnectionState implements DeviceConnectionState {
  const factory _DeviceConnectionState(
      {final bool isLoading,
      final bool isBluetoothEnabled,
      final bool hasLocationPermission,
      final bool hasBluetoothPermission,
      final BleConnectionStep connectionStep,
      final BleScanState scanState,
      final List<BleDeviceEntity> discoveredDevices,
      final List<BleDeviceEntity> connectedDevices,
      final BleDeviceEntity? selectedDevice,
      final BleDeviceEntity? connectingDevice,
      final String? error,
      final int scanTimeoutSeconds,
      final bool isScanning,
      final int connectionAttempts,
      final DateTime? lastScanTime,
      final DateTime? lastConnectionTime}) = _$DeviceConnectionStateImpl;

  @override
  bool get isLoading;
  @override
  bool get isBluetoothEnabled;
  @override
  bool get hasLocationPermission;
  @override
  bool get hasBluetoothPermission;
  @override
  BleConnectionStep get connectionStep;
  @override
  BleScanState get scanState;
  @override
  List<BleDeviceEntity> get discoveredDevices;
  @override
  List<BleDeviceEntity> get connectedDevices;
  @override
  BleDeviceEntity? get selectedDevice;
  @override
  BleDeviceEntity? get connectingDevice;
  @override
  String? get error;
  @override
  int get scanTimeoutSeconds;
  @override
  bool get isScanning;
  @override
  int get connectionAttempts;
  @override
  DateTime? get lastScanTime;
  @override
  DateTime? get lastConnectionTime;

  /// Create a copy of DeviceConnectionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DeviceConnectionStateImplCopyWith<_$DeviceConnectionStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
