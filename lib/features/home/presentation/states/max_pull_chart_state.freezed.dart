// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'max_pull_chart_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$MaxPullChartState {
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isLoadingDevices => throw _privateConstructorUsedError;
  MaxPullChartDataEntity? get chartData => throw _privateConstructorUsedError;
  List<TrainingDeviceEntity> get availableDevices =>
      throw _privateConstructorUsedError;
  String? get selectedDeviceId =>
      throw _privateConstructorUsedError; // Single device selection
  MaxPullDateRange get selectedDateRange => throw _privateConstructorUsedError;
  MaxPullChartValueMode get valueMode => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  /// Create a copy of MaxPullChartState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MaxPullChartStateCopyWith<MaxPullChartState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MaxPullChartStateCopyWith<$Res> {
  factory $MaxPullChartStateCopyWith(
          MaxPullChartState value, $Res Function(MaxPullChartState) then) =
      _$MaxPullChartStateCopyWithImpl<$Res, MaxPullChartState>;
  @useResult
  $Res call(
      {bool isLoading,
      bool isLoadingDevices,
      MaxPullChartDataEntity? chartData,
      List<TrainingDeviceEntity> availableDevices,
      String? selectedDeviceId,
      MaxPullDateRange selectedDateRange,
      MaxPullChartValueMode valueMode,
      String? error});

  $MaxPullChartDataEntityCopyWith<$Res>? get chartData;
}

/// @nodoc
class _$MaxPullChartStateCopyWithImpl<$Res, $Val extends MaxPullChartState>
    implements $MaxPullChartStateCopyWith<$Res> {
  _$MaxPullChartStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MaxPullChartState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isLoadingDevices = null,
    Object? chartData = freezed,
    Object? availableDevices = null,
    Object? selectedDeviceId = freezed,
    Object? selectedDateRange = null,
    Object? valueMode = null,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingDevices: null == isLoadingDevices
          ? _value.isLoadingDevices
          : isLoadingDevices // ignore: cast_nullable_to_non_nullable
              as bool,
      chartData: freezed == chartData
          ? _value.chartData
          : chartData // ignore: cast_nullable_to_non_nullable
              as MaxPullChartDataEntity?,
      availableDevices: null == availableDevices
          ? _value.availableDevices
          : availableDevices // ignore: cast_nullable_to_non_nullable
              as List<TrainingDeviceEntity>,
      selectedDeviceId: freezed == selectedDeviceId
          ? _value.selectedDeviceId
          : selectedDeviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedDateRange: null == selectedDateRange
          ? _value.selectedDateRange
          : selectedDateRange // ignore: cast_nullable_to_non_nullable
              as MaxPullDateRange,
      valueMode: null == valueMode
          ? _value.valueMode
          : valueMode // ignore: cast_nullable_to_non_nullable
              as MaxPullChartValueMode,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of MaxPullChartState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MaxPullChartDataEntityCopyWith<$Res>? get chartData {
    if (_value.chartData == null) {
      return null;
    }

    return $MaxPullChartDataEntityCopyWith<$Res>(_value.chartData!, (value) {
      return _then(_value.copyWith(chartData: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$MaxPullChartStateImplCopyWith<$Res>
    implements $MaxPullChartStateCopyWith<$Res> {
  factory _$$MaxPullChartStateImplCopyWith(_$MaxPullChartStateImpl value,
          $Res Function(_$MaxPullChartStateImpl) then) =
      __$$MaxPullChartStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isLoadingDevices,
      MaxPullChartDataEntity? chartData,
      List<TrainingDeviceEntity> availableDevices,
      String? selectedDeviceId,
      MaxPullDateRange selectedDateRange,
      MaxPullChartValueMode valueMode,
      String? error});

  @override
  $MaxPullChartDataEntityCopyWith<$Res>? get chartData;
}

/// @nodoc
class __$$MaxPullChartStateImplCopyWithImpl<$Res>
    extends _$MaxPullChartStateCopyWithImpl<$Res, _$MaxPullChartStateImpl>
    implements _$$MaxPullChartStateImplCopyWith<$Res> {
  __$$MaxPullChartStateImplCopyWithImpl(_$MaxPullChartStateImpl _value,
      $Res Function(_$MaxPullChartStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of MaxPullChartState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isLoadingDevices = null,
    Object? chartData = freezed,
    Object? availableDevices = null,
    Object? selectedDeviceId = freezed,
    Object? selectedDateRange = null,
    Object? valueMode = null,
    Object? error = freezed,
  }) {
    return _then(_$MaxPullChartStateImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingDevices: null == isLoadingDevices
          ? _value.isLoadingDevices
          : isLoadingDevices // ignore: cast_nullable_to_non_nullable
              as bool,
      chartData: freezed == chartData
          ? _value.chartData
          : chartData // ignore: cast_nullable_to_non_nullable
              as MaxPullChartDataEntity?,
      availableDevices: null == availableDevices
          ? _value._availableDevices
          : availableDevices // ignore: cast_nullable_to_non_nullable
              as List<TrainingDeviceEntity>,
      selectedDeviceId: freezed == selectedDeviceId
          ? _value.selectedDeviceId
          : selectedDeviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedDateRange: null == selectedDateRange
          ? _value.selectedDateRange
          : selectedDateRange // ignore: cast_nullable_to_non_nullable
              as MaxPullDateRange,
      valueMode: null == valueMode
          ? _value.valueMode
          : valueMode // ignore: cast_nullable_to_non_nullable
              as MaxPullChartValueMode,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$MaxPullChartStateImpl extends _MaxPullChartState {
  const _$MaxPullChartStateImpl(
      {this.isLoading = false,
      this.isLoadingDevices = false,
      this.chartData,
      final List<TrainingDeviceEntity> availableDevices = const [],
      this.selectedDeviceId,
      this.selectedDateRange = MaxPullDateRange.last7Days,
      this.valueMode = MaxPullChartValueMode.weight,
      this.error})
      : _availableDevices = availableDevices,
        super._();

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isLoadingDevices;
  @override
  final MaxPullChartDataEntity? chartData;
  final List<TrainingDeviceEntity> _availableDevices;
  @override
  @JsonKey()
  List<TrainingDeviceEntity> get availableDevices {
    if (_availableDevices is EqualUnmodifiableListView)
      return _availableDevices;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_availableDevices);
  }

  @override
  final String? selectedDeviceId;
// Single device selection
  @override
  @JsonKey()
  final MaxPullDateRange selectedDateRange;
  @override
  @JsonKey()
  final MaxPullChartValueMode valueMode;
  @override
  final String? error;

  @override
  String toString() {
    return 'MaxPullChartState(isLoading: $isLoading, isLoadingDevices: $isLoadingDevices, chartData: $chartData, availableDevices: $availableDevices, selectedDeviceId: $selectedDeviceId, selectedDateRange: $selectedDateRange, valueMode: $valueMode, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MaxPullChartStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isLoadingDevices, isLoadingDevices) ||
                other.isLoadingDevices == isLoadingDevices) &&
            (identical(other.chartData, chartData) ||
                other.chartData == chartData) &&
            const DeepCollectionEquality()
                .equals(other._availableDevices, _availableDevices) &&
            (identical(other.selectedDeviceId, selectedDeviceId) ||
                other.selectedDeviceId == selectedDeviceId) &&
            (identical(other.selectedDateRange, selectedDateRange) ||
                other.selectedDateRange == selectedDateRange) &&
            (identical(other.valueMode, valueMode) ||
                other.valueMode == valueMode) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isLoadingDevices,
      chartData,
      const DeepCollectionEquality().hash(_availableDevices),
      selectedDeviceId,
      selectedDateRange,
      valueMode,
      error);

  /// Create a copy of MaxPullChartState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MaxPullChartStateImplCopyWith<_$MaxPullChartStateImpl> get copyWith =>
      __$$MaxPullChartStateImplCopyWithImpl<_$MaxPullChartStateImpl>(
          this, _$identity);
}

abstract class _MaxPullChartState extends MaxPullChartState {
  const factory _MaxPullChartState(
      {final bool isLoading,
      final bool isLoadingDevices,
      final MaxPullChartDataEntity? chartData,
      final List<TrainingDeviceEntity> availableDevices,
      final String? selectedDeviceId,
      final MaxPullDateRange selectedDateRange,
      final MaxPullChartValueMode valueMode,
      final String? error}) = _$MaxPullChartStateImpl;
  const _MaxPullChartState._() : super._();

  @override
  bool get isLoading;
  @override
  bool get isLoadingDevices;
  @override
  MaxPullChartDataEntity? get chartData;
  @override
  List<TrainingDeviceEntity> get availableDevices;
  @override
  String? get selectedDeviceId; // Single device selection
  @override
  MaxPullDateRange get selectedDateRange;
  @override
  MaxPullChartValueMode get valueMode;
  @override
  String? get error;

  /// Create a copy of MaxPullChartState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MaxPullChartStateImplCopyWith<_$MaxPullChartStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
