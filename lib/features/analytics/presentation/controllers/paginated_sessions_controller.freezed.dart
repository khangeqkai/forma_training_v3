// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paginated_sessions_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$PaginatedSessionsState {
  List<MaxPullSessionEntity> get sessions => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isLoadingMore => throw _privateConstructorUsedError;
  bool get hasMoreData => throw _privateConstructorUsedError;
  int get currentPage => throw _privateConstructorUsedError;
  int get pageSize => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  /// Create a copy of PaginatedSessionsState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PaginatedSessionsStateCopyWith<PaginatedSessionsState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PaginatedSessionsStateCopyWith<$Res> {
  factory $PaginatedSessionsStateCopyWith(PaginatedSessionsState value,
          $Res Function(PaginatedSessionsState) then) =
      _$PaginatedSessionsStateCopyWithImpl<$Res, PaginatedSessionsState>;
  @useResult
  $Res call(
      {List<MaxPullSessionEntity> sessions,
      bool isLoading,
      bool isLoadingMore,
      bool hasMoreData,
      int currentPage,
      int pageSize,
      String? error});
}

/// @nodoc
class _$PaginatedSessionsStateCopyWithImpl<$Res,
        $Val extends PaginatedSessionsState>
    implements $PaginatedSessionsStateCopyWith<$Res> {
  _$PaginatedSessionsStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PaginatedSessionsState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessions = null,
    Object? isLoading = null,
    Object? isLoadingMore = null,
    Object? hasMoreData = null,
    Object? currentPage = null,
    Object? pageSize = null,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      sessions: null == sessions
          ? _value.sessions
          : sessions // ignore: cast_nullable_to_non_nullable
              as List<MaxPullSessionEntity>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingMore: null == isLoadingMore
          ? _value.isLoadingMore
          : isLoadingMore // ignore: cast_nullable_to_non_nullable
              as bool,
      hasMoreData: null == hasMoreData
          ? _value.hasMoreData
          : hasMoreData // ignore: cast_nullable_to_non_nullable
              as bool,
      currentPage: null == currentPage
          ? _value.currentPage
          : currentPage // ignore: cast_nullable_to_non_nullable
              as int,
      pageSize: null == pageSize
          ? _value.pageSize
          : pageSize // ignore: cast_nullable_to_non_nullable
              as int,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PaginatedSessionsStateImplCopyWith<$Res>
    implements $PaginatedSessionsStateCopyWith<$Res> {
  factory _$$PaginatedSessionsStateImplCopyWith(
          _$PaginatedSessionsStateImpl value,
          $Res Function(_$PaginatedSessionsStateImpl) then) =
      __$$PaginatedSessionsStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<MaxPullSessionEntity> sessions,
      bool isLoading,
      bool isLoadingMore,
      bool hasMoreData,
      int currentPage,
      int pageSize,
      String? error});
}

/// @nodoc
class __$$PaginatedSessionsStateImplCopyWithImpl<$Res>
    extends _$PaginatedSessionsStateCopyWithImpl<$Res,
        _$PaginatedSessionsStateImpl>
    implements _$$PaginatedSessionsStateImplCopyWith<$Res> {
  __$$PaginatedSessionsStateImplCopyWithImpl(
      _$PaginatedSessionsStateImpl _value,
      $Res Function(_$PaginatedSessionsStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of PaginatedSessionsState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessions = null,
    Object? isLoading = null,
    Object? isLoadingMore = null,
    Object? hasMoreData = null,
    Object? currentPage = null,
    Object? pageSize = null,
    Object? error = freezed,
  }) {
    return _then(_$PaginatedSessionsStateImpl(
      sessions: null == sessions
          ? _value._sessions
          : sessions // ignore: cast_nullable_to_non_nullable
              as List<MaxPullSessionEntity>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingMore: null == isLoadingMore
          ? _value.isLoadingMore
          : isLoadingMore // ignore: cast_nullable_to_non_nullable
              as bool,
      hasMoreData: null == hasMoreData
          ? _value.hasMoreData
          : hasMoreData // ignore: cast_nullable_to_non_nullable
              as bool,
      currentPage: null == currentPage
          ? _value.currentPage
          : currentPage // ignore: cast_nullable_to_non_nullable
              as int,
      pageSize: null == pageSize
          ? _value.pageSize
          : pageSize // ignore: cast_nullable_to_non_nullable
              as int,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$PaginatedSessionsStateImpl implements _PaginatedSessionsState {
  const _$PaginatedSessionsStateImpl(
      {final List<MaxPullSessionEntity> sessions = const [],
      this.isLoading = false,
      this.isLoadingMore = false,
      this.hasMoreData = false,
      this.currentPage = 0,
      this.pageSize = 20,
      this.error})
      : _sessions = sessions;

  final List<MaxPullSessionEntity> _sessions;
  @override
  @JsonKey()
  List<MaxPullSessionEntity> get sessions {
    if (_sessions is EqualUnmodifiableListView) return _sessions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sessions);
  }

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isLoadingMore;
  @override
  @JsonKey()
  final bool hasMoreData;
  @override
  @JsonKey()
  final int currentPage;
  @override
  @JsonKey()
  final int pageSize;
  @override
  final String? error;

  @override
  String toString() {
    return 'PaginatedSessionsState(sessions: $sessions, isLoading: $isLoading, isLoadingMore: $isLoadingMore, hasMoreData: $hasMoreData, currentPage: $currentPage, pageSize: $pageSize, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PaginatedSessionsStateImpl &&
            const DeepCollectionEquality().equals(other._sessions, _sessions) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isLoadingMore, isLoadingMore) ||
                other.isLoadingMore == isLoadingMore) &&
            (identical(other.hasMoreData, hasMoreData) ||
                other.hasMoreData == hasMoreData) &&
            (identical(other.currentPage, currentPage) ||
                other.currentPage == currentPage) &&
            (identical(other.pageSize, pageSize) ||
                other.pageSize == pageSize) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_sessions),
      isLoading,
      isLoadingMore,
      hasMoreData,
      currentPage,
      pageSize,
      error);

  /// Create a copy of PaginatedSessionsState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PaginatedSessionsStateImplCopyWith<_$PaginatedSessionsStateImpl>
      get copyWith => __$$PaginatedSessionsStateImplCopyWithImpl<
          _$PaginatedSessionsStateImpl>(this, _$identity);
}

abstract class _PaginatedSessionsState implements PaginatedSessionsState {
  const factory _PaginatedSessionsState(
      {final List<MaxPullSessionEntity> sessions,
      final bool isLoading,
      final bool isLoadingMore,
      final bool hasMoreData,
      final int currentPage,
      final int pageSize,
      final String? error}) = _$PaginatedSessionsStateImpl;

  @override
  List<MaxPullSessionEntity> get sessions;
  @override
  bool get isLoading;
  @override
  bool get isLoadingMore;
  @override
  bool get hasMoreData;
  @override
  int get currentPage;
  @override
  int get pageSize;
  @override
  String? get error;

  /// Create a copy of PaginatedSessionsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PaginatedSessionsStateImplCopyWith<_$PaginatedSessionsStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
