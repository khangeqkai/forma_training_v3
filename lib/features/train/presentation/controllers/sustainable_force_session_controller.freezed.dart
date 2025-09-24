// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sustainable_force_session_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$SustainableForceSessionState {
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isSaving => throw _privateConstructorUsedError;
  List<SustainableForceSessionEntity> get sessions =>
      throw _privateConstructorUsedError;
  SustainableForceSessionEntity? get currentSession =>
      throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  /// Create a copy of SustainableForceSessionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SustainableForceSessionStateCopyWith<SustainableForceSessionState>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SustainableForceSessionStateCopyWith<$Res> {
  factory $SustainableForceSessionStateCopyWith(
          SustainableForceSessionState value,
          $Res Function(SustainableForceSessionState) then) =
      _$SustainableForceSessionStateCopyWithImpl<$Res,
          SustainableForceSessionState>;
  @useResult
  $Res call(
      {bool isLoading,
      bool isSaving,
      List<SustainableForceSessionEntity> sessions,
      SustainableForceSessionEntity? currentSession,
      String? error});

  $SustainableForceSessionEntityCopyWith<$Res>? get currentSession;
}

/// @nodoc
class _$SustainableForceSessionStateCopyWithImpl<$Res,
        $Val extends SustainableForceSessionState>
    implements $SustainableForceSessionStateCopyWith<$Res> {
  _$SustainableForceSessionStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SustainableForceSessionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isSaving = null,
    Object? sessions = null,
    Object? currentSession = freezed,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSaving: null == isSaving
          ? _value.isSaving
          : isSaving // ignore: cast_nullable_to_non_nullable
              as bool,
      sessions: null == sessions
          ? _value.sessions
          : sessions // ignore: cast_nullable_to_non_nullable
              as List<SustainableForceSessionEntity>,
      currentSession: freezed == currentSession
          ? _value.currentSession
          : currentSession // ignore: cast_nullable_to_non_nullable
              as SustainableForceSessionEntity?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of SustainableForceSessionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SustainableForceSessionEntityCopyWith<$Res>? get currentSession {
    if (_value.currentSession == null) {
      return null;
    }

    return $SustainableForceSessionEntityCopyWith<$Res>(_value.currentSession!,
        (value) {
      return _then(_value.copyWith(currentSession: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$SustainableForceSessionStateImplCopyWith<$Res>
    implements $SustainableForceSessionStateCopyWith<$Res> {
  factory _$$SustainableForceSessionStateImplCopyWith(
          _$SustainableForceSessionStateImpl value,
          $Res Function(_$SustainableForceSessionStateImpl) then) =
      __$$SustainableForceSessionStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isSaving,
      List<SustainableForceSessionEntity> sessions,
      SustainableForceSessionEntity? currentSession,
      String? error});

  @override
  $SustainableForceSessionEntityCopyWith<$Res>? get currentSession;
}

/// @nodoc
class __$$SustainableForceSessionStateImplCopyWithImpl<$Res>
    extends _$SustainableForceSessionStateCopyWithImpl<$Res,
        _$SustainableForceSessionStateImpl>
    implements _$$SustainableForceSessionStateImplCopyWith<$Res> {
  __$$SustainableForceSessionStateImplCopyWithImpl(
      _$SustainableForceSessionStateImpl _value,
      $Res Function(_$SustainableForceSessionStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of SustainableForceSessionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isSaving = null,
    Object? sessions = null,
    Object? currentSession = freezed,
    Object? error = freezed,
  }) {
    return _then(_$SustainableForceSessionStateImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSaving: null == isSaving
          ? _value.isSaving
          : isSaving // ignore: cast_nullable_to_non_nullable
              as bool,
      sessions: null == sessions
          ? _value._sessions
          : sessions // ignore: cast_nullable_to_non_nullable
              as List<SustainableForceSessionEntity>,
      currentSession: freezed == currentSession
          ? _value.currentSession
          : currentSession // ignore: cast_nullable_to_non_nullable
              as SustainableForceSessionEntity?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$SustainableForceSessionStateImpl
    with DiagnosticableTreeMixin
    implements _SustainableForceSessionState {
  const _$SustainableForceSessionStateImpl(
      {this.isLoading = false,
      this.isSaving = false,
      final List<SustainableForceSessionEntity> sessions = const [],
      this.currentSession,
      this.error})
      : _sessions = sessions;

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isSaving;
  final List<SustainableForceSessionEntity> _sessions;
  @override
  @JsonKey()
  List<SustainableForceSessionEntity> get sessions {
    if (_sessions is EqualUnmodifiableListView) return _sessions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sessions);
  }

  @override
  final SustainableForceSessionEntity? currentSession;
  @override
  final String? error;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'SustainableForceSessionState(isLoading: $isLoading, isSaving: $isSaving, sessions: $sessions, currentSession: $currentSession, error: $error)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'SustainableForceSessionState'))
      ..add(DiagnosticsProperty('isLoading', isLoading))
      ..add(DiagnosticsProperty('isSaving', isSaving))
      ..add(DiagnosticsProperty('sessions', sessions))
      ..add(DiagnosticsProperty('currentSession', currentSession))
      ..add(DiagnosticsProperty('error', error));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SustainableForceSessionStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSaving, isSaving) ||
                other.isSaving == isSaving) &&
            const DeepCollectionEquality().equals(other._sessions, _sessions) &&
            (identical(other.currentSession, currentSession) ||
                other.currentSession == currentSession) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isLoading, isSaving,
      const DeepCollectionEquality().hash(_sessions), currentSession, error);

  /// Create a copy of SustainableForceSessionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SustainableForceSessionStateImplCopyWith<
          _$SustainableForceSessionStateImpl>
      get copyWith => __$$SustainableForceSessionStateImplCopyWithImpl<
          _$SustainableForceSessionStateImpl>(this, _$identity);
}

abstract class _SustainableForceSessionState
    implements SustainableForceSessionState {
  const factory _SustainableForceSessionState(
      {final bool isLoading,
      final bool isSaving,
      final List<SustainableForceSessionEntity> sessions,
      final SustainableForceSessionEntity? currentSession,
      final String? error}) = _$SustainableForceSessionStateImpl;

  @override
  bool get isLoading;
  @override
  bool get isSaving;
  @override
  List<SustainableForceSessionEntity> get sessions;
  @override
  SustainableForceSessionEntity? get currentSession;
  @override
  String? get error;

  /// Create a copy of SustainableForceSessionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SustainableForceSessionStateImplCopyWith<
          _$SustainableForceSessionStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
