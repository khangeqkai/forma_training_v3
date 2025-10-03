// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'max_pull_session_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$MaxPullSessionState {
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isSaving => throw _privateConstructorUsedError;
  List<MaxPullSessionEntity> get sessions => throw _privateConstructorUsedError;
  MaxPullSessionEntity? get currentSession =>
      throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  /// Create a copy of MaxPullSessionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MaxPullSessionStateCopyWith<MaxPullSessionState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MaxPullSessionStateCopyWith<$Res> {
  factory $MaxPullSessionStateCopyWith(
          MaxPullSessionState value, $Res Function(MaxPullSessionState) then) =
      _$MaxPullSessionStateCopyWithImpl<$Res, MaxPullSessionState>;
  @useResult
  $Res call(
      {bool isLoading,
      bool isSaving,
      List<MaxPullSessionEntity> sessions,
      MaxPullSessionEntity? currentSession,
      String? error});

  $MaxPullSessionEntityCopyWith<$Res>? get currentSession;
}

/// @nodoc
class _$MaxPullSessionStateCopyWithImpl<$Res, $Val extends MaxPullSessionState>
    implements $MaxPullSessionStateCopyWith<$Res> {
  _$MaxPullSessionStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MaxPullSessionState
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
              as List<MaxPullSessionEntity>,
      currentSession: freezed == currentSession
          ? _value.currentSession
          : currentSession // ignore: cast_nullable_to_non_nullable
              as MaxPullSessionEntity?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of MaxPullSessionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MaxPullSessionEntityCopyWith<$Res>? get currentSession {
    if (_value.currentSession == null) {
      return null;
    }

    return $MaxPullSessionEntityCopyWith<$Res>(_value.currentSession!, (value) {
      return _then(_value.copyWith(currentSession: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$MaxPullSessionStateImplCopyWith<$Res>
    implements $MaxPullSessionStateCopyWith<$Res> {
  factory _$$MaxPullSessionStateImplCopyWith(_$MaxPullSessionStateImpl value,
          $Res Function(_$MaxPullSessionStateImpl) then) =
      __$$MaxPullSessionStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isSaving,
      List<MaxPullSessionEntity> sessions,
      MaxPullSessionEntity? currentSession,
      String? error});

  @override
  $MaxPullSessionEntityCopyWith<$Res>? get currentSession;
}

/// @nodoc
class __$$MaxPullSessionStateImplCopyWithImpl<$Res>
    extends _$MaxPullSessionStateCopyWithImpl<$Res, _$MaxPullSessionStateImpl>
    implements _$$MaxPullSessionStateImplCopyWith<$Res> {
  __$$MaxPullSessionStateImplCopyWithImpl(_$MaxPullSessionStateImpl _value,
      $Res Function(_$MaxPullSessionStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of MaxPullSessionState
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
    return _then(_$MaxPullSessionStateImpl(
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
              as List<MaxPullSessionEntity>,
      currentSession: freezed == currentSession
          ? _value.currentSession
          : currentSession // ignore: cast_nullable_to_non_nullable
              as MaxPullSessionEntity?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$MaxPullSessionStateImpl implements _MaxPullSessionState {
  const _$MaxPullSessionStateImpl(
      {this.isLoading = false,
      this.isSaving = false,
      final List<MaxPullSessionEntity> sessions = const [],
      this.currentSession,
      this.error})
      : _sessions = sessions;

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isSaving;
  final List<MaxPullSessionEntity> _sessions;
  @override
  @JsonKey()
  List<MaxPullSessionEntity> get sessions {
    if (_sessions is EqualUnmodifiableListView) return _sessions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sessions);
  }

  @override
  final MaxPullSessionEntity? currentSession;
  @override
  final String? error;

  @override
  String toString() {
    return 'MaxPullSessionState(isLoading: $isLoading, isSaving: $isSaving, sessions: $sessions, currentSession: $currentSession, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MaxPullSessionStateImpl &&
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

  /// Create a copy of MaxPullSessionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MaxPullSessionStateImplCopyWith<_$MaxPullSessionStateImpl> get copyWith =>
      __$$MaxPullSessionStateImplCopyWithImpl<_$MaxPullSessionStateImpl>(
          this, _$identity);
}

abstract class _MaxPullSessionState implements MaxPullSessionState {
  const factory _MaxPullSessionState(
      {final bool isLoading,
      final bool isSaving,
      final List<MaxPullSessionEntity> sessions,
      final MaxPullSessionEntity? currentSession,
      final String? error}) = _$MaxPullSessionStateImpl;

  @override
  bool get isLoading;
  @override
  bool get isSaving;
  @override
  List<MaxPullSessionEntity> get sessions;
  @override
  MaxPullSessionEntity? get currentSession;
  @override
  String? get error;

  /// Create a copy of MaxPullSessionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MaxPullSessionStateImplCopyWith<_$MaxPullSessionStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
