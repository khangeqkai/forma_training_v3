// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_rating_chart_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$SessionRatingChartState {
  bool get isLoading => throw _privateConstructorUsedError;
  bool get hasError => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  SessionRatingChartDataEntity? get chartData =>
      throw _privateConstructorUsedError;
  SessionRatingDateRange get selectedDateRange =>
      throw _privateConstructorUsedError;

  /// Create a copy of SessionRatingChartState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SessionRatingChartStateCopyWith<SessionRatingChartState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SessionRatingChartStateCopyWith<$Res> {
  factory $SessionRatingChartStateCopyWith(SessionRatingChartState value,
          $Res Function(SessionRatingChartState) then) =
      _$SessionRatingChartStateCopyWithImpl<$Res, SessionRatingChartState>;
  @useResult
  $Res call(
      {bool isLoading,
      bool hasError,
      String? error,
      SessionRatingChartDataEntity? chartData,
      SessionRatingDateRange selectedDateRange});

  $SessionRatingChartDataEntityCopyWith<$Res>? get chartData;
}

/// @nodoc
class _$SessionRatingChartStateCopyWithImpl<$Res,
        $Val extends SessionRatingChartState>
    implements $SessionRatingChartStateCopyWith<$Res> {
  _$SessionRatingChartStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SessionRatingChartState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? hasError = null,
    Object? error = freezed,
    Object? chartData = freezed,
    Object? selectedDateRange = null,
  }) {
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      hasError: null == hasError
          ? _value.hasError
          : hasError // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      chartData: freezed == chartData
          ? _value.chartData
          : chartData // ignore: cast_nullable_to_non_nullable
              as SessionRatingChartDataEntity?,
      selectedDateRange: null == selectedDateRange
          ? _value.selectedDateRange
          : selectedDateRange // ignore: cast_nullable_to_non_nullable
              as SessionRatingDateRange,
    ) as $Val);
  }

  /// Create a copy of SessionRatingChartState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SessionRatingChartDataEntityCopyWith<$Res>? get chartData {
    if (_value.chartData == null) {
      return null;
    }

    return $SessionRatingChartDataEntityCopyWith<$Res>(_value.chartData!,
        (value) {
      return _then(_value.copyWith(chartData: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$SessionRatingChartStateImplCopyWith<$Res>
    implements $SessionRatingChartStateCopyWith<$Res> {
  factory _$$SessionRatingChartStateImplCopyWith(
          _$SessionRatingChartStateImpl value,
          $Res Function(_$SessionRatingChartStateImpl) then) =
      __$$SessionRatingChartStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool hasError,
      String? error,
      SessionRatingChartDataEntity? chartData,
      SessionRatingDateRange selectedDateRange});

  @override
  $SessionRatingChartDataEntityCopyWith<$Res>? get chartData;
}

/// @nodoc
class __$$SessionRatingChartStateImplCopyWithImpl<$Res>
    extends _$SessionRatingChartStateCopyWithImpl<$Res,
        _$SessionRatingChartStateImpl>
    implements _$$SessionRatingChartStateImplCopyWith<$Res> {
  __$$SessionRatingChartStateImplCopyWithImpl(
      _$SessionRatingChartStateImpl _value,
      $Res Function(_$SessionRatingChartStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of SessionRatingChartState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? hasError = null,
    Object? error = freezed,
    Object? chartData = freezed,
    Object? selectedDateRange = null,
  }) {
    return _then(_$SessionRatingChartStateImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      hasError: null == hasError
          ? _value.hasError
          : hasError // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      chartData: freezed == chartData
          ? _value.chartData
          : chartData // ignore: cast_nullable_to_non_nullable
              as SessionRatingChartDataEntity?,
      selectedDateRange: null == selectedDateRange
          ? _value.selectedDateRange
          : selectedDateRange // ignore: cast_nullable_to_non_nullable
              as SessionRatingDateRange,
    ));
  }
}

/// @nodoc

class _$SessionRatingChartStateImpl extends _SessionRatingChartState {
  const _$SessionRatingChartStateImpl(
      {this.isLoading = false,
      this.hasError = false,
      this.error,
      this.chartData,
      this.selectedDateRange = SessionRatingDateRange.thirtyDays})
      : super._();

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool hasError;
  @override
  final String? error;
  @override
  final SessionRatingChartDataEntity? chartData;
  @override
  @JsonKey()
  final SessionRatingDateRange selectedDateRange;

  @override
  String toString() {
    return 'SessionRatingChartState(isLoading: $isLoading, hasError: $hasError, error: $error, chartData: $chartData, selectedDateRange: $selectedDateRange)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SessionRatingChartStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.hasError, hasError) ||
                other.hasError == hasError) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.chartData, chartData) ||
                other.chartData == chartData) &&
            (identical(other.selectedDateRange, selectedDateRange) ||
                other.selectedDateRange == selectedDateRange));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, isLoading, hasError, error, chartData, selectedDateRange);

  /// Create a copy of SessionRatingChartState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SessionRatingChartStateImplCopyWith<_$SessionRatingChartStateImpl>
      get copyWith => __$$SessionRatingChartStateImplCopyWithImpl<
          _$SessionRatingChartStateImpl>(this, _$identity);
}

abstract class _SessionRatingChartState extends SessionRatingChartState {
  const factory _SessionRatingChartState(
          {final bool isLoading,
          final bool hasError,
          final String? error,
          final SessionRatingChartDataEntity? chartData,
          final SessionRatingDateRange selectedDateRange}) =
      _$SessionRatingChartStateImpl;
  const _SessionRatingChartState._() : super._();

  @override
  bool get isLoading;
  @override
  bool get hasError;
  @override
  String? get error;
  @override
  SessionRatingChartDataEntity? get chartData;
  @override
  SessionRatingDateRange get selectedDateRange;

  /// Create a copy of SessionRatingChartState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SessionRatingChartStateImplCopyWith<_$SessionRatingChartStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
