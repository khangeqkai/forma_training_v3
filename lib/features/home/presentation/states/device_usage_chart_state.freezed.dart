// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_usage_chart_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$DeviceUsageChartState {
  bool get isLoading => throw _privateConstructorUsedError;
  bool get hasError => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  DeviceUsageChartDataEntity? get chartData =>
      throw _privateConstructorUsedError;
  DeviceUsageDateRange get selectedDateRange =>
      throw _privateConstructorUsedError;

  /// Create a copy of DeviceUsageChartState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DeviceUsageChartStateCopyWith<DeviceUsageChartState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DeviceUsageChartStateCopyWith<$Res> {
  factory $DeviceUsageChartStateCopyWith(DeviceUsageChartState value,
          $Res Function(DeviceUsageChartState) then) =
      _$DeviceUsageChartStateCopyWithImpl<$Res, DeviceUsageChartState>;
  @useResult
  $Res call(
      {bool isLoading,
      bool hasError,
      String? error,
      DeviceUsageChartDataEntity? chartData,
      DeviceUsageDateRange selectedDateRange});

  $DeviceUsageChartDataEntityCopyWith<$Res>? get chartData;
}

/// @nodoc
class _$DeviceUsageChartStateCopyWithImpl<$Res,
        $Val extends DeviceUsageChartState>
    implements $DeviceUsageChartStateCopyWith<$Res> {
  _$DeviceUsageChartStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DeviceUsageChartState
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
              as DeviceUsageChartDataEntity?,
      selectedDateRange: null == selectedDateRange
          ? _value.selectedDateRange
          : selectedDateRange // ignore: cast_nullable_to_non_nullable
              as DeviceUsageDateRange,
    ) as $Val);
  }

  /// Create a copy of DeviceUsageChartState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $DeviceUsageChartDataEntityCopyWith<$Res>? get chartData {
    if (_value.chartData == null) {
      return null;
    }

    return $DeviceUsageChartDataEntityCopyWith<$Res>(_value.chartData!,
        (value) {
      return _then(_value.copyWith(chartData: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$DeviceUsageChartStateImplCopyWith<$Res>
    implements $DeviceUsageChartStateCopyWith<$Res> {
  factory _$$DeviceUsageChartStateImplCopyWith(
          _$DeviceUsageChartStateImpl value,
          $Res Function(_$DeviceUsageChartStateImpl) then) =
      __$$DeviceUsageChartStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool hasError,
      String? error,
      DeviceUsageChartDataEntity? chartData,
      DeviceUsageDateRange selectedDateRange});

  @override
  $DeviceUsageChartDataEntityCopyWith<$Res>? get chartData;
}

/// @nodoc
class __$$DeviceUsageChartStateImplCopyWithImpl<$Res>
    extends _$DeviceUsageChartStateCopyWithImpl<$Res,
        _$DeviceUsageChartStateImpl>
    implements _$$DeviceUsageChartStateImplCopyWith<$Res> {
  __$$DeviceUsageChartStateImplCopyWithImpl(_$DeviceUsageChartStateImpl _value,
      $Res Function(_$DeviceUsageChartStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of DeviceUsageChartState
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
    return _then(_$DeviceUsageChartStateImpl(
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
              as DeviceUsageChartDataEntity?,
      selectedDateRange: null == selectedDateRange
          ? _value.selectedDateRange
          : selectedDateRange // ignore: cast_nullable_to_non_nullable
              as DeviceUsageDateRange,
    ));
  }
}

/// @nodoc

class _$DeviceUsageChartStateImpl extends _DeviceUsageChartState {
  const _$DeviceUsageChartStateImpl(
      {this.isLoading = false,
      this.hasError = false,
      this.error,
      this.chartData,
      this.selectedDateRange = DeviceUsageDateRange.thirtyDays})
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
  final DeviceUsageChartDataEntity? chartData;
  @override
  @JsonKey()
  final DeviceUsageDateRange selectedDateRange;

  @override
  String toString() {
    return 'DeviceUsageChartState(isLoading: $isLoading, hasError: $hasError, error: $error, chartData: $chartData, selectedDateRange: $selectedDateRange)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DeviceUsageChartStateImpl &&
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

  /// Create a copy of DeviceUsageChartState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DeviceUsageChartStateImplCopyWith<_$DeviceUsageChartStateImpl>
      get copyWith => __$$DeviceUsageChartStateImplCopyWithImpl<
          _$DeviceUsageChartStateImpl>(this, _$identity);
}

abstract class _DeviceUsageChartState extends DeviceUsageChartState {
  const factory _DeviceUsageChartState(
          {final bool isLoading,
          final bool hasError,
          final String? error,
          final DeviceUsageChartDataEntity? chartData,
          final DeviceUsageDateRange selectedDateRange}) =
      _$DeviceUsageChartStateImpl;
  const _DeviceUsageChartState._() : super._();

  @override
  bool get isLoading;
  @override
  bool get hasError;
  @override
  String? get error;
  @override
  DeviceUsageChartDataEntity? get chartData;
  @override
  DeviceUsageDateRange get selectedDateRange;

  /// Create a copy of DeviceUsageChartState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DeviceUsageChartStateImplCopyWith<_$DeviceUsageChartStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
