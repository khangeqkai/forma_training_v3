// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ota_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$OtaControllerState {
  List<FirmwareEntity> get availableFirmware =>
      throw _privateConstructorUsedError;
  bool get isLoadingFirmware => throw _privateConstructorUsedError;
  bool get isDownloadingFirmware => throw _privateConstructorUsedError;
  bool get isOtaInProgress => throw _privateConstructorUsedError;
  FirmwareEntity? get selectedFirmware => throw _privateConstructorUsedError;
  OtaSessionEntity? get currentSession => throw _privateConstructorUsedError;
  OtaStatusEntity? get currentStatus => throw _privateConstructorUsedError;
  Uint8List? get downloadedFirmwareData => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  bool get showProgress => throw _privateConstructorUsedError;

  /// Create a copy of OtaControllerState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OtaControllerStateCopyWith<OtaControllerState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OtaControllerStateCopyWith<$Res> {
  factory $OtaControllerStateCopyWith(
          OtaControllerState value, $Res Function(OtaControllerState) then) =
      _$OtaControllerStateCopyWithImpl<$Res, OtaControllerState>;
  @useResult
  $Res call(
      {List<FirmwareEntity> availableFirmware,
      bool isLoadingFirmware,
      bool isDownloadingFirmware,
      bool isOtaInProgress,
      FirmwareEntity? selectedFirmware,
      OtaSessionEntity? currentSession,
      OtaStatusEntity? currentStatus,
      Uint8List? downloadedFirmwareData,
      String? error,
      bool showProgress});

  $FirmwareEntityCopyWith<$Res>? get selectedFirmware;
  $OtaSessionEntityCopyWith<$Res>? get currentSession;
  $OtaStatusEntityCopyWith<$Res>? get currentStatus;
}

/// @nodoc
class _$OtaControllerStateCopyWithImpl<$Res, $Val extends OtaControllerState>
    implements $OtaControllerStateCopyWith<$Res> {
  _$OtaControllerStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OtaControllerState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? availableFirmware = null,
    Object? isLoadingFirmware = null,
    Object? isDownloadingFirmware = null,
    Object? isOtaInProgress = null,
    Object? selectedFirmware = freezed,
    Object? currentSession = freezed,
    Object? currentStatus = freezed,
    Object? downloadedFirmwareData = freezed,
    Object? error = freezed,
    Object? showProgress = null,
  }) {
    return _then(_value.copyWith(
      availableFirmware: null == availableFirmware
          ? _value.availableFirmware
          : availableFirmware // ignore: cast_nullable_to_non_nullable
              as List<FirmwareEntity>,
      isLoadingFirmware: null == isLoadingFirmware
          ? _value.isLoadingFirmware
          : isLoadingFirmware // ignore: cast_nullable_to_non_nullable
              as bool,
      isDownloadingFirmware: null == isDownloadingFirmware
          ? _value.isDownloadingFirmware
          : isDownloadingFirmware // ignore: cast_nullable_to_non_nullable
              as bool,
      isOtaInProgress: null == isOtaInProgress
          ? _value.isOtaInProgress
          : isOtaInProgress // ignore: cast_nullable_to_non_nullable
              as bool,
      selectedFirmware: freezed == selectedFirmware
          ? _value.selectedFirmware
          : selectedFirmware // ignore: cast_nullable_to_non_nullable
              as FirmwareEntity?,
      currentSession: freezed == currentSession
          ? _value.currentSession
          : currentSession // ignore: cast_nullable_to_non_nullable
              as OtaSessionEntity?,
      currentStatus: freezed == currentStatus
          ? _value.currentStatus
          : currentStatus // ignore: cast_nullable_to_non_nullable
              as OtaStatusEntity?,
      downloadedFirmwareData: freezed == downloadedFirmwareData
          ? _value.downloadedFirmwareData
          : downloadedFirmwareData // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      showProgress: null == showProgress
          ? _value.showProgress
          : showProgress // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }

  /// Create a copy of OtaControllerState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FirmwareEntityCopyWith<$Res>? get selectedFirmware {
    if (_value.selectedFirmware == null) {
      return null;
    }

    return $FirmwareEntityCopyWith<$Res>(_value.selectedFirmware!, (value) {
      return _then(_value.copyWith(selectedFirmware: value) as $Val);
    });
  }

  /// Create a copy of OtaControllerState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $OtaSessionEntityCopyWith<$Res>? get currentSession {
    if (_value.currentSession == null) {
      return null;
    }

    return $OtaSessionEntityCopyWith<$Res>(_value.currentSession!, (value) {
      return _then(_value.copyWith(currentSession: value) as $Val);
    });
  }

  /// Create a copy of OtaControllerState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $OtaStatusEntityCopyWith<$Res>? get currentStatus {
    if (_value.currentStatus == null) {
      return null;
    }

    return $OtaStatusEntityCopyWith<$Res>(_value.currentStatus!, (value) {
      return _then(_value.copyWith(currentStatus: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$OtaControllerStateImplCopyWith<$Res>
    implements $OtaControllerStateCopyWith<$Res> {
  factory _$$OtaControllerStateImplCopyWith(_$OtaControllerStateImpl value,
          $Res Function(_$OtaControllerStateImpl) then) =
      __$$OtaControllerStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<FirmwareEntity> availableFirmware,
      bool isLoadingFirmware,
      bool isDownloadingFirmware,
      bool isOtaInProgress,
      FirmwareEntity? selectedFirmware,
      OtaSessionEntity? currentSession,
      OtaStatusEntity? currentStatus,
      Uint8List? downloadedFirmwareData,
      String? error,
      bool showProgress});

  @override
  $FirmwareEntityCopyWith<$Res>? get selectedFirmware;
  @override
  $OtaSessionEntityCopyWith<$Res>? get currentSession;
  @override
  $OtaStatusEntityCopyWith<$Res>? get currentStatus;
}

/// @nodoc
class __$$OtaControllerStateImplCopyWithImpl<$Res>
    extends _$OtaControllerStateCopyWithImpl<$Res, _$OtaControllerStateImpl>
    implements _$$OtaControllerStateImplCopyWith<$Res> {
  __$$OtaControllerStateImplCopyWithImpl(_$OtaControllerStateImpl _value,
      $Res Function(_$OtaControllerStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of OtaControllerState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? availableFirmware = null,
    Object? isLoadingFirmware = null,
    Object? isDownloadingFirmware = null,
    Object? isOtaInProgress = null,
    Object? selectedFirmware = freezed,
    Object? currentSession = freezed,
    Object? currentStatus = freezed,
    Object? downloadedFirmwareData = freezed,
    Object? error = freezed,
    Object? showProgress = null,
  }) {
    return _then(_$OtaControllerStateImpl(
      availableFirmware: null == availableFirmware
          ? _value._availableFirmware
          : availableFirmware // ignore: cast_nullable_to_non_nullable
              as List<FirmwareEntity>,
      isLoadingFirmware: null == isLoadingFirmware
          ? _value.isLoadingFirmware
          : isLoadingFirmware // ignore: cast_nullable_to_non_nullable
              as bool,
      isDownloadingFirmware: null == isDownloadingFirmware
          ? _value.isDownloadingFirmware
          : isDownloadingFirmware // ignore: cast_nullable_to_non_nullable
              as bool,
      isOtaInProgress: null == isOtaInProgress
          ? _value.isOtaInProgress
          : isOtaInProgress // ignore: cast_nullable_to_non_nullable
              as bool,
      selectedFirmware: freezed == selectedFirmware
          ? _value.selectedFirmware
          : selectedFirmware // ignore: cast_nullable_to_non_nullable
              as FirmwareEntity?,
      currentSession: freezed == currentSession
          ? _value.currentSession
          : currentSession // ignore: cast_nullable_to_non_nullable
              as OtaSessionEntity?,
      currentStatus: freezed == currentStatus
          ? _value.currentStatus
          : currentStatus // ignore: cast_nullable_to_non_nullable
              as OtaStatusEntity?,
      downloadedFirmwareData: freezed == downloadedFirmwareData
          ? _value.downloadedFirmwareData
          : downloadedFirmwareData // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      showProgress: null == showProgress
          ? _value.showProgress
          : showProgress // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$OtaControllerStateImpl extends _OtaControllerState
    with DiagnosticableTreeMixin {
  const _$OtaControllerStateImpl(
      {final List<FirmwareEntity> availableFirmware = const [],
      this.isLoadingFirmware = false,
      this.isDownloadingFirmware = false,
      this.isOtaInProgress = false,
      this.selectedFirmware,
      this.currentSession,
      this.currentStatus,
      this.downloadedFirmwareData,
      this.error,
      this.showProgress = false})
      : _availableFirmware = availableFirmware,
        super._();

  final List<FirmwareEntity> _availableFirmware;
  @override
  @JsonKey()
  List<FirmwareEntity> get availableFirmware {
    if (_availableFirmware is EqualUnmodifiableListView)
      return _availableFirmware;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_availableFirmware);
  }

  @override
  @JsonKey()
  final bool isLoadingFirmware;
  @override
  @JsonKey()
  final bool isDownloadingFirmware;
  @override
  @JsonKey()
  final bool isOtaInProgress;
  @override
  final FirmwareEntity? selectedFirmware;
  @override
  final OtaSessionEntity? currentSession;
  @override
  final OtaStatusEntity? currentStatus;
  @override
  final Uint8List? downloadedFirmwareData;
  @override
  final String? error;
  @override
  @JsonKey()
  final bool showProgress;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'OtaControllerState(availableFirmware: $availableFirmware, isLoadingFirmware: $isLoadingFirmware, isDownloadingFirmware: $isDownloadingFirmware, isOtaInProgress: $isOtaInProgress, selectedFirmware: $selectedFirmware, currentSession: $currentSession, currentStatus: $currentStatus, downloadedFirmwareData: $downloadedFirmwareData, error: $error, showProgress: $showProgress)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'OtaControllerState'))
      ..add(DiagnosticsProperty('availableFirmware', availableFirmware))
      ..add(DiagnosticsProperty('isLoadingFirmware', isLoadingFirmware))
      ..add(DiagnosticsProperty('isDownloadingFirmware', isDownloadingFirmware))
      ..add(DiagnosticsProperty('isOtaInProgress', isOtaInProgress))
      ..add(DiagnosticsProperty('selectedFirmware', selectedFirmware))
      ..add(DiagnosticsProperty('currentSession', currentSession))
      ..add(DiagnosticsProperty('currentStatus', currentStatus))
      ..add(
          DiagnosticsProperty('downloadedFirmwareData', downloadedFirmwareData))
      ..add(DiagnosticsProperty('error', error))
      ..add(DiagnosticsProperty('showProgress', showProgress));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OtaControllerStateImpl &&
            const DeepCollectionEquality()
                .equals(other._availableFirmware, _availableFirmware) &&
            (identical(other.isLoadingFirmware, isLoadingFirmware) ||
                other.isLoadingFirmware == isLoadingFirmware) &&
            (identical(other.isDownloadingFirmware, isDownloadingFirmware) ||
                other.isDownloadingFirmware == isDownloadingFirmware) &&
            (identical(other.isOtaInProgress, isOtaInProgress) ||
                other.isOtaInProgress == isOtaInProgress) &&
            (identical(other.selectedFirmware, selectedFirmware) ||
                other.selectedFirmware == selectedFirmware) &&
            (identical(other.currentSession, currentSession) ||
                other.currentSession == currentSession) &&
            (identical(other.currentStatus, currentStatus) ||
                other.currentStatus == currentStatus) &&
            const DeepCollectionEquality()
                .equals(other.downloadedFirmwareData, downloadedFirmwareData) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.showProgress, showProgress) ||
                other.showProgress == showProgress));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_availableFirmware),
      isLoadingFirmware,
      isDownloadingFirmware,
      isOtaInProgress,
      selectedFirmware,
      currentSession,
      currentStatus,
      const DeepCollectionEquality().hash(downloadedFirmwareData),
      error,
      showProgress);

  /// Create a copy of OtaControllerState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OtaControllerStateImplCopyWith<_$OtaControllerStateImpl> get copyWith =>
      __$$OtaControllerStateImplCopyWithImpl<_$OtaControllerStateImpl>(
          this, _$identity);
}

abstract class _OtaControllerState extends OtaControllerState {
  const factory _OtaControllerState(
      {final List<FirmwareEntity> availableFirmware,
      final bool isLoadingFirmware,
      final bool isDownloadingFirmware,
      final bool isOtaInProgress,
      final FirmwareEntity? selectedFirmware,
      final OtaSessionEntity? currentSession,
      final OtaStatusEntity? currentStatus,
      final Uint8List? downloadedFirmwareData,
      final String? error,
      final bool showProgress}) = _$OtaControllerStateImpl;
  const _OtaControllerState._() : super._();

  @override
  List<FirmwareEntity> get availableFirmware;
  @override
  bool get isLoadingFirmware;
  @override
  bool get isDownloadingFirmware;
  @override
  bool get isOtaInProgress;
  @override
  FirmwareEntity? get selectedFirmware;
  @override
  OtaSessionEntity? get currentSession;
  @override
  OtaStatusEntity? get currentStatus;
  @override
  Uint8List? get downloadedFirmwareData;
  @override
  String? get error;
  @override
  bool get showProgress;

  /// Create a copy of OtaControllerState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OtaControllerStateImplCopyWith<_$OtaControllerStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
