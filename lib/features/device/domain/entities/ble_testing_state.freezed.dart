// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ble_testing_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BleTestingState {
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isDiscovering => throw _privateConstructorUsedError;
  Map<String, String> get characteristicValues =>
      throw _privateConstructorUsedError;
  Map<String, bool> get readingStates => throw _privateConstructorUsedError;
  Map<String, bool> get writingStates => throw _privateConstructorUsedError;
  Map<String, String> get operationErrors => throw _privateConstructorUsedError;
  List<DiscoveredCharacteristicEntity> get discoveredCharacteristics =>
      throw _privateConstructorUsedError;
  String? get connectedDeviceId => throw _privateConstructorUsedError;
  String? get connectionError => throw _privateConstructorUsedError;
  String? get discoveryError => throw _privateConstructorUsedError;
  DateTime? get lastOperationTime => throw _privateConstructorUsedError;

  /// Create a copy of BleTestingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BleTestingStateCopyWith<BleTestingState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BleTestingStateCopyWith<$Res> {
  factory $BleTestingStateCopyWith(
          BleTestingState value, $Res Function(BleTestingState) then) =
      _$BleTestingStateCopyWithImpl<$Res, BleTestingState>;
  @useResult
  $Res call(
      {bool isLoading,
      bool isDiscovering,
      Map<String, String> characteristicValues,
      Map<String, bool> readingStates,
      Map<String, bool> writingStates,
      Map<String, String> operationErrors,
      List<DiscoveredCharacteristicEntity> discoveredCharacteristics,
      String? connectedDeviceId,
      String? connectionError,
      String? discoveryError,
      DateTime? lastOperationTime});
}

/// @nodoc
class _$BleTestingStateCopyWithImpl<$Res, $Val extends BleTestingState>
    implements $BleTestingStateCopyWith<$Res> {
  _$BleTestingStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BleTestingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isDiscovering = null,
    Object? characteristicValues = null,
    Object? readingStates = null,
    Object? writingStates = null,
    Object? operationErrors = null,
    Object? discoveredCharacteristics = null,
    Object? connectedDeviceId = freezed,
    Object? connectionError = freezed,
    Object? discoveryError = freezed,
    Object? lastOperationTime = freezed,
  }) {
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isDiscovering: null == isDiscovering
          ? _value.isDiscovering
          : isDiscovering // ignore: cast_nullable_to_non_nullable
              as bool,
      characteristicValues: null == characteristicValues
          ? _value.characteristicValues
          : characteristicValues // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      readingStates: null == readingStates
          ? _value.readingStates
          : readingStates // ignore: cast_nullable_to_non_nullable
              as Map<String, bool>,
      writingStates: null == writingStates
          ? _value.writingStates
          : writingStates // ignore: cast_nullable_to_non_nullable
              as Map<String, bool>,
      operationErrors: null == operationErrors
          ? _value.operationErrors
          : operationErrors // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      discoveredCharacteristics: null == discoveredCharacteristics
          ? _value.discoveredCharacteristics
          : discoveredCharacteristics // ignore: cast_nullable_to_non_nullable
              as List<DiscoveredCharacteristicEntity>,
      connectedDeviceId: freezed == connectedDeviceId
          ? _value.connectedDeviceId
          : connectedDeviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      connectionError: freezed == connectionError
          ? _value.connectionError
          : connectionError // ignore: cast_nullable_to_non_nullable
              as String?,
      discoveryError: freezed == discoveryError
          ? _value.discoveryError
          : discoveryError // ignore: cast_nullable_to_non_nullable
              as String?,
      lastOperationTime: freezed == lastOperationTime
          ? _value.lastOperationTime
          : lastOperationTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BleTestingStateImplCopyWith<$Res>
    implements $BleTestingStateCopyWith<$Res> {
  factory _$$BleTestingStateImplCopyWith(_$BleTestingStateImpl value,
          $Res Function(_$BleTestingStateImpl) then) =
      __$$BleTestingStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isDiscovering,
      Map<String, String> characteristicValues,
      Map<String, bool> readingStates,
      Map<String, bool> writingStates,
      Map<String, String> operationErrors,
      List<DiscoveredCharacteristicEntity> discoveredCharacteristics,
      String? connectedDeviceId,
      String? connectionError,
      String? discoveryError,
      DateTime? lastOperationTime});
}

/// @nodoc
class __$$BleTestingStateImplCopyWithImpl<$Res>
    extends _$BleTestingStateCopyWithImpl<$Res, _$BleTestingStateImpl>
    implements _$$BleTestingStateImplCopyWith<$Res> {
  __$$BleTestingStateImplCopyWithImpl(
      _$BleTestingStateImpl _value, $Res Function(_$BleTestingStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of BleTestingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isDiscovering = null,
    Object? characteristicValues = null,
    Object? readingStates = null,
    Object? writingStates = null,
    Object? operationErrors = null,
    Object? discoveredCharacteristics = null,
    Object? connectedDeviceId = freezed,
    Object? connectionError = freezed,
    Object? discoveryError = freezed,
    Object? lastOperationTime = freezed,
  }) {
    return _then(_$BleTestingStateImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isDiscovering: null == isDiscovering
          ? _value.isDiscovering
          : isDiscovering // ignore: cast_nullable_to_non_nullable
              as bool,
      characteristicValues: null == characteristicValues
          ? _value._characteristicValues
          : characteristicValues // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      readingStates: null == readingStates
          ? _value._readingStates
          : readingStates // ignore: cast_nullable_to_non_nullable
              as Map<String, bool>,
      writingStates: null == writingStates
          ? _value._writingStates
          : writingStates // ignore: cast_nullable_to_non_nullable
              as Map<String, bool>,
      operationErrors: null == operationErrors
          ? _value._operationErrors
          : operationErrors // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      discoveredCharacteristics: null == discoveredCharacteristics
          ? _value._discoveredCharacteristics
          : discoveredCharacteristics // ignore: cast_nullable_to_non_nullable
              as List<DiscoveredCharacteristicEntity>,
      connectedDeviceId: freezed == connectedDeviceId
          ? _value.connectedDeviceId
          : connectedDeviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      connectionError: freezed == connectionError
          ? _value.connectionError
          : connectionError // ignore: cast_nullable_to_non_nullable
              as String?,
      discoveryError: freezed == discoveryError
          ? _value.discoveryError
          : discoveryError // ignore: cast_nullable_to_non_nullable
              as String?,
      lastOperationTime: freezed == lastOperationTime
          ? _value.lastOperationTime
          : lastOperationTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$BleTestingStateImpl implements _BleTestingState {
  const _$BleTestingStateImpl(
      {this.isLoading = false,
      this.isDiscovering = false,
      final Map<String, String> characteristicValues = const {},
      final Map<String, bool> readingStates = const {},
      final Map<String, bool> writingStates = const {},
      final Map<String, String> operationErrors = const {},
      final List<DiscoveredCharacteristicEntity> discoveredCharacteristics =
          const [],
      this.connectedDeviceId,
      this.connectionError,
      this.discoveryError,
      this.lastOperationTime})
      : _characteristicValues = characteristicValues,
        _readingStates = readingStates,
        _writingStates = writingStates,
        _operationErrors = operationErrors,
        _discoveredCharacteristics = discoveredCharacteristics;

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isDiscovering;
  final Map<String, String> _characteristicValues;
  @override
  @JsonKey()
  Map<String, String> get characteristicValues {
    if (_characteristicValues is EqualUnmodifiableMapView)
      return _characteristicValues;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_characteristicValues);
  }

  final Map<String, bool> _readingStates;
  @override
  @JsonKey()
  Map<String, bool> get readingStates {
    if (_readingStates is EqualUnmodifiableMapView) return _readingStates;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_readingStates);
  }

  final Map<String, bool> _writingStates;
  @override
  @JsonKey()
  Map<String, bool> get writingStates {
    if (_writingStates is EqualUnmodifiableMapView) return _writingStates;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_writingStates);
  }

  final Map<String, String> _operationErrors;
  @override
  @JsonKey()
  Map<String, String> get operationErrors {
    if (_operationErrors is EqualUnmodifiableMapView) return _operationErrors;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_operationErrors);
  }

  final List<DiscoveredCharacteristicEntity> _discoveredCharacteristics;
  @override
  @JsonKey()
  List<DiscoveredCharacteristicEntity> get discoveredCharacteristics {
    if (_discoveredCharacteristics is EqualUnmodifiableListView)
      return _discoveredCharacteristics;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_discoveredCharacteristics);
  }

  @override
  final String? connectedDeviceId;
  @override
  final String? connectionError;
  @override
  final String? discoveryError;
  @override
  final DateTime? lastOperationTime;

  @override
  String toString() {
    return 'BleTestingState(isLoading: $isLoading, isDiscovering: $isDiscovering, characteristicValues: $characteristicValues, readingStates: $readingStates, writingStates: $writingStates, operationErrors: $operationErrors, discoveredCharacteristics: $discoveredCharacteristics, connectedDeviceId: $connectedDeviceId, connectionError: $connectionError, discoveryError: $discoveryError, lastOperationTime: $lastOperationTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BleTestingStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isDiscovering, isDiscovering) ||
                other.isDiscovering == isDiscovering) &&
            const DeepCollectionEquality()
                .equals(other._characteristicValues, _characteristicValues) &&
            const DeepCollectionEquality()
                .equals(other._readingStates, _readingStates) &&
            const DeepCollectionEquality()
                .equals(other._writingStates, _writingStates) &&
            const DeepCollectionEquality()
                .equals(other._operationErrors, _operationErrors) &&
            const DeepCollectionEquality().equals(
                other._discoveredCharacteristics, _discoveredCharacteristics) &&
            (identical(other.connectedDeviceId, connectedDeviceId) ||
                other.connectedDeviceId == connectedDeviceId) &&
            (identical(other.connectionError, connectionError) ||
                other.connectionError == connectionError) &&
            (identical(other.discoveryError, discoveryError) ||
                other.discoveryError == discoveryError) &&
            (identical(other.lastOperationTime, lastOperationTime) ||
                other.lastOperationTime == lastOperationTime));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isDiscovering,
      const DeepCollectionEquality().hash(_characteristicValues),
      const DeepCollectionEquality().hash(_readingStates),
      const DeepCollectionEquality().hash(_writingStates),
      const DeepCollectionEquality().hash(_operationErrors),
      const DeepCollectionEquality().hash(_discoveredCharacteristics),
      connectedDeviceId,
      connectionError,
      discoveryError,
      lastOperationTime);

  /// Create a copy of BleTestingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BleTestingStateImplCopyWith<_$BleTestingStateImpl> get copyWith =>
      __$$BleTestingStateImplCopyWithImpl<_$BleTestingStateImpl>(
          this, _$identity);
}

abstract class _BleTestingState implements BleTestingState {
  const factory _BleTestingState(
      {final bool isLoading,
      final bool isDiscovering,
      final Map<String, String> characteristicValues,
      final Map<String, bool> readingStates,
      final Map<String, bool> writingStates,
      final Map<String, String> operationErrors,
      final List<DiscoveredCharacteristicEntity> discoveredCharacteristics,
      final String? connectedDeviceId,
      final String? connectionError,
      final String? discoveryError,
      final DateTime? lastOperationTime}) = _$BleTestingStateImpl;

  @override
  bool get isLoading;
  @override
  bool get isDiscovering;
  @override
  Map<String, String> get characteristicValues;
  @override
  Map<String, bool> get readingStates;
  @override
  Map<String, bool> get writingStates;
  @override
  Map<String, String> get operationErrors;
  @override
  List<DiscoveredCharacteristicEntity> get discoveredCharacteristics;
  @override
  String? get connectedDeviceId;
  @override
  String? get connectionError;
  @override
  String? get discoveryError;
  @override
  DateTime? get lastOperationTime;

  /// Create a copy of BleTestingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BleTestingStateImplCopyWith<_$BleTestingStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$BleCharacteristicOperation {
  String get uuid => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String uuid, String name) read,
    required TResult Function(String uuid, String name, String value) write,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String uuid, String name)? read,
    TResult? Function(String uuid, String name, String value)? write,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String uuid, String name)? read,
    TResult Function(String uuid, String name, String value)? write,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_ReadOperation value) read,
    required TResult Function(_WriteOperation value) write,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_ReadOperation value)? read,
    TResult? Function(_WriteOperation value)? write,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_ReadOperation value)? read,
    TResult Function(_WriteOperation value)? write,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;

  /// Create a copy of BleCharacteristicOperation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BleCharacteristicOperationCopyWith<BleCharacteristicOperation>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BleCharacteristicOperationCopyWith<$Res> {
  factory $BleCharacteristicOperationCopyWith(BleCharacteristicOperation value,
          $Res Function(BleCharacteristicOperation) then) =
      _$BleCharacteristicOperationCopyWithImpl<$Res,
          BleCharacteristicOperation>;
  @useResult
  $Res call({String uuid, String name});
}

/// @nodoc
class _$BleCharacteristicOperationCopyWithImpl<$Res,
        $Val extends BleCharacteristicOperation>
    implements $BleCharacteristicOperationCopyWith<$Res> {
  _$BleCharacteristicOperationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BleCharacteristicOperation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uuid = null,
    Object? name = null,
  }) {
    return _then(_value.copyWith(
      uuid: null == uuid
          ? _value.uuid
          : uuid // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ReadOperationImplCopyWith<$Res>
    implements $BleCharacteristicOperationCopyWith<$Res> {
  factory _$$ReadOperationImplCopyWith(
          _$ReadOperationImpl value, $Res Function(_$ReadOperationImpl) then) =
      __$$ReadOperationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String uuid, String name});
}

/// @nodoc
class __$$ReadOperationImplCopyWithImpl<$Res>
    extends _$BleCharacteristicOperationCopyWithImpl<$Res, _$ReadOperationImpl>
    implements _$$ReadOperationImplCopyWith<$Res> {
  __$$ReadOperationImplCopyWithImpl(
      _$ReadOperationImpl _value, $Res Function(_$ReadOperationImpl) _then)
      : super(_value, _then);

  /// Create a copy of BleCharacteristicOperation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uuid = null,
    Object? name = null,
  }) {
    return _then(_$ReadOperationImpl(
      uuid: null == uuid
          ? _value.uuid
          : uuid // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ReadOperationImpl implements _ReadOperation {
  const _$ReadOperationImpl({required this.uuid, required this.name});

  @override
  final String uuid;
  @override
  final String name;

  @override
  String toString() {
    return 'BleCharacteristicOperation.read(uuid: $uuid, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReadOperationImpl &&
            (identical(other.uuid, uuid) || other.uuid == uuid) &&
            (identical(other.name, name) || other.name == name));
  }

  @override
  int get hashCode => Object.hash(runtimeType, uuid, name);

  /// Create a copy of BleCharacteristicOperation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReadOperationImplCopyWith<_$ReadOperationImpl> get copyWith =>
      __$$ReadOperationImplCopyWithImpl<_$ReadOperationImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String uuid, String name) read,
    required TResult Function(String uuid, String name, String value) write,
  }) {
    return read(uuid, name);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String uuid, String name)? read,
    TResult? Function(String uuid, String name, String value)? write,
  }) {
    return read?.call(uuid, name);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String uuid, String name)? read,
    TResult Function(String uuid, String name, String value)? write,
    required TResult orElse(),
  }) {
    if (read != null) {
      return read(uuid, name);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_ReadOperation value) read,
    required TResult Function(_WriteOperation value) write,
  }) {
    return read(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_ReadOperation value)? read,
    TResult? Function(_WriteOperation value)? write,
  }) {
    return read?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_ReadOperation value)? read,
    TResult Function(_WriteOperation value)? write,
    required TResult orElse(),
  }) {
    if (read != null) {
      return read(this);
    }
    return orElse();
  }
}

abstract class _ReadOperation implements BleCharacteristicOperation {
  const factory _ReadOperation(
      {required final String uuid,
      required final String name}) = _$ReadOperationImpl;

  @override
  String get uuid;
  @override
  String get name;

  /// Create a copy of BleCharacteristicOperation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReadOperationImplCopyWith<_$ReadOperationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$WriteOperationImplCopyWith<$Res>
    implements $BleCharacteristicOperationCopyWith<$Res> {
  factory _$$WriteOperationImplCopyWith(_$WriteOperationImpl value,
          $Res Function(_$WriteOperationImpl) then) =
      __$$WriteOperationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String uuid, String name, String value});
}

/// @nodoc
class __$$WriteOperationImplCopyWithImpl<$Res>
    extends _$BleCharacteristicOperationCopyWithImpl<$Res, _$WriteOperationImpl>
    implements _$$WriteOperationImplCopyWith<$Res> {
  __$$WriteOperationImplCopyWithImpl(
      _$WriteOperationImpl _value, $Res Function(_$WriteOperationImpl) _then)
      : super(_value, _then);

  /// Create a copy of BleCharacteristicOperation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uuid = null,
    Object? name = null,
    Object? value = null,
  }) {
    return _then(_$WriteOperationImpl(
      uuid: null == uuid
          ? _value.uuid
          : uuid // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$WriteOperationImpl implements _WriteOperation {
  const _$WriteOperationImpl(
      {required this.uuid, required this.name, required this.value});

  @override
  final String uuid;
  @override
  final String name;
  @override
  final String value;

  @override
  String toString() {
    return 'BleCharacteristicOperation.write(uuid: $uuid, name: $name, value: $value)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WriteOperationImpl &&
            (identical(other.uuid, uuid) || other.uuid == uuid) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.value, value) || other.value == value));
  }

  @override
  int get hashCode => Object.hash(runtimeType, uuid, name, value);

  /// Create a copy of BleCharacteristicOperation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WriteOperationImplCopyWith<_$WriteOperationImpl> get copyWith =>
      __$$WriteOperationImplCopyWithImpl<_$WriteOperationImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String uuid, String name) read,
    required TResult Function(String uuid, String name, String value) write,
  }) {
    return write(uuid, name, value);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String uuid, String name)? read,
    TResult? Function(String uuid, String name, String value)? write,
  }) {
    return write?.call(uuid, name, value);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String uuid, String name)? read,
    TResult Function(String uuid, String name, String value)? write,
    required TResult orElse(),
  }) {
    if (write != null) {
      return write(uuid, name, value);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_ReadOperation value) read,
    required TResult Function(_WriteOperation value) write,
  }) {
    return write(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_ReadOperation value)? read,
    TResult? Function(_WriteOperation value)? write,
  }) {
    return write?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_ReadOperation value)? read,
    TResult Function(_WriteOperation value)? write,
    required TResult orElse(),
  }) {
    if (write != null) {
      return write(this);
    }
    return orElse();
  }
}

abstract class _WriteOperation implements BleCharacteristicOperation {
  const factory _WriteOperation(
      {required final String uuid,
      required final String name,
      required final String value}) = _$WriteOperationImpl;

  @override
  String get uuid;
  @override
  String get name;
  String get value;

  /// Create a copy of BleCharacteristicOperation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WriteOperationImplCopyWith<_$WriteOperationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$BleOperationResult {
  String get uuid => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String uuid, String? value) success,
    required TResult Function(String uuid, String message) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String uuid, String? value)? success,
    TResult? Function(String uuid, String message)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String uuid, String? value)? success,
    TResult Function(String uuid, String message)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_SuccessResult value) success,
    required TResult Function(_ErrorResult value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_SuccessResult value)? success,
    TResult? Function(_ErrorResult value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_SuccessResult value)? success,
    TResult Function(_ErrorResult value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;

  /// Create a copy of BleOperationResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BleOperationResultCopyWith<BleOperationResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BleOperationResultCopyWith<$Res> {
  factory $BleOperationResultCopyWith(
          BleOperationResult value, $Res Function(BleOperationResult) then) =
      _$BleOperationResultCopyWithImpl<$Res, BleOperationResult>;
  @useResult
  $Res call({String uuid});
}

/// @nodoc
class _$BleOperationResultCopyWithImpl<$Res, $Val extends BleOperationResult>
    implements $BleOperationResultCopyWith<$Res> {
  _$BleOperationResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BleOperationResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uuid = null,
  }) {
    return _then(_value.copyWith(
      uuid: null == uuid
          ? _value.uuid
          : uuid // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SuccessResultImplCopyWith<$Res>
    implements $BleOperationResultCopyWith<$Res> {
  factory _$$SuccessResultImplCopyWith(
          _$SuccessResultImpl value, $Res Function(_$SuccessResultImpl) then) =
      __$$SuccessResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String uuid, String? value});
}

/// @nodoc
class __$$SuccessResultImplCopyWithImpl<$Res>
    extends _$BleOperationResultCopyWithImpl<$Res, _$SuccessResultImpl>
    implements _$$SuccessResultImplCopyWith<$Res> {
  __$$SuccessResultImplCopyWithImpl(
      _$SuccessResultImpl _value, $Res Function(_$SuccessResultImpl) _then)
      : super(_value, _then);

  /// Create a copy of BleOperationResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uuid = null,
    Object? value = freezed,
  }) {
    return _then(_$SuccessResultImpl(
      uuid: null == uuid
          ? _value.uuid
          : uuid // ignore: cast_nullable_to_non_nullable
              as String,
      value: freezed == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$SuccessResultImpl implements _SuccessResult {
  const _$SuccessResultImpl({required this.uuid, this.value});

  @override
  final String uuid;
  @override
  final String? value;

  @override
  String toString() {
    return 'BleOperationResult.success(uuid: $uuid, value: $value)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuccessResultImpl &&
            (identical(other.uuid, uuid) || other.uuid == uuid) &&
            (identical(other.value, value) || other.value == value));
  }

  @override
  int get hashCode => Object.hash(runtimeType, uuid, value);

  /// Create a copy of BleOperationResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuccessResultImplCopyWith<_$SuccessResultImpl> get copyWith =>
      __$$SuccessResultImplCopyWithImpl<_$SuccessResultImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String uuid, String? value) success,
    required TResult Function(String uuid, String message) error,
  }) {
    return success(uuid, value);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String uuid, String? value)? success,
    TResult? Function(String uuid, String message)? error,
  }) {
    return success?.call(uuid, value);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String uuid, String? value)? success,
    TResult Function(String uuid, String message)? error,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(uuid, value);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_SuccessResult value) success,
    required TResult Function(_ErrorResult value) error,
  }) {
    return success(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_SuccessResult value)? success,
    TResult? Function(_ErrorResult value)? error,
  }) {
    return success?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_SuccessResult value)? success,
    TResult Function(_ErrorResult value)? error,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(this);
    }
    return orElse();
  }
}

abstract class _SuccessResult implements BleOperationResult {
  const factory _SuccessResult(
      {required final String uuid, final String? value}) = _$SuccessResultImpl;

  @override
  String get uuid;
  String? get value;

  /// Create a copy of BleOperationResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuccessResultImplCopyWith<_$SuccessResultImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ErrorResultImplCopyWith<$Res>
    implements $BleOperationResultCopyWith<$Res> {
  factory _$$ErrorResultImplCopyWith(
          _$ErrorResultImpl value, $Res Function(_$ErrorResultImpl) then) =
      __$$ErrorResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String uuid, String message});
}

/// @nodoc
class __$$ErrorResultImplCopyWithImpl<$Res>
    extends _$BleOperationResultCopyWithImpl<$Res, _$ErrorResultImpl>
    implements _$$ErrorResultImplCopyWith<$Res> {
  __$$ErrorResultImplCopyWithImpl(
      _$ErrorResultImpl _value, $Res Function(_$ErrorResultImpl) _then)
      : super(_value, _then);

  /// Create a copy of BleOperationResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uuid = null,
    Object? message = null,
  }) {
    return _then(_$ErrorResultImpl(
      uuid: null == uuid
          ? _value.uuid
          : uuid // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ErrorResultImpl implements _ErrorResult {
  const _$ErrorResultImpl({required this.uuid, required this.message});

  @override
  final String uuid;
  @override
  final String message;

  @override
  String toString() {
    return 'BleOperationResult.error(uuid: $uuid, message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorResultImpl &&
            (identical(other.uuid, uuid) || other.uuid == uuid) &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, uuid, message);

  /// Create a copy of BleOperationResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ErrorResultImplCopyWith<_$ErrorResultImpl> get copyWith =>
      __$$ErrorResultImplCopyWithImpl<_$ErrorResultImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String uuid, String? value) success,
    required TResult Function(String uuid, String message) error,
  }) {
    return error(uuid, message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String uuid, String? value)? success,
    TResult? Function(String uuid, String message)? error,
  }) {
    return error?.call(uuid, message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String uuid, String? value)? success,
    TResult Function(String uuid, String message)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(uuid, message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_SuccessResult value) success,
    required TResult Function(_ErrorResult value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_SuccessResult value)? success,
    TResult? Function(_ErrorResult value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_SuccessResult value)? success,
    TResult Function(_ErrorResult value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _ErrorResult implements BleOperationResult {
  const factory _ErrorResult(
      {required final String uuid,
      required final String message}) = _$ErrorResultImpl;

  @override
  String get uuid;
  String get message;

  /// Create a copy of BleOperationResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ErrorResultImplCopyWith<_$ErrorResultImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
