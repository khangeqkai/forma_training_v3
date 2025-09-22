// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'endurance_profile_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SetConfig _$SetConfigFromJson(Map<String, dynamic> json) {
  return _SetConfig.fromJson(json);
}

/// @nodoc
mixin _$SetConfig {
  int get reps => throw _privateConstructorUsedError;
  int get power => throw _privateConstructorUsedError;

  /// Serializes this SetConfig to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SetConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SetConfigCopyWith<SetConfig> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SetConfigCopyWith<$Res> {
  factory $SetConfigCopyWith(SetConfig value, $Res Function(SetConfig) then) =
      _$SetConfigCopyWithImpl<$Res, SetConfig>;
  @useResult
  $Res call({int reps, int power});
}

/// @nodoc
class _$SetConfigCopyWithImpl<$Res, $Val extends SetConfig>
    implements $SetConfigCopyWith<$Res> {
  _$SetConfigCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SetConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? reps = null,
    Object? power = null,
  }) {
    return _then(_value.copyWith(
      reps: null == reps
          ? _value.reps
          : reps // ignore: cast_nullable_to_non_nullable
              as int,
      power: null == power
          ? _value.power
          : power // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SetConfigImplCopyWith<$Res>
    implements $SetConfigCopyWith<$Res> {
  factory _$$SetConfigImplCopyWith(
          _$SetConfigImpl value, $Res Function(_$SetConfigImpl) then) =
      __$$SetConfigImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int reps, int power});
}

/// @nodoc
class __$$SetConfigImplCopyWithImpl<$Res>
    extends _$SetConfigCopyWithImpl<$Res, _$SetConfigImpl>
    implements _$$SetConfigImplCopyWith<$Res> {
  __$$SetConfigImplCopyWithImpl(
      _$SetConfigImpl _value, $Res Function(_$SetConfigImpl) _then)
      : super(_value, _then);

  /// Create a copy of SetConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? reps = null,
    Object? power = null,
  }) {
    return _then(_$SetConfigImpl(
      reps: null == reps
          ? _value.reps
          : reps // ignore: cast_nullable_to_non_nullable
              as int,
      power: null == power
          ? _value.power
          : power // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SetConfigImpl implements _SetConfig {
  const _$SetConfigImpl({required this.reps, required this.power});

  factory _$SetConfigImpl.fromJson(Map<String, dynamic> json) =>
      _$$SetConfigImplFromJson(json);

  @override
  final int reps;
  @override
  final int power;

  @override
  String toString() {
    return 'SetConfig(reps: $reps, power: $power)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SetConfigImpl &&
            (identical(other.reps, reps) || other.reps == reps) &&
            (identical(other.power, power) || other.power == power));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, reps, power);

  /// Create a copy of SetConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SetConfigImplCopyWith<_$SetConfigImpl> get copyWith =>
      __$$SetConfigImplCopyWithImpl<_$SetConfigImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SetConfigImplToJson(
      this,
    );
  }
}

abstract class _SetConfig implements SetConfig {
  const factory _SetConfig(
      {required final int reps, required final int power}) = _$SetConfigImpl;

  factory _SetConfig.fromJson(Map<String, dynamic> json) =
      _$SetConfigImpl.fromJson;

  @override
  int get reps;
  @override
  int get power;

  /// Create a copy of SetConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SetConfigImplCopyWith<_$SetConfigImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

EnduranceProfileEntity _$EnduranceProfileEntityFromJson(
    Map<String, dynamic> json) {
  return _EnduranceProfileEntity.fromJson(json);
}

/// @nodoc
mixin _$EnduranceProfileEntity {
  String get id => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  int get workDurationSeconds => throw _privateConstructorUsedError;
  int get restDurationSeconds => throw _privateConstructorUsedError;
  List<SetConfig> get setsConfig =>
      throw _privateConstructorUsedError; // New single source of truth
  int get restBetweenSetsSeconds =>
      throw _privateConstructorUsedError; // Default 5 minutes
  TargetHands get targetHands => throw _privateConstructorUsedError;
  PowerMode get powerMode => throw _privateConstructorUsedError;
  String? get iconName => throw _privateConstructorUsedError;
  bool get isDefault =>
      throw _privateConstructorUsedError; // Device selection for target calculations
  String? get preferredDeviceId =>
      throw _privateConstructorUsedError; // Grace period for being out of target zone before marking rep as failed
  int get outOfZoneGracePeriodSeconds =>
      throw _privateConstructorUsedError; // Order for drag and drop functionality
  int get order => throw _privateConstructorUsedError;

  /// Serializes this EnduranceProfileEntity to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EnduranceProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EnduranceProfileEntityCopyWith<EnduranceProfileEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EnduranceProfileEntityCopyWith<$Res> {
  factory $EnduranceProfileEntityCopyWith(EnduranceProfileEntity value,
          $Res Function(EnduranceProfileEntity) then) =
      _$EnduranceProfileEntityCopyWithImpl<$Res, EnduranceProfileEntity>;
  @useResult
  $Res call(
      {String id,
      String userId,
      String name,
      int workDurationSeconds,
      int restDurationSeconds,
      List<SetConfig> setsConfig,
      int restBetweenSetsSeconds,
      TargetHands targetHands,
      PowerMode powerMode,
      String? iconName,
      bool isDefault,
      String? preferredDeviceId,
      int outOfZoneGracePeriodSeconds,
      int order});
}

/// @nodoc
class _$EnduranceProfileEntityCopyWithImpl<$Res,
        $Val extends EnduranceProfileEntity>
    implements $EnduranceProfileEntityCopyWith<$Res> {
  _$EnduranceProfileEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EnduranceProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? workDurationSeconds = null,
    Object? restDurationSeconds = null,
    Object? setsConfig = null,
    Object? restBetweenSetsSeconds = null,
    Object? targetHands = null,
    Object? powerMode = null,
    Object? iconName = freezed,
    Object? isDefault = null,
    Object? preferredDeviceId = freezed,
    Object? outOfZoneGracePeriodSeconds = null,
    Object? order = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      workDurationSeconds: null == workDurationSeconds
          ? _value.workDurationSeconds
          : workDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      restDurationSeconds: null == restDurationSeconds
          ? _value.restDurationSeconds
          : restDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      setsConfig: null == setsConfig
          ? _value.setsConfig
          : setsConfig // ignore: cast_nullable_to_non_nullable
              as List<SetConfig>,
      restBetweenSetsSeconds: null == restBetweenSetsSeconds
          ? _value.restBetweenSetsSeconds
          : restBetweenSetsSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      targetHands: null == targetHands
          ? _value.targetHands
          : targetHands // ignore: cast_nullable_to_non_nullable
              as TargetHands,
      powerMode: null == powerMode
          ? _value.powerMode
          : powerMode // ignore: cast_nullable_to_non_nullable
              as PowerMode,
      iconName: freezed == iconName
          ? _value.iconName
          : iconName // ignore: cast_nullable_to_non_nullable
              as String?,
      isDefault: null == isDefault
          ? _value.isDefault
          : isDefault // ignore: cast_nullable_to_non_nullable
              as bool,
      preferredDeviceId: freezed == preferredDeviceId
          ? _value.preferredDeviceId
          : preferredDeviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      outOfZoneGracePeriodSeconds: null == outOfZoneGracePeriodSeconds
          ? _value.outOfZoneGracePeriodSeconds
          : outOfZoneGracePeriodSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      order: null == order
          ? _value.order
          : order // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EnduranceProfileEntityImplCopyWith<$Res>
    implements $EnduranceProfileEntityCopyWith<$Res> {
  factory _$$EnduranceProfileEntityImplCopyWith(
          _$EnduranceProfileEntityImpl value,
          $Res Function(_$EnduranceProfileEntityImpl) then) =
      __$$EnduranceProfileEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String userId,
      String name,
      int workDurationSeconds,
      int restDurationSeconds,
      List<SetConfig> setsConfig,
      int restBetweenSetsSeconds,
      TargetHands targetHands,
      PowerMode powerMode,
      String? iconName,
      bool isDefault,
      String? preferredDeviceId,
      int outOfZoneGracePeriodSeconds,
      int order});
}

/// @nodoc
class __$$EnduranceProfileEntityImplCopyWithImpl<$Res>
    extends _$EnduranceProfileEntityCopyWithImpl<$Res,
        _$EnduranceProfileEntityImpl>
    implements _$$EnduranceProfileEntityImplCopyWith<$Res> {
  __$$EnduranceProfileEntityImplCopyWithImpl(
      _$EnduranceProfileEntityImpl _value,
      $Res Function(_$EnduranceProfileEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of EnduranceProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? workDurationSeconds = null,
    Object? restDurationSeconds = null,
    Object? setsConfig = null,
    Object? restBetweenSetsSeconds = null,
    Object? targetHands = null,
    Object? powerMode = null,
    Object? iconName = freezed,
    Object? isDefault = null,
    Object? preferredDeviceId = freezed,
    Object? outOfZoneGracePeriodSeconds = null,
    Object? order = null,
  }) {
    return _then(_$EnduranceProfileEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      workDurationSeconds: null == workDurationSeconds
          ? _value.workDurationSeconds
          : workDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      restDurationSeconds: null == restDurationSeconds
          ? _value.restDurationSeconds
          : restDurationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      setsConfig: null == setsConfig
          ? _value._setsConfig
          : setsConfig // ignore: cast_nullable_to_non_nullable
              as List<SetConfig>,
      restBetweenSetsSeconds: null == restBetweenSetsSeconds
          ? _value.restBetweenSetsSeconds
          : restBetweenSetsSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      targetHands: null == targetHands
          ? _value.targetHands
          : targetHands // ignore: cast_nullable_to_non_nullable
              as TargetHands,
      powerMode: null == powerMode
          ? _value.powerMode
          : powerMode // ignore: cast_nullable_to_non_nullable
              as PowerMode,
      iconName: freezed == iconName
          ? _value.iconName
          : iconName // ignore: cast_nullable_to_non_nullable
              as String?,
      isDefault: null == isDefault
          ? _value.isDefault
          : isDefault // ignore: cast_nullable_to_non_nullable
              as bool,
      preferredDeviceId: freezed == preferredDeviceId
          ? _value.preferredDeviceId
          : preferredDeviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      outOfZoneGracePeriodSeconds: null == outOfZoneGracePeriodSeconds
          ? _value.outOfZoneGracePeriodSeconds
          : outOfZoneGracePeriodSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      order: null == order
          ? _value.order
          : order // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$EnduranceProfileEntityImpl extends _EnduranceProfileEntity {
  const _$EnduranceProfileEntityImpl(
      {required this.id,
      required this.userId,
      required this.name,
      required this.workDurationSeconds,
      required this.restDurationSeconds,
      required final List<SetConfig> setsConfig,
      this.restBetweenSetsSeconds = 300,
      this.targetHands = TargetHands.both,
      this.powerMode = PowerMode.percentMaxPull,
      this.iconName,
      this.isDefault = true,
      this.preferredDeviceId,
      this.outOfZoneGracePeriodSeconds = 3,
      this.order = 0})
      : _setsConfig = setsConfig,
        super._();

  factory _$EnduranceProfileEntityImpl.fromJson(Map<String, dynamic> json) =>
      _$$EnduranceProfileEntityImplFromJson(json);

  @override
  final String id;
  @override
  final String userId;
  @override
  final String name;
  @override
  final int workDurationSeconds;
  @override
  final int restDurationSeconds;
  final List<SetConfig> _setsConfig;
  @override
  List<SetConfig> get setsConfig {
    if (_setsConfig is EqualUnmodifiableListView) return _setsConfig;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_setsConfig);
  }

// New single source of truth
  @override
  @JsonKey()
  final int restBetweenSetsSeconds;
// Default 5 minutes
  @override
  @JsonKey()
  final TargetHands targetHands;
  @override
  @JsonKey()
  final PowerMode powerMode;
  @override
  final String? iconName;
  @override
  @JsonKey()
  final bool isDefault;
// Device selection for target calculations
  @override
  final String? preferredDeviceId;
// Grace period for being out of target zone before marking rep as failed
  @override
  @JsonKey()
  final int outOfZoneGracePeriodSeconds;
// Order for drag and drop functionality
  @override
  @JsonKey()
  final int order;

  @override
  String toString() {
    return 'EnduranceProfileEntity(id: $id, userId: $userId, name: $name, workDurationSeconds: $workDurationSeconds, restDurationSeconds: $restDurationSeconds, setsConfig: $setsConfig, restBetweenSetsSeconds: $restBetweenSetsSeconds, targetHands: $targetHands, powerMode: $powerMode, iconName: $iconName, isDefault: $isDefault, preferredDeviceId: $preferredDeviceId, outOfZoneGracePeriodSeconds: $outOfZoneGracePeriodSeconds, order: $order)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EnduranceProfileEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.workDurationSeconds, workDurationSeconds) ||
                other.workDurationSeconds == workDurationSeconds) &&
            (identical(other.restDurationSeconds, restDurationSeconds) ||
                other.restDurationSeconds == restDurationSeconds) &&
            const DeepCollectionEquality()
                .equals(other._setsConfig, _setsConfig) &&
            (identical(other.restBetweenSetsSeconds, restBetweenSetsSeconds) ||
                other.restBetweenSetsSeconds == restBetweenSetsSeconds) &&
            (identical(other.targetHands, targetHands) ||
                other.targetHands == targetHands) &&
            (identical(other.powerMode, powerMode) ||
                other.powerMode == powerMode) &&
            (identical(other.iconName, iconName) ||
                other.iconName == iconName) &&
            (identical(other.isDefault, isDefault) ||
                other.isDefault == isDefault) &&
            (identical(other.preferredDeviceId, preferredDeviceId) ||
                other.preferredDeviceId == preferredDeviceId) &&
            (identical(other.outOfZoneGracePeriodSeconds,
                    outOfZoneGracePeriodSeconds) ||
                other.outOfZoneGracePeriodSeconds ==
                    outOfZoneGracePeriodSeconds) &&
            (identical(other.order, order) || other.order == order));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      name,
      workDurationSeconds,
      restDurationSeconds,
      const DeepCollectionEquality().hash(_setsConfig),
      restBetweenSetsSeconds,
      targetHands,
      powerMode,
      iconName,
      isDefault,
      preferredDeviceId,
      outOfZoneGracePeriodSeconds,
      order);

  /// Create a copy of EnduranceProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EnduranceProfileEntityImplCopyWith<_$EnduranceProfileEntityImpl>
      get copyWith => __$$EnduranceProfileEntityImplCopyWithImpl<
          _$EnduranceProfileEntityImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EnduranceProfileEntityImplToJson(
      this,
    );
  }
}

abstract class _EnduranceProfileEntity extends EnduranceProfileEntity {
  const factory _EnduranceProfileEntity(
      {required final String id,
      required final String userId,
      required final String name,
      required final int workDurationSeconds,
      required final int restDurationSeconds,
      required final List<SetConfig> setsConfig,
      final int restBetweenSetsSeconds,
      final TargetHands targetHands,
      final PowerMode powerMode,
      final String? iconName,
      final bool isDefault,
      final String? preferredDeviceId,
      final int outOfZoneGracePeriodSeconds,
      final int order}) = _$EnduranceProfileEntityImpl;
  const _EnduranceProfileEntity._() : super._();

  factory _EnduranceProfileEntity.fromJson(Map<String, dynamic> json) =
      _$EnduranceProfileEntityImpl.fromJson;

  @override
  String get id;
  @override
  String get userId;
  @override
  String get name;
  @override
  int get workDurationSeconds;
  @override
  int get restDurationSeconds;
  @override
  List<SetConfig> get setsConfig; // New single source of truth
  @override
  int get restBetweenSetsSeconds; // Default 5 minutes
  @override
  TargetHands get targetHands;
  @override
  PowerMode get powerMode;
  @override
  String? get iconName;
  @override
  bool get isDefault; // Device selection for target calculations
  @override
  String?
      get preferredDeviceId; // Grace period for being out of target zone before marking rep as failed
  @override
  int get outOfZoneGracePeriodSeconds; // Order for drag and drop functionality
  @override
  int get order;

  /// Create a copy of EnduranceProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EnduranceProfileEntityImplCopyWith<_$EnduranceProfileEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
