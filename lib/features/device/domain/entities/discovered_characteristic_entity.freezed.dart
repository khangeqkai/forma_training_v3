// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discovered_characteristic_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$DiscoveredCharacteristicEntity {
  String get uuid => throw _privateConstructorUsedError;
  String get serviceUuid => throw _privateConstructorUsedError;
  List<CharacteristicProperty> get properties =>
      throw _privateConstructorUsedError;
  String? get descriptiveText => throw _privateConstructorUsedError;
  String? get serviceName => throw _privateConstructorUsedError;
  String? get characteristicName => throw _privateConstructorUsedError;

  /// Create a copy of DiscoveredCharacteristicEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DiscoveredCharacteristicEntityCopyWith<DiscoveredCharacteristicEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DiscoveredCharacteristicEntityCopyWith<$Res> {
  factory $DiscoveredCharacteristicEntityCopyWith(
          DiscoveredCharacteristicEntity value,
          $Res Function(DiscoveredCharacteristicEntity) then) =
      _$DiscoveredCharacteristicEntityCopyWithImpl<$Res,
          DiscoveredCharacteristicEntity>;
  @useResult
  $Res call(
      {String uuid,
      String serviceUuid,
      List<CharacteristicProperty> properties,
      String? descriptiveText,
      String? serviceName,
      String? characteristicName});
}

/// @nodoc
class _$DiscoveredCharacteristicEntityCopyWithImpl<$Res,
        $Val extends DiscoveredCharacteristicEntity>
    implements $DiscoveredCharacteristicEntityCopyWith<$Res> {
  _$DiscoveredCharacteristicEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DiscoveredCharacteristicEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uuid = null,
    Object? serviceUuid = null,
    Object? properties = null,
    Object? descriptiveText = freezed,
    Object? serviceName = freezed,
    Object? characteristicName = freezed,
  }) {
    return _then(_value.copyWith(
      uuid: null == uuid
          ? _value.uuid
          : uuid // ignore: cast_nullable_to_non_nullable
              as String,
      serviceUuid: null == serviceUuid
          ? _value.serviceUuid
          : serviceUuid // ignore: cast_nullable_to_non_nullable
              as String,
      properties: null == properties
          ? _value.properties
          : properties // ignore: cast_nullable_to_non_nullable
              as List<CharacteristicProperty>,
      descriptiveText: freezed == descriptiveText
          ? _value.descriptiveText
          : descriptiveText // ignore: cast_nullable_to_non_nullable
              as String?,
      serviceName: freezed == serviceName
          ? _value.serviceName
          : serviceName // ignore: cast_nullable_to_non_nullable
              as String?,
      characteristicName: freezed == characteristicName
          ? _value.characteristicName
          : characteristicName // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DiscoveredCharacteristicEntityImplCopyWith<$Res>
    implements $DiscoveredCharacteristicEntityCopyWith<$Res> {
  factory _$$DiscoveredCharacteristicEntityImplCopyWith(
          _$DiscoveredCharacteristicEntityImpl value,
          $Res Function(_$DiscoveredCharacteristicEntityImpl) then) =
      __$$DiscoveredCharacteristicEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String uuid,
      String serviceUuid,
      List<CharacteristicProperty> properties,
      String? descriptiveText,
      String? serviceName,
      String? characteristicName});
}

/// @nodoc
class __$$DiscoveredCharacteristicEntityImplCopyWithImpl<$Res>
    extends _$DiscoveredCharacteristicEntityCopyWithImpl<$Res,
        _$DiscoveredCharacteristicEntityImpl>
    implements _$$DiscoveredCharacteristicEntityImplCopyWith<$Res> {
  __$$DiscoveredCharacteristicEntityImplCopyWithImpl(
      _$DiscoveredCharacteristicEntityImpl _value,
      $Res Function(_$DiscoveredCharacteristicEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of DiscoveredCharacteristicEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uuid = null,
    Object? serviceUuid = null,
    Object? properties = null,
    Object? descriptiveText = freezed,
    Object? serviceName = freezed,
    Object? characteristicName = freezed,
  }) {
    return _then(_$DiscoveredCharacteristicEntityImpl(
      uuid: null == uuid
          ? _value.uuid
          : uuid // ignore: cast_nullable_to_non_nullable
              as String,
      serviceUuid: null == serviceUuid
          ? _value.serviceUuid
          : serviceUuid // ignore: cast_nullable_to_non_nullable
              as String,
      properties: null == properties
          ? _value._properties
          : properties // ignore: cast_nullable_to_non_nullable
              as List<CharacteristicProperty>,
      descriptiveText: freezed == descriptiveText
          ? _value.descriptiveText
          : descriptiveText // ignore: cast_nullable_to_non_nullable
              as String?,
      serviceName: freezed == serviceName
          ? _value.serviceName
          : serviceName // ignore: cast_nullable_to_non_nullable
              as String?,
      characteristicName: freezed == characteristicName
          ? _value.characteristicName
          : characteristicName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$DiscoveredCharacteristicEntityImpl
    implements _DiscoveredCharacteristicEntity {
  const _$DiscoveredCharacteristicEntityImpl(
      {required this.uuid,
      required this.serviceUuid,
      required final List<CharacteristicProperty> properties,
      this.descriptiveText,
      this.serviceName,
      this.characteristicName})
      : _properties = properties;

  @override
  final String uuid;
  @override
  final String serviceUuid;
  final List<CharacteristicProperty> _properties;
  @override
  List<CharacteristicProperty> get properties {
    if (_properties is EqualUnmodifiableListView) return _properties;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_properties);
  }

  @override
  final String? descriptiveText;
  @override
  final String? serviceName;
  @override
  final String? characteristicName;

  @override
  String toString() {
    return 'DiscoveredCharacteristicEntity(uuid: $uuid, serviceUuid: $serviceUuid, properties: $properties, descriptiveText: $descriptiveText, serviceName: $serviceName, characteristicName: $characteristicName)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DiscoveredCharacteristicEntityImpl &&
            (identical(other.uuid, uuid) || other.uuid == uuid) &&
            (identical(other.serviceUuid, serviceUuid) ||
                other.serviceUuid == serviceUuid) &&
            const DeepCollectionEquality()
                .equals(other._properties, _properties) &&
            (identical(other.descriptiveText, descriptiveText) ||
                other.descriptiveText == descriptiveText) &&
            (identical(other.serviceName, serviceName) ||
                other.serviceName == serviceName) &&
            (identical(other.characteristicName, characteristicName) ||
                other.characteristicName == characteristicName));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      uuid,
      serviceUuid,
      const DeepCollectionEquality().hash(_properties),
      descriptiveText,
      serviceName,
      characteristicName);

  /// Create a copy of DiscoveredCharacteristicEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DiscoveredCharacteristicEntityImplCopyWith<
          _$DiscoveredCharacteristicEntityImpl>
      get copyWith => __$$DiscoveredCharacteristicEntityImplCopyWithImpl<
          _$DiscoveredCharacteristicEntityImpl>(this, _$identity);
}

abstract class _DiscoveredCharacteristicEntity
    implements DiscoveredCharacteristicEntity {
  const factory _DiscoveredCharacteristicEntity(
      {required final String uuid,
      required final String serviceUuid,
      required final List<CharacteristicProperty> properties,
      final String? descriptiveText,
      final String? serviceName,
      final String? characteristicName}) = _$DiscoveredCharacteristicEntityImpl;

  @override
  String get uuid;
  @override
  String get serviceUuid;
  @override
  List<CharacteristicProperty> get properties;
  @override
  String? get descriptiveText;
  @override
  String? get serviceName;
  @override
  String? get characteristicName;

  /// Create a copy of DiscoveredCharacteristicEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DiscoveredCharacteristicEntityImplCopyWith<
          _$DiscoveredCharacteristicEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$CharacteristicProperty {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() read,
    required TResult Function() write,
    required TResult Function() notify,
    required TResult Function() indicate,
    required TResult Function() writeWithoutResponse,
    required TResult Function() broadcast,
    required TResult Function() extendedProperties,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? read,
    TResult? Function()? write,
    TResult? Function()? notify,
    TResult? Function()? indicate,
    TResult? Function()? writeWithoutResponse,
    TResult? Function()? broadcast,
    TResult? Function()? extendedProperties,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? read,
    TResult Function()? write,
    TResult Function()? notify,
    TResult Function()? indicate,
    TResult Function()? writeWithoutResponse,
    TResult Function()? broadcast,
    TResult Function()? extendedProperties,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Read value) read,
    required TResult Function(_Write value) write,
    required TResult Function(_Notify value) notify,
    required TResult Function(_Indicate value) indicate,
    required TResult Function(_WriteWithoutResponse value) writeWithoutResponse,
    required TResult Function(_Broadcast value) broadcast,
    required TResult Function(_ExtendedProperties value) extendedProperties,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Read value)? read,
    TResult? Function(_Write value)? write,
    TResult? Function(_Notify value)? notify,
    TResult? Function(_Indicate value)? indicate,
    TResult? Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult? Function(_Broadcast value)? broadcast,
    TResult? Function(_ExtendedProperties value)? extendedProperties,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Read value)? read,
    TResult Function(_Write value)? write,
    TResult Function(_Notify value)? notify,
    TResult Function(_Indicate value)? indicate,
    TResult Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult Function(_Broadcast value)? broadcast,
    TResult Function(_ExtendedProperties value)? extendedProperties,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CharacteristicPropertyCopyWith<$Res> {
  factory $CharacteristicPropertyCopyWith(CharacteristicProperty value,
          $Res Function(CharacteristicProperty) then) =
      _$CharacteristicPropertyCopyWithImpl<$Res, CharacteristicProperty>;
}

/// @nodoc
class _$CharacteristicPropertyCopyWithImpl<$Res,
        $Val extends CharacteristicProperty>
    implements $CharacteristicPropertyCopyWith<$Res> {
  _$CharacteristicPropertyCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CharacteristicProperty
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$ReadImplCopyWith<$Res> {
  factory _$$ReadImplCopyWith(
          _$ReadImpl value, $Res Function(_$ReadImpl) then) =
      __$$ReadImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ReadImplCopyWithImpl<$Res>
    extends _$CharacteristicPropertyCopyWithImpl<$Res, _$ReadImpl>
    implements _$$ReadImplCopyWith<$Res> {
  __$$ReadImplCopyWithImpl(_$ReadImpl _value, $Res Function(_$ReadImpl) _then)
      : super(_value, _then);

  /// Create a copy of CharacteristicProperty
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ReadImpl implements _Read {
  const _$ReadImpl();

  @override
  String toString() {
    return 'CharacteristicProperty.read()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ReadImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() read,
    required TResult Function() write,
    required TResult Function() notify,
    required TResult Function() indicate,
    required TResult Function() writeWithoutResponse,
    required TResult Function() broadcast,
    required TResult Function() extendedProperties,
  }) {
    return read();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? read,
    TResult? Function()? write,
    TResult? Function()? notify,
    TResult? Function()? indicate,
    TResult? Function()? writeWithoutResponse,
    TResult? Function()? broadcast,
    TResult? Function()? extendedProperties,
  }) {
    return read?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? read,
    TResult Function()? write,
    TResult Function()? notify,
    TResult Function()? indicate,
    TResult Function()? writeWithoutResponse,
    TResult Function()? broadcast,
    TResult Function()? extendedProperties,
    required TResult orElse(),
  }) {
    if (read != null) {
      return read();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Read value) read,
    required TResult Function(_Write value) write,
    required TResult Function(_Notify value) notify,
    required TResult Function(_Indicate value) indicate,
    required TResult Function(_WriteWithoutResponse value) writeWithoutResponse,
    required TResult Function(_Broadcast value) broadcast,
    required TResult Function(_ExtendedProperties value) extendedProperties,
  }) {
    return read(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Read value)? read,
    TResult? Function(_Write value)? write,
    TResult? Function(_Notify value)? notify,
    TResult? Function(_Indicate value)? indicate,
    TResult? Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult? Function(_Broadcast value)? broadcast,
    TResult? Function(_ExtendedProperties value)? extendedProperties,
  }) {
    return read?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Read value)? read,
    TResult Function(_Write value)? write,
    TResult Function(_Notify value)? notify,
    TResult Function(_Indicate value)? indicate,
    TResult Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult Function(_Broadcast value)? broadcast,
    TResult Function(_ExtendedProperties value)? extendedProperties,
    required TResult orElse(),
  }) {
    if (read != null) {
      return read(this);
    }
    return orElse();
  }
}

abstract class _Read implements CharacteristicProperty {
  const factory _Read() = _$ReadImpl;
}

/// @nodoc
abstract class _$$WriteImplCopyWith<$Res> {
  factory _$$WriteImplCopyWith(
          _$WriteImpl value, $Res Function(_$WriteImpl) then) =
      __$$WriteImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$WriteImplCopyWithImpl<$Res>
    extends _$CharacteristicPropertyCopyWithImpl<$Res, _$WriteImpl>
    implements _$$WriteImplCopyWith<$Res> {
  __$$WriteImplCopyWithImpl(
      _$WriteImpl _value, $Res Function(_$WriteImpl) _then)
      : super(_value, _then);

  /// Create a copy of CharacteristicProperty
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$WriteImpl implements _Write {
  const _$WriteImpl();

  @override
  String toString() {
    return 'CharacteristicProperty.write()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$WriteImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() read,
    required TResult Function() write,
    required TResult Function() notify,
    required TResult Function() indicate,
    required TResult Function() writeWithoutResponse,
    required TResult Function() broadcast,
    required TResult Function() extendedProperties,
  }) {
    return write();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? read,
    TResult? Function()? write,
    TResult? Function()? notify,
    TResult? Function()? indicate,
    TResult? Function()? writeWithoutResponse,
    TResult? Function()? broadcast,
    TResult? Function()? extendedProperties,
  }) {
    return write?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? read,
    TResult Function()? write,
    TResult Function()? notify,
    TResult Function()? indicate,
    TResult Function()? writeWithoutResponse,
    TResult Function()? broadcast,
    TResult Function()? extendedProperties,
    required TResult orElse(),
  }) {
    if (write != null) {
      return write();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Read value) read,
    required TResult Function(_Write value) write,
    required TResult Function(_Notify value) notify,
    required TResult Function(_Indicate value) indicate,
    required TResult Function(_WriteWithoutResponse value) writeWithoutResponse,
    required TResult Function(_Broadcast value) broadcast,
    required TResult Function(_ExtendedProperties value) extendedProperties,
  }) {
    return write(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Read value)? read,
    TResult? Function(_Write value)? write,
    TResult? Function(_Notify value)? notify,
    TResult? Function(_Indicate value)? indicate,
    TResult? Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult? Function(_Broadcast value)? broadcast,
    TResult? Function(_ExtendedProperties value)? extendedProperties,
  }) {
    return write?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Read value)? read,
    TResult Function(_Write value)? write,
    TResult Function(_Notify value)? notify,
    TResult Function(_Indicate value)? indicate,
    TResult Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult Function(_Broadcast value)? broadcast,
    TResult Function(_ExtendedProperties value)? extendedProperties,
    required TResult orElse(),
  }) {
    if (write != null) {
      return write(this);
    }
    return orElse();
  }
}

abstract class _Write implements CharacteristicProperty {
  const factory _Write() = _$WriteImpl;
}

/// @nodoc
abstract class _$$NotifyImplCopyWith<$Res> {
  factory _$$NotifyImplCopyWith(
          _$NotifyImpl value, $Res Function(_$NotifyImpl) then) =
      __$$NotifyImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$NotifyImplCopyWithImpl<$Res>
    extends _$CharacteristicPropertyCopyWithImpl<$Res, _$NotifyImpl>
    implements _$$NotifyImplCopyWith<$Res> {
  __$$NotifyImplCopyWithImpl(
      _$NotifyImpl _value, $Res Function(_$NotifyImpl) _then)
      : super(_value, _then);

  /// Create a copy of CharacteristicProperty
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$NotifyImpl implements _Notify {
  const _$NotifyImpl();

  @override
  String toString() {
    return 'CharacteristicProperty.notify()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$NotifyImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() read,
    required TResult Function() write,
    required TResult Function() notify,
    required TResult Function() indicate,
    required TResult Function() writeWithoutResponse,
    required TResult Function() broadcast,
    required TResult Function() extendedProperties,
  }) {
    return notify();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? read,
    TResult? Function()? write,
    TResult? Function()? notify,
    TResult? Function()? indicate,
    TResult? Function()? writeWithoutResponse,
    TResult? Function()? broadcast,
    TResult? Function()? extendedProperties,
  }) {
    return notify?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? read,
    TResult Function()? write,
    TResult Function()? notify,
    TResult Function()? indicate,
    TResult Function()? writeWithoutResponse,
    TResult Function()? broadcast,
    TResult Function()? extendedProperties,
    required TResult orElse(),
  }) {
    if (notify != null) {
      return notify();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Read value) read,
    required TResult Function(_Write value) write,
    required TResult Function(_Notify value) notify,
    required TResult Function(_Indicate value) indicate,
    required TResult Function(_WriteWithoutResponse value) writeWithoutResponse,
    required TResult Function(_Broadcast value) broadcast,
    required TResult Function(_ExtendedProperties value) extendedProperties,
  }) {
    return notify(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Read value)? read,
    TResult? Function(_Write value)? write,
    TResult? Function(_Notify value)? notify,
    TResult? Function(_Indicate value)? indicate,
    TResult? Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult? Function(_Broadcast value)? broadcast,
    TResult? Function(_ExtendedProperties value)? extendedProperties,
  }) {
    return notify?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Read value)? read,
    TResult Function(_Write value)? write,
    TResult Function(_Notify value)? notify,
    TResult Function(_Indicate value)? indicate,
    TResult Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult Function(_Broadcast value)? broadcast,
    TResult Function(_ExtendedProperties value)? extendedProperties,
    required TResult orElse(),
  }) {
    if (notify != null) {
      return notify(this);
    }
    return orElse();
  }
}

abstract class _Notify implements CharacteristicProperty {
  const factory _Notify() = _$NotifyImpl;
}

/// @nodoc
abstract class _$$IndicateImplCopyWith<$Res> {
  factory _$$IndicateImplCopyWith(
          _$IndicateImpl value, $Res Function(_$IndicateImpl) then) =
      __$$IndicateImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$IndicateImplCopyWithImpl<$Res>
    extends _$CharacteristicPropertyCopyWithImpl<$Res, _$IndicateImpl>
    implements _$$IndicateImplCopyWith<$Res> {
  __$$IndicateImplCopyWithImpl(
      _$IndicateImpl _value, $Res Function(_$IndicateImpl) _then)
      : super(_value, _then);

  /// Create a copy of CharacteristicProperty
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$IndicateImpl implements _Indicate {
  const _$IndicateImpl();

  @override
  String toString() {
    return 'CharacteristicProperty.indicate()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$IndicateImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() read,
    required TResult Function() write,
    required TResult Function() notify,
    required TResult Function() indicate,
    required TResult Function() writeWithoutResponse,
    required TResult Function() broadcast,
    required TResult Function() extendedProperties,
  }) {
    return indicate();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? read,
    TResult? Function()? write,
    TResult? Function()? notify,
    TResult? Function()? indicate,
    TResult? Function()? writeWithoutResponse,
    TResult? Function()? broadcast,
    TResult? Function()? extendedProperties,
  }) {
    return indicate?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? read,
    TResult Function()? write,
    TResult Function()? notify,
    TResult Function()? indicate,
    TResult Function()? writeWithoutResponse,
    TResult Function()? broadcast,
    TResult Function()? extendedProperties,
    required TResult orElse(),
  }) {
    if (indicate != null) {
      return indicate();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Read value) read,
    required TResult Function(_Write value) write,
    required TResult Function(_Notify value) notify,
    required TResult Function(_Indicate value) indicate,
    required TResult Function(_WriteWithoutResponse value) writeWithoutResponse,
    required TResult Function(_Broadcast value) broadcast,
    required TResult Function(_ExtendedProperties value) extendedProperties,
  }) {
    return indicate(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Read value)? read,
    TResult? Function(_Write value)? write,
    TResult? Function(_Notify value)? notify,
    TResult? Function(_Indicate value)? indicate,
    TResult? Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult? Function(_Broadcast value)? broadcast,
    TResult? Function(_ExtendedProperties value)? extendedProperties,
  }) {
    return indicate?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Read value)? read,
    TResult Function(_Write value)? write,
    TResult Function(_Notify value)? notify,
    TResult Function(_Indicate value)? indicate,
    TResult Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult Function(_Broadcast value)? broadcast,
    TResult Function(_ExtendedProperties value)? extendedProperties,
    required TResult orElse(),
  }) {
    if (indicate != null) {
      return indicate(this);
    }
    return orElse();
  }
}

abstract class _Indicate implements CharacteristicProperty {
  const factory _Indicate() = _$IndicateImpl;
}

/// @nodoc
abstract class _$$WriteWithoutResponseImplCopyWith<$Res> {
  factory _$$WriteWithoutResponseImplCopyWith(_$WriteWithoutResponseImpl value,
          $Res Function(_$WriteWithoutResponseImpl) then) =
      __$$WriteWithoutResponseImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$WriteWithoutResponseImplCopyWithImpl<$Res>
    extends _$CharacteristicPropertyCopyWithImpl<$Res,
        _$WriteWithoutResponseImpl>
    implements _$$WriteWithoutResponseImplCopyWith<$Res> {
  __$$WriteWithoutResponseImplCopyWithImpl(_$WriteWithoutResponseImpl _value,
      $Res Function(_$WriteWithoutResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of CharacteristicProperty
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$WriteWithoutResponseImpl implements _WriteWithoutResponse {
  const _$WriteWithoutResponseImpl();

  @override
  String toString() {
    return 'CharacteristicProperty.writeWithoutResponse()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WriteWithoutResponseImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() read,
    required TResult Function() write,
    required TResult Function() notify,
    required TResult Function() indicate,
    required TResult Function() writeWithoutResponse,
    required TResult Function() broadcast,
    required TResult Function() extendedProperties,
  }) {
    return writeWithoutResponse();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? read,
    TResult? Function()? write,
    TResult? Function()? notify,
    TResult? Function()? indicate,
    TResult? Function()? writeWithoutResponse,
    TResult? Function()? broadcast,
    TResult? Function()? extendedProperties,
  }) {
    return writeWithoutResponse?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? read,
    TResult Function()? write,
    TResult Function()? notify,
    TResult Function()? indicate,
    TResult Function()? writeWithoutResponse,
    TResult Function()? broadcast,
    TResult Function()? extendedProperties,
    required TResult orElse(),
  }) {
    if (writeWithoutResponse != null) {
      return writeWithoutResponse();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Read value) read,
    required TResult Function(_Write value) write,
    required TResult Function(_Notify value) notify,
    required TResult Function(_Indicate value) indicate,
    required TResult Function(_WriteWithoutResponse value) writeWithoutResponse,
    required TResult Function(_Broadcast value) broadcast,
    required TResult Function(_ExtendedProperties value) extendedProperties,
  }) {
    return writeWithoutResponse(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Read value)? read,
    TResult? Function(_Write value)? write,
    TResult? Function(_Notify value)? notify,
    TResult? Function(_Indicate value)? indicate,
    TResult? Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult? Function(_Broadcast value)? broadcast,
    TResult? Function(_ExtendedProperties value)? extendedProperties,
  }) {
    return writeWithoutResponse?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Read value)? read,
    TResult Function(_Write value)? write,
    TResult Function(_Notify value)? notify,
    TResult Function(_Indicate value)? indicate,
    TResult Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult Function(_Broadcast value)? broadcast,
    TResult Function(_ExtendedProperties value)? extendedProperties,
    required TResult orElse(),
  }) {
    if (writeWithoutResponse != null) {
      return writeWithoutResponse(this);
    }
    return orElse();
  }
}

abstract class _WriteWithoutResponse implements CharacteristicProperty {
  const factory _WriteWithoutResponse() = _$WriteWithoutResponseImpl;
}

/// @nodoc
abstract class _$$BroadcastImplCopyWith<$Res> {
  factory _$$BroadcastImplCopyWith(
          _$BroadcastImpl value, $Res Function(_$BroadcastImpl) then) =
      __$$BroadcastImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$BroadcastImplCopyWithImpl<$Res>
    extends _$CharacteristicPropertyCopyWithImpl<$Res, _$BroadcastImpl>
    implements _$$BroadcastImplCopyWith<$Res> {
  __$$BroadcastImplCopyWithImpl(
      _$BroadcastImpl _value, $Res Function(_$BroadcastImpl) _then)
      : super(_value, _then);

  /// Create a copy of CharacteristicProperty
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$BroadcastImpl implements _Broadcast {
  const _$BroadcastImpl();

  @override
  String toString() {
    return 'CharacteristicProperty.broadcast()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$BroadcastImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() read,
    required TResult Function() write,
    required TResult Function() notify,
    required TResult Function() indicate,
    required TResult Function() writeWithoutResponse,
    required TResult Function() broadcast,
    required TResult Function() extendedProperties,
  }) {
    return broadcast();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? read,
    TResult? Function()? write,
    TResult? Function()? notify,
    TResult? Function()? indicate,
    TResult? Function()? writeWithoutResponse,
    TResult? Function()? broadcast,
    TResult? Function()? extendedProperties,
  }) {
    return broadcast?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? read,
    TResult Function()? write,
    TResult Function()? notify,
    TResult Function()? indicate,
    TResult Function()? writeWithoutResponse,
    TResult Function()? broadcast,
    TResult Function()? extendedProperties,
    required TResult orElse(),
  }) {
    if (broadcast != null) {
      return broadcast();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Read value) read,
    required TResult Function(_Write value) write,
    required TResult Function(_Notify value) notify,
    required TResult Function(_Indicate value) indicate,
    required TResult Function(_WriteWithoutResponse value) writeWithoutResponse,
    required TResult Function(_Broadcast value) broadcast,
    required TResult Function(_ExtendedProperties value) extendedProperties,
  }) {
    return broadcast(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Read value)? read,
    TResult? Function(_Write value)? write,
    TResult? Function(_Notify value)? notify,
    TResult? Function(_Indicate value)? indicate,
    TResult? Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult? Function(_Broadcast value)? broadcast,
    TResult? Function(_ExtendedProperties value)? extendedProperties,
  }) {
    return broadcast?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Read value)? read,
    TResult Function(_Write value)? write,
    TResult Function(_Notify value)? notify,
    TResult Function(_Indicate value)? indicate,
    TResult Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult Function(_Broadcast value)? broadcast,
    TResult Function(_ExtendedProperties value)? extendedProperties,
    required TResult orElse(),
  }) {
    if (broadcast != null) {
      return broadcast(this);
    }
    return orElse();
  }
}

abstract class _Broadcast implements CharacteristicProperty {
  const factory _Broadcast() = _$BroadcastImpl;
}

/// @nodoc
abstract class _$$ExtendedPropertiesImplCopyWith<$Res> {
  factory _$$ExtendedPropertiesImplCopyWith(_$ExtendedPropertiesImpl value,
          $Res Function(_$ExtendedPropertiesImpl) then) =
      __$$ExtendedPropertiesImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ExtendedPropertiesImplCopyWithImpl<$Res>
    extends _$CharacteristicPropertyCopyWithImpl<$Res, _$ExtendedPropertiesImpl>
    implements _$$ExtendedPropertiesImplCopyWith<$Res> {
  __$$ExtendedPropertiesImplCopyWithImpl(_$ExtendedPropertiesImpl _value,
      $Res Function(_$ExtendedPropertiesImpl) _then)
      : super(_value, _then);

  /// Create a copy of CharacteristicProperty
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ExtendedPropertiesImpl implements _ExtendedProperties {
  const _$ExtendedPropertiesImpl();

  @override
  String toString() {
    return 'CharacteristicProperty.extendedProperties()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ExtendedPropertiesImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() read,
    required TResult Function() write,
    required TResult Function() notify,
    required TResult Function() indicate,
    required TResult Function() writeWithoutResponse,
    required TResult Function() broadcast,
    required TResult Function() extendedProperties,
  }) {
    return extendedProperties();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? read,
    TResult? Function()? write,
    TResult? Function()? notify,
    TResult? Function()? indicate,
    TResult? Function()? writeWithoutResponse,
    TResult? Function()? broadcast,
    TResult? Function()? extendedProperties,
  }) {
    return extendedProperties?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? read,
    TResult Function()? write,
    TResult Function()? notify,
    TResult Function()? indicate,
    TResult Function()? writeWithoutResponse,
    TResult Function()? broadcast,
    TResult Function()? extendedProperties,
    required TResult orElse(),
  }) {
    if (extendedProperties != null) {
      return extendedProperties();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Read value) read,
    required TResult Function(_Write value) write,
    required TResult Function(_Notify value) notify,
    required TResult Function(_Indicate value) indicate,
    required TResult Function(_WriteWithoutResponse value) writeWithoutResponse,
    required TResult Function(_Broadcast value) broadcast,
    required TResult Function(_ExtendedProperties value) extendedProperties,
  }) {
    return extendedProperties(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Read value)? read,
    TResult? Function(_Write value)? write,
    TResult? Function(_Notify value)? notify,
    TResult? Function(_Indicate value)? indicate,
    TResult? Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult? Function(_Broadcast value)? broadcast,
    TResult? Function(_ExtendedProperties value)? extendedProperties,
  }) {
    return extendedProperties?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Read value)? read,
    TResult Function(_Write value)? write,
    TResult Function(_Notify value)? notify,
    TResult Function(_Indicate value)? indicate,
    TResult Function(_WriteWithoutResponse value)? writeWithoutResponse,
    TResult Function(_Broadcast value)? broadcast,
    TResult Function(_ExtendedProperties value)? extendedProperties,
    required TResult orElse(),
  }) {
    if (extendedProperties != null) {
      return extendedProperties(this);
    }
    return orElse();
  }
}

abstract class _ExtendedProperties implements CharacteristicProperty {
  const factory _ExtendedProperties() = _$ExtendedPropertiesImpl;
}
