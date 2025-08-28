// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ota_session_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$OtaSessionEntity {
  String get id => throw _privateConstructorUsedError;
  String get deviceId => throw _privateConstructorUsedError;
  FirmwareEntity get firmware => throw _privateConstructorUsedError;
  OtaSessionState get state => throw _privateConstructorUsedError;
  DateTime get startedAt => throw _privateConstructorUsedError;
  int get progressPercentage => throw _privateConstructorUsedError;
  int get bytesTransferred => throw _privateConstructorUsedError;
  int get totalBytes => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;
  String? get errorCode => throw _privateConstructorUsedError;
  double get transferRate =>
      throw _privateConstructorUsedError; // bytes per second
  Duration? get estimatedTimeRemaining => throw _privateConstructorUsedError;
  String? get currentPhase => throw _privateConstructorUsedError;

  /// Create a copy of OtaSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OtaSessionEntityCopyWith<OtaSessionEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OtaSessionEntityCopyWith<$Res> {
  factory $OtaSessionEntityCopyWith(
          OtaSessionEntity value, $Res Function(OtaSessionEntity) then) =
      _$OtaSessionEntityCopyWithImpl<$Res, OtaSessionEntity>;
  @useResult
  $Res call(
      {String id,
      String deviceId,
      FirmwareEntity firmware,
      OtaSessionState state,
      DateTime startedAt,
      int progressPercentage,
      int bytesTransferred,
      int totalBytes,
      DateTime? completedAt,
      String? errorMessage,
      String? errorCode,
      double transferRate,
      Duration? estimatedTimeRemaining,
      String? currentPhase});

  $FirmwareEntityCopyWith<$Res> get firmware;
  $OtaSessionStateCopyWith<$Res> get state;
}

/// @nodoc
class _$OtaSessionEntityCopyWithImpl<$Res, $Val extends OtaSessionEntity>
    implements $OtaSessionEntityCopyWith<$Res> {
  _$OtaSessionEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OtaSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? deviceId = null,
    Object? firmware = null,
    Object? state = null,
    Object? startedAt = null,
    Object? progressPercentage = null,
    Object? bytesTransferred = null,
    Object? totalBytes = null,
    Object? completedAt = freezed,
    Object? errorMessage = freezed,
    Object? errorCode = freezed,
    Object? transferRate = null,
    Object? estimatedTimeRemaining = freezed,
    Object? currentPhase = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      firmware: null == firmware
          ? _value.firmware
          : firmware // ignore: cast_nullable_to_non_nullable
              as FirmwareEntity,
      state: null == state
          ? _value.state
          : state // ignore: cast_nullable_to_non_nullable
              as OtaSessionState,
      startedAt: null == startedAt
          ? _value.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      progressPercentage: null == progressPercentage
          ? _value.progressPercentage
          : progressPercentage // ignore: cast_nullable_to_non_nullable
              as int,
      bytesTransferred: null == bytesTransferred
          ? _value.bytesTransferred
          : bytesTransferred // ignore: cast_nullable_to_non_nullable
              as int,
      totalBytes: null == totalBytes
          ? _value.totalBytes
          : totalBytes // ignore: cast_nullable_to_non_nullable
              as int,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      errorCode: freezed == errorCode
          ? _value.errorCode
          : errorCode // ignore: cast_nullable_to_non_nullable
              as String?,
      transferRate: null == transferRate
          ? _value.transferRate
          : transferRate // ignore: cast_nullable_to_non_nullable
              as double,
      estimatedTimeRemaining: freezed == estimatedTimeRemaining
          ? _value.estimatedTimeRemaining
          : estimatedTimeRemaining // ignore: cast_nullable_to_non_nullable
              as Duration?,
      currentPhase: freezed == currentPhase
          ? _value.currentPhase
          : currentPhase // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of OtaSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FirmwareEntityCopyWith<$Res> get firmware {
    return $FirmwareEntityCopyWith<$Res>(_value.firmware, (value) {
      return _then(_value.copyWith(firmware: value) as $Val);
    });
  }

  /// Create a copy of OtaSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $OtaSessionStateCopyWith<$Res> get state {
    return $OtaSessionStateCopyWith<$Res>(_value.state, (value) {
      return _then(_value.copyWith(state: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$OtaSessionEntityImplCopyWith<$Res>
    implements $OtaSessionEntityCopyWith<$Res> {
  factory _$$OtaSessionEntityImplCopyWith(_$OtaSessionEntityImpl value,
          $Res Function(_$OtaSessionEntityImpl) then) =
      __$$OtaSessionEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String deviceId,
      FirmwareEntity firmware,
      OtaSessionState state,
      DateTime startedAt,
      int progressPercentage,
      int bytesTransferred,
      int totalBytes,
      DateTime? completedAt,
      String? errorMessage,
      String? errorCode,
      double transferRate,
      Duration? estimatedTimeRemaining,
      String? currentPhase});

  @override
  $FirmwareEntityCopyWith<$Res> get firmware;
  @override
  $OtaSessionStateCopyWith<$Res> get state;
}

/// @nodoc
class __$$OtaSessionEntityImplCopyWithImpl<$Res>
    extends _$OtaSessionEntityCopyWithImpl<$Res, _$OtaSessionEntityImpl>
    implements _$$OtaSessionEntityImplCopyWith<$Res> {
  __$$OtaSessionEntityImplCopyWithImpl(_$OtaSessionEntityImpl _value,
      $Res Function(_$OtaSessionEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? deviceId = null,
    Object? firmware = null,
    Object? state = null,
    Object? startedAt = null,
    Object? progressPercentage = null,
    Object? bytesTransferred = null,
    Object? totalBytes = null,
    Object? completedAt = freezed,
    Object? errorMessage = freezed,
    Object? errorCode = freezed,
    Object? transferRate = null,
    Object? estimatedTimeRemaining = freezed,
    Object? currentPhase = freezed,
  }) {
    return _then(_$OtaSessionEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      firmware: null == firmware
          ? _value.firmware
          : firmware // ignore: cast_nullable_to_non_nullable
              as FirmwareEntity,
      state: null == state
          ? _value.state
          : state // ignore: cast_nullable_to_non_nullable
              as OtaSessionState,
      startedAt: null == startedAt
          ? _value.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      progressPercentage: null == progressPercentage
          ? _value.progressPercentage
          : progressPercentage // ignore: cast_nullable_to_non_nullable
              as int,
      bytesTransferred: null == bytesTransferred
          ? _value.bytesTransferred
          : bytesTransferred // ignore: cast_nullable_to_non_nullable
              as int,
      totalBytes: null == totalBytes
          ? _value.totalBytes
          : totalBytes // ignore: cast_nullable_to_non_nullable
              as int,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      errorCode: freezed == errorCode
          ? _value.errorCode
          : errorCode // ignore: cast_nullable_to_non_nullable
              as String?,
      transferRate: null == transferRate
          ? _value.transferRate
          : transferRate // ignore: cast_nullable_to_non_nullable
              as double,
      estimatedTimeRemaining: freezed == estimatedTimeRemaining
          ? _value.estimatedTimeRemaining
          : estimatedTimeRemaining // ignore: cast_nullable_to_non_nullable
              as Duration?,
      currentPhase: freezed == currentPhase
          ? _value.currentPhase
          : currentPhase // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$OtaSessionEntityImpl extends _OtaSessionEntity {
  const _$OtaSessionEntityImpl(
      {required this.id,
      required this.deviceId,
      required this.firmware,
      required this.state,
      required this.startedAt,
      this.progressPercentage = 0,
      this.bytesTransferred = 0,
      this.totalBytes = 0,
      this.completedAt,
      this.errorMessage,
      this.errorCode,
      this.transferRate = 0,
      this.estimatedTimeRemaining,
      this.currentPhase})
      : super._();

  @override
  final String id;
  @override
  final String deviceId;
  @override
  final FirmwareEntity firmware;
  @override
  final OtaSessionState state;
  @override
  final DateTime startedAt;
  @override
  @JsonKey()
  final int progressPercentage;
  @override
  @JsonKey()
  final int bytesTransferred;
  @override
  @JsonKey()
  final int totalBytes;
  @override
  final DateTime? completedAt;
  @override
  final String? errorMessage;
  @override
  final String? errorCode;
  @override
  @JsonKey()
  final double transferRate;
// bytes per second
  @override
  final Duration? estimatedTimeRemaining;
  @override
  final String? currentPhase;

  @override
  String toString() {
    return 'OtaSessionEntity(id: $id, deviceId: $deviceId, firmware: $firmware, state: $state, startedAt: $startedAt, progressPercentage: $progressPercentage, bytesTransferred: $bytesTransferred, totalBytes: $totalBytes, completedAt: $completedAt, errorMessage: $errorMessage, errorCode: $errorCode, transferRate: $transferRate, estimatedTimeRemaining: $estimatedTimeRemaining, currentPhase: $currentPhase)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OtaSessionEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.firmware, firmware) ||
                other.firmware == firmware) &&
            (identical(other.state, state) || other.state == state) &&
            (identical(other.startedAt, startedAt) ||
                other.startedAt == startedAt) &&
            (identical(other.progressPercentage, progressPercentage) ||
                other.progressPercentage == progressPercentage) &&
            (identical(other.bytesTransferred, bytesTransferred) ||
                other.bytesTransferred == bytesTransferred) &&
            (identical(other.totalBytes, totalBytes) ||
                other.totalBytes == totalBytes) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.errorCode, errorCode) ||
                other.errorCode == errorCode) &&
            (identical(other.transferRate, transferRate) ||
                other.transferRate == transferRate) &&
            (identical(other.estimatedTimeRemaining, estimatedTimeRemaining) ||
                other.estimatedTimeRemaining == estimatedTimeRemaining) &&
            (identical(other.currentPhase, currentPhase) ||
                other.currentPhase == currentPhase));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      deviceId,
      firmware,
      state,
      startedAt,
      progressPercentage,
      bytesTransferred,
      totalBytes,
      completedAt,
      errorMessage,
      errorCode,
      transferRate,
      estimatedTimeRemaining,
      currentPhase);

  /// Create a copy of OtaSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OtaSessionEntityImplCopyWith<_$OtaSessionEntityImpl> get copyWith =>
      __$$OtaSessionEntityImplCopyWithImpl<_$OtaSessionEntityImpl>(
          this, _$identity);
}

abstract class _OtaSessionEntity extends OtaSessionEntity {
  const factory _OtaSessionEntity(
      {required final String id,
      required final String deviceId,
      required final FirmwareEntity firmware,
      required final OtaSessionState state,
      required final DateTime startedAt,
      final int progressPercentage,
      final int bytesTransferred,
      final int totalBytes,
      final DateTime? completedAt,
      final String? errorMessage,
      final String? errorCode,
      final double transferRate,
      final Duration? estimatedTimeRemaining,
      final String? currentPhase}) = _$OtaSessionEntityImpl;
  const _OtaSessionEntity._() : super._();

  @override
  String get id;
  @override
  String get deviceId;
  @override
  FirmwareEntity get firmware;
  @override
  OtaSessionState get state;
  @override
  DateTime get startedAt;
  @override
  int get progressPercentage;
  @override
  int get bytesTransferred;
  @override
  int get totalBytes;
  @override
  DateTime? get completedAt;
  @override
  String? get errorMessage;
  @override
  String? get errorCode;
  @override
  double get transferRate; // bytes per second
  @override
  Duration? get estimatedTimeRemaining;
  @override
  String? get currentPhase;

  /// Create a copy of OtaSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OtaSessionEntityImplCopyWith<_$OtaSessionEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$OtaSessionState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initialized,
    required TResult Function() downloading,
    required TResult Function() transferring,
    required TResult Function() verifying,
    required TResult Function() completed,
    required TResult Function() failed,
    required TResult Function() aborted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initialized,
    TResult? Function()? downloading,
    TResult? Function()? transferring,
    TResult? Function()? verifying,
    TResult? Function()? completed,
    TResult? Function()? failed,
    TResult? Function()? aborted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initialized,
    TResult Function()? downloading,
    TResult Function()? transferring,
    TResult Function()? verifying,
    TResult Function()? completed,
    TResult Function()? failed,
    TResult Function()? aborted,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialized value) initialized,
    required TResult Function(_Downloading value) downloading,
    required TResult Function(_Transferring value) transferring,
    required TResult Function(_Verifying value) verifying,
    required TResult Function(_Completed value) completed,
    required TResult Function(_Failed value) failed,
    required TResult Function(_Aborted value) aborted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialized value)? initialized,
    TResult? Function(_Downloading value)? downloading,
    TResult? Function(_Transferring value)? transferring,
    TResult? Function(_Verifying value)? verifying,
    TResult? Function(_Completed value)? completed,
    TResult? Function(_Failed value)? failed,
    TResult? Function(_Aborted value)? aborted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialized value)? initialized,
    TResult Function(_Downloading value)? downloading,
    TResult Function(_Transferring value)? transferring,
    TResult Function(_Verifying value)? verifying,
    TResult Function(_Completed value)? completed,
    TResult Function(_Failed value)? failed,
    TResult Function(_Aborted value)? aborted,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OtaSessionStateCopyWith<$Res> {
  factory $OtaSessionStateCopyWith(
          OtaSessionState value, $Res Function(OtaSessionState) then) =
      _$OtaSessionStateCopyWithImpl<$Res, OtaSessionState>;
}

/// @nodoc
class _$OtaSessionStateCopyWithImpl<$Res, $Val extends OtaSessionState>
    implements $OtaSessionStateCopyWith<$Res> {
  _$OtaSessionStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OtaSessionState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$InitializedImplCopyWith<$Res> {
  factory _$$InitializedImplCopyWith(
          _$InitializedImpl value, $Res Function(_$InitializedImpl) then) =
      __$$InitializedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$InitializedImplCopyWithImpl<$Res>
    extends _$OtaSessionStateCopyWithImpl<$Res, _$InitializedImpl>
    implements _$$InitializedImplCopyWith<$Res> {
  __$$InitializedImplCopyWithImpl(
      _$InitializedImpl _value, $Res Function(_$InitializedImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaSessionState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$InitializedImpl extends _Initialized {
  const _$InitializedImpl() : super._();

  @override
  String toString() {
    return 'OtaSessionState.initialized()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$InitializedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initialized,
    required TResult Function() downloading,
    required TResult Function() transferring,
    required TResult Function() verifying,
    required TResult Function() completed,
    required TResult Function() failed,
    required TResult Function() aborted,
  }) {
    return initialized();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initialized,
    TResult? Function()? downloading,
    TResult? Function()? transferring,
    TResult? Function()? verifying,
    TResult? Function()? completed,
    TResult? Function()? failed,
    TResult? Function()? aborted,
  }) {
    return initialized?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initialized,
    TResult Function()? downloading,
    TResult Function()? transferring,
    TResult Function()? verifying,
    TResult Function()? completed,
    TResult Function()? failed,
    TResult Function()? aborted,
    required TResult orElse(),
  }) {
    if (initialized != null) {
      return initialized();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialized value) initialized,
    required TResult Function(_Downloading value) downloading,
    required TResult Function(_Transferring value) transferring,
    required TResult Function(_Verifying value) verifying,
    required TResult Function(_Completed value) completed,
    required TResult Function(_Failed value) failed,
    required TResult Function(_Aborted value) aborted,
  }) {
    return initialized(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialized value)? initialized,
    TResult? Function(_Downloading value)? downloading,
    TResult? Function(_Transferring value)? transferring,
    TResult? Function(_Verifying value)? verifying,
    TResult? Function(_Completed value)? completed,
    TResult? Function(_Failed value)? failed,
    TResult? Function(_Aborted value)? aborted,
  }) {
    return initialized?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialized value)? initialized,
    TResult Function(_Downloading value)? downloading,
    TResult Function(_Transferring value)? transferring,
    TResult Function(_Verifying value)? verifying,
    TResult Function(_Completed value)? completed,
    TResult Function(_Failed value)? failed,
    TResult Function(_Aborted value)? aborted,
    required TResult orElse(),
  }) {
    if (initialized != null) {
      return initialized(this);
    }
    return orElse();
  }
}

abstract class _Initialized extends OtaSessionState {
  const factory _Initialized() = _$InitializedImpl;
  const _Initialized._() : super._();
}

/// @nodoc
abstract class _$$DownloadingImplCopyWith<$Res> {
  factory _$$DownloadingImplCopyWith(
          _$DownloadingImpl value, $Res Function(_$DownloadingImpl) then) =
      __$$DownloadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$DownloadingImplCopyWithImpl<$Res>
    extends _$OtaSessionStateCopyWithImpl<$Res, _$DownloadingImpl>
    implements _$$DownloadingImplCopyWith<$Res> {
  __$$DownloadingImplCopyWithImpl(
      _$DownloadingImpl _value, $Res Function(_$DownloadingImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaSessionState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$DownloadingImpl extends _Downloading {
  const _$DownloadingImpl() : super._();

  @override
  String toString() {
    return 'OtaSessionState.downloading()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$DownloadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initialized,
    required TResult Function() downloading,
    required TResult Function() transferring,
    required TResult Function() verifying,
    required TResult Function() completed,
    required TResult Function() failed,
    required TResult Function() aborted,
  }) {
    return downloading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initialized,
    TResult? Function()? downloading,
    TResult? Function()? transferring,
    TResult? Function()? verifying,
    TResult? Function()? completed,
    TResult? Function()? failed,
    TResult? Function()? aborted,
  }) {
    return downloading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initialized,
    TResult Function()? downloading,
    TResult Function()? transferring,
    TResult Function()? verifying,
    TResult Function()? completed,
    TResult Function()? failed,
    TResult Function()? aborted,
    required TResult orElse(),
  }) {
    if (downloading != null) {
      return downloading();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialized value) initialized,
    required TResult Function(_Downloading value) downloading,
    required TResult Function(_Transferring value) transferring,
    required TResult Function(_Verifying value) verifying,
    required TResult Function(_Completed value) completed,
    required TResult Function(_Failed value) failed,
    required TResult Function(_Aborted value) aborted,
  }) {
    return downloading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialized value)? initialized,
    TResult? Function(_Downloading value)? downloading,
    TResult? Function(_Transferring value)? transferring,
    TResult? Function(_Verifying value)? verifying,
    TResult? Function(_Completed value)? completed,
    TResult? Function(_Failed value)? failed,
    TResult? Function(_Aborted value)? aborted,
  }) {
    return downloading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialized value)? initialized,
    TResult Function(_Downloading value)? downloading,
    TResult Function(_Transferring value)? transferring,
    TResult Function(_Verifying value)? verifying,
    TResult Function(_Completed value)? completed,
    TResult Function(_Failed value)? failed,
    TResult Function(_Aborted value)? aborted,
    required TResult orElse(),
  }) {
    if (downloading != null) {
      return downloading(this);
    }
    return orElse();
  }
}

abstract class _Downloading extends OtaSessionState {
  const factory _Downloading() = _$DownloadingImpl;
  const _Downloading._() : super._();
}

/// @nodoc
abstract class _$$TransferringImplCopyWith<$Res> {
  factory _$$TransferringImplCopyWith(
          _$TransferringImpl value, $Res Function(_$TransferringImpl) then) =
      __$$TransferringImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$TransferringImplCopyWithImpl<$Res>
    extends _$OtaSessionStateCopyWithImpl<$Res, _$TransferringImpl>
    implements _$$TransferringImplCopyWith<$Res> {
  __$$TransferringImplCopyWithImpl(
      _$TransferringImpl _value, $Res Function(_$TransferringImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaSessionState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$TransferringImpl extends _Transferring {
  const _$TransferringImpl() : super._();

  @override
  String toString() {
    return 'OtaSessionState.transferring()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$TransferringImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initialized,
    required TResult Function() downloading,
    required TResult Function() transferring,
    required TResult Function() verifying,
    required TResult Function() completed,
    required TResult Function() failed,
    required TResult Function() aborted,
  }) {
    return transferring();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initialized,
    TResult? Function()? downloading,
    TResult? Function()? transferring,
    TResult? Function()? verifying,
    TResult? Function()? completed,
    TResult? Function()? failed,
    TResult? Function()? aborted,
  }) {
    return transferring?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initialized,
    TResult Function()? downloading,
    TResult Function()? transferring,
    TResult Function()? verifying,
    TResult Function()? completed,
    TResult Function()? failed,
    TResult Function()? aborted,
    required TResult orElse(),
  }) {
    if (transferring != null) {
      return transferring();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialized value) initialized,
    required TResult Function(_Downloading value) downloading,
    required TResult Function(_Transferring value) transferring,
    required TResult Function(_Verifying value) verifying,
    required TResult Function(_Completed value) completed,
    required TResult Function(_Failed value) failed,
    required TResult Function(_Aborted value) aborted,
  }) {
    return transferring(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialized value)? initialized,
    TResult? Function(_Downloading value)? downloading,
    TResult? Function(_Transferring value)? transferring,
    TResult? Function(_Verifying value)? verifying,
    TResult? Function(_Completed value)? completed,
    TResult? Function(_Failed value)? failed,
    TResult? Function(_Aborted value)? aborted,
  }) {
    return transferring?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialized value)? initialized,
    TResult Function(_Downloading value)? downloading,
    TResult Function(_Transferring value)? transferring,
    TResult Function(_Verifying value)? verifying,
    TResult Function(_Completed value)? completed,
    TResult Function(_Failed value)? failed,
    TResult Function(_Aborted value)? aborted,
    required TResult orElse(),
  }) {
    if (transferring != null) {
      return transferring(this);
    }
    return orElse();
  }
}

abstract class _Transferring extends OtaSessionState {
  const factory _Transferring() = _$TransferringImpl;
  const _Transferring._() : super._();
}

/// @nodoc
abstract class _$$VerifyingImplCopyWith<$Res> {
  factory _$$VerifyingImplCopyWith(
          _$VerifyingImpl value, $Res Function(_$VerifyingImpl) then) =
      __$$VerifyingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$VerifyingImplCopyWithImpl<$Res>
    extends _$OtaSessionStateCopyWithImpl<$Res, _$VerifyingImpl>
    implements _$$VerifyingImplCopyWith<$Res> {
  __$$VerifyingImplCopyWithImpl(
      _$VerifyingImpl _value, $Res Function(_$VerifyingImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaSessionState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$VerifyingImpl extends _Verifying {
  const _$VerifyingImpl() : super._();

  @override
  String toString() {
    return 'OtaSessionState.verifying()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$VerifyingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initialized,
    required TResult Function() downloading,
    required TResult Function() transferring,
    required TResult Function() verifying,
    required TResult Function() completed,
    required TResult Function() failed,
    required TResult Function() aborted,
  }) {
    return verifying();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initialized,
    TResult? Function()? downloading,
    TResult? Function()? transferring,
    TResult? Function()? verifying,
    TResult? Function()? completed,
    TResult? Function()? failed,
    TResult? Function()? aborted,
  }) {
    return verifying?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initialized,
    TResult Function()? downloading,
    TResult Function()? transferring,
    TResult Function()? verifying,
    TResult Function()? completed,
    TResult Function()? failed,
    TResult Function()? aborted,
    required TResult orElse(),
  }) {
    if (verifying != null) {
      return verifying();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialized value) initialized,
    required TResult Function(_Downloading value) downloading,
    required TResult Function(_Transferring value) transferring,
    required TResult Function(_Verifying value) verifying,
    required TResult Function(_Completed value) completed,
    required TResult Function(_Failed value) failed,
    required TResult Function(_Aborted value) aborted,
  }) {
    return verifying(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialized value)? initialized,
    TResult? Function(_Downloading value)? downloading,
    TResult? Function(_Transferring value)? transferring,
    TResult? Function(_Verifying value)? verifying,
    TResult? Function(_Completed value)? completed,
    TResult? Function(_Failed value)? failed,
    TResult? Function(_Aborted value)? aborted,
  }) {
    return verifying?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialized value)? initialized,
    TResult Function(_Downloading value)? downloading,
    TResult Function(_Transferring value)? transferring,
    TResult Function(_Verifying value)? verifying,
    TResult Function(_Completed value)? completed,
    TResult Function(_Failed value)? failed,
    TResult Function(_Aborted value)? aborted,
    required TResult orElse(),
  }) {
    if (verifying != null) {
      return verifying(this);
    }
    return orElse();
  }
}

abstract class _Verifying extends OtaSessionState {
  const factory _Verifying() = _$VerifyingImpl;
  const _Verifying._() : super._();
}

/// @nodoc
abstract class _$$CompletedImplCopyWith<$Res> {
  factory _$$CompletedImplCopyWith(
          _$CompletedImpl value, $Res Function(_$CompletedImpl) then) =
      __$$CompletedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$CompletedImplCopyWithImpl<$Res>
    extends _$OtaSessionStateCopyWithImpl<$Res, _$CompletedImpl>
    implements _$$CompletedImplCopyWith<$Res> {
  __$$CompletedImplCopyWithImpl(
      _$CompletedImpl _value, $Res Function(_$CompletedImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaSessionState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$CompletedImpl extends _Completed {
  const _$CompletedImpl() : super._();

  @override
  String toString() {
    return 'OtaSessionState.completed()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$CompletedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initialized,
    required TResult Function() downloading,
    required TResult Function() transferring,
    required TResult Function() verifying,
    required TResult Function() completed,
    required TResult Function() failed,
    required TResult Function() aborted,
  }) {
    return completed();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initialized,
    TResult? Function()? downloading,
    TResult? Function()? transferring,
    TResult? Function()? verifying,
    TResult? Function()? completed,
    TResult? Function()? failed,
    TResult? Function()? aborted,
  }) {
    return completed?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initialized,
    TResult Function()? downloading,
    TResult Function()? transferring,
    TResult Function()? verifying,
    TResult Function()? completed,
    TResult Function()? failed,
    TResult Function()? aborted,
    required TResult orElse(),
  }) {
    if (completed != null) {
      return completed();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialized value) initialized,
    required TResult Function(_Downloading value) downloading,
    required TResult Function(_Transferring value) transferring,
    required TResult Function(_Verifying value) verifying,
    required TResult Function(_Completed value) completed,
    required TResult Function(_Failed value) failed,
    required TResult Function(_Aborted value) aborted,
  }) {
    return completed(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialized value)? initialized,
    TResult? Function(_Downloading value)? downloading,
    TResult? Function(_Transferring value)? transferring,
    TResult? Function(_Verifying value)? verifying,
    TResult? Function(_Completed value)? completed,
    TResult? Function(_Failed value)? failed,
    TResult? Function(_Aborted value)? aborted,
  }) {
    return completed?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialized value)? initialized,
    TResult Function(_Downloading value)? downloading,
    TResult Function(_Transferring value)? transferring,
    TResult Function(_Verifying value)? verifying,
    TResult Function(_Completed value)? completed,
    TResult Function(_Failed value)? failed,
    TResult Function(_Aborted value)? aborted,
    required TResult orElse(),
  }) {
    if (completed != null) {
      return completed(this);
    }
    return orElse();
  }
}

abstract class _Completed extends OtaSessionState {
  const factory _Completed() = _$CompletedImpl;
  const _Completed._() : super._();
}

/// @nodoc
abstract class _$$FailedImplCopyWith<$Res> {
  factory _$$FailedImplCopyWith(
          _$FailedImpl value, $Res Function(_$FailedImpl) then) =
      __$$FailedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$FailedImplCopyWithImpl<$Res>
    extends _$OtaSessionStateCopyWithImpl<$Res, _$FailedImpl>
    implements _$$FailedImplCopyWith<$Res> {
  __$$FailedImplCopyWithImpl(
      _$FailedImpl _value, $Res Function(_$FailedImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaSessionState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$FailedImpl extends _Failed {
  const _$FailedImpl() : super._();

  @override
  String toString() {
    return 'OtaSessionState.failed()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$FailedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initialized,
    required TResult Function() downloading,
    required TResult Function() transferring,
    required TResult Function() verifying,
    required TResult Function() completed,
    required TResult Function() failed,
    required TResult Function() aborted,
  }) {
    return failed();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initialized,
    TResult? Function()? downloading,
    TResult? Function()? transferring,
    TResult? Function()? verifying,
    TResult? Function()? completed,
    TResult? Function()? failed,
    TResult? Function()? aborted,
  }) {
    return failed?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initialized,
    TResult Function()? downloading,
    TResult Function()? transferring,
    TResult Function()? verifying,
    TResult Function()? completed,
    TResult Function()? failed,
    TResult Function()? aborted,
    required TResult orElse(),
  }) {
    if (failed != null) {
      return failed();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialized value) initialized,
    required TResult Function(_Downloading value) downloading,
    required TResult Function(_Transferring value) transferring,
    required TResult Function(_Verifying value) verifying,
    required TResult Function(_Completed value) completed,
    required TResult Function(_Failed value) failed,
    required TResult Function(_Aborted value) aborted,
  }) {
    return failed(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialized value)? initialized,
    TResult? Function(_Downloading value)? downloading,
    TResult? Function(_Transferring value)? transferring,
    TResult? Function(_Verifying value)? verifying,
    TResult? Function(_Completed value)? completed,
    TResult? Function(_Failed value)? failed,
    TResult? Function(_Aborted value)? aborted,
  }) {
    return failed?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialized value)? initialized,
    TResult Function(_Downloading value)? downloading,
    TResult Function(_Transferring value)? transferring,
    TResult Function(_Verifying value)? verifying,
    TResult Function(_Completed value)? completed,
    TResult Function(_Failed value)? failed,
    TResult Function(_Aborted value)? aborted,
    required TResult orElse(),
  }) {
    if (failed != null) {
      return failed(this);
    }
    return orElse();
  }
}

abstract class _Failed extends OtaSessionState {
  const factory _Failed() = _$FailedImpl;
  const _Failed._() : super._();
}

/// @nodoc
abstract class _$$AbortedImplCopyWith<$Res> {
  factory _$$AbortedImplCopyWith(
          _$AbortedImpl value, $Res Function(_$AbortedImpl) then) =
      __$$AbortedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$AbortedImplCopyWithImpl<$Res>
    extends _$OtaSessionStateCopyWithImpl<$Res, _$AbortedImpl>
    implements _$$AbortedImplCopyWith<$Res> {
  __$$AbortedImplCopyWithImpl(
      _$AbortedImpl _value, $Res Function(_$AbortedImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaSessionState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$AbortedImpl extends _Aborted {
  const _$AbortedImpl() : super._();

  @override
  String toString() {
    return 'OtaSessionState.aborted()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$AbortedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initialized,
    required TResult Function() downloading,
    required TResult Function() transferring,
    required TResult Function() verifying,
    required TResult Function() completed,
    required TResult Function() failed,
    required TResult Function() aborted,
  }) {
    return aborted();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initialized,
    TResult? Function()? downloading,
    TResult? Function()? transferring,
    TResult? Function()? verifying,
    TResult? Function()? completed,
    TResult? Function()? failed,
    TResult? Function()? aborted,
  }) {
    return aborted?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initialized,
    TResult Function()? downloading,
    TResult Function()? transferring,
    TResult Function()? verifying,
    TResult Function()? completed,
    TResult Function()? failed,
    TResult Function()? aborted,
    required TResult orElse(),
  }) {
    if (aborted != null) {
      return aborted();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialized value) initialized,
    required TResult Function(_Downloading value) downloading,
    required TResult Function(_Transferring value) transferring,
    required TResult Function(_Verifying value) verifying,
    required TResult Function(_Completed value) completed,
    required TResult Function(_Failed value) failed,
    required TResult Function(_Aborted value) aborted,
  }) {
    return aborted(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialized value)? initialized,
    TResult? Function(_Downloading value)? downloading,
    TResult? Function(_Transferring value)? transferring,
    TResult? Function(_Verifying value)? verifying,
    TResult? Function(_Completed value)? completed,
    TResult? Function(_Failed value)? failed,
    TResult? Function(_Aborted value)? aborted,
  }) {
    return aborted?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialized value)? initialized,
    TResult Function(_Downloading value)? downloading,
    TResult Function(_Transferring value)? transferring,
    TResult Function(_Verifying value)? verifying,
    TResult Function(_Completed value)? completed,
    TResult Function(_Failed value)? failed,
    TResult Function(_Aborted value)? aborted,
    required TResult orElse(),
  }) {
    if (aborted != null) {
      return aborted(this);
    }
    return orElse();
  }
}

abstract class _Aborted extends OtaSessionState {
  const factory _Aborted() = _$AbortedImpl;
  const _Aborted._() : super._();
}
