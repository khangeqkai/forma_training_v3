// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'climbing_metrics_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ClimbingMetricsState {
  bool get isLoading => throw _privateConstructorUsedError;
  ClimbingMetricsEntity? get metrics => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  /// Create a copy of ClimbingMetricsState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ClimbingMetricsStateCopyWith<ClimbingMetricsState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClimbingMetricsStateCopyWith<$Res> {
  factory $ClimbingMetricsStateCopyWith(ClimbingMetricsState value,
          $Res Function(ClimbingMetricsState) then) =
      _$ClimbingMetricsStateCopyWithImpl<$Res, ClimbingMetricsState>;
  @useResult
  $Res call({bool isLoading, ClimbingMetricsEntity? metrics, String? error});

  $ClimbingMetricsEntityCopyWith<$Res>? get metrics;
}

/// @nodoc
class _$ClimbingMetricsStateCopyWithImpl<$Res,
        $Val extends ClimbingMetricsState>
    implements $ClimbingMetricsStateCopyWith<$Res> {
  _$ClimbingMetricsStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ClimbingMetricsState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? metrics = freezed,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      metrics: freezed == metrics
          ? _value.metrics
          : metrics // ignore: cast_nullable_to_non_nullable
              as ClimbingMetricsEntity?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of ClimbingMetricsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ClimbingMetricsEntityCopyWith<$Res>? get metrics {
    if (_value.metrics == null) {
      return null;
    }

    return $ClimbingMetricsEntityCopyWith<$Res>(_value.metrics!, (value) {
      return _then(_value.copyWith(metrics: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ClimbingMetricsStateImplCopyWith<$Res>
    implements $ClimbingMetricsStateCopyWith<$Res> {
  factory _$$ClimbingMetricsStateImplCopyWith(_$ClimbingMetricsStateImpl value,
          $Res Function(_$ClimbingMetricsStateImpl) then) =
      __$$ClimbingMetricsStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({bool isLoading, ClimbingMetricsEntity? metrics, String? error});

  @override
  $ClimbingMetricsEntityCopyWith<$Res>? get metrics;
}

/// @nodoc
class __$$ClimbingMetricsStateImplCopyWithImpl<$Res>
    extends _$ClimbingMetricsStateCopyWithImpl<$Res, _$ClimbingMetricsStateImpl>
    implements _$$ClimbingMetricsStateImplCopyWith<$Res> {
  __$$ClimbingMetricsStateImplCopyWithImpl(_$ClimbingMetricsStateImpl _value,
      $Res Function(_$ClimbingMetricsStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of ClimbingMetricsState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? metrics = freezed,
    Object? error = freezed,
  }) {
    return _then(_$ClimbingMetricsStateImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      metrics: freezed == metrics
          ? _value.metrics
          : metrics // ignore: cast_nullable_to_non_nullable
              as ClimbingMetricsEntity?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ClimbingMetricsStateImpl
    with DiagnosticableTreeMixin
    implements _ClimbingMetricsState {
  const _$ClimbingMetricsStateImpl(
      {this.isLoading = false, this.metrics, this.error});

  @override
  @JsonKey()
  final bool isLoading;
  @override
  final ClimbingMetricsEntity? metrics;
  @override
  final String? error;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'ClimbingMetricsState(isLoading: $isLoading, metrics: $metrics, error: $error)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'ClimbingMetricsState'))
      ..add(DiagnosticsProperty('isLoading', isLoading))
      ..add(DiagnosticsProperty('metrics', metrics))
      ..add(DiagnosticsProperty('error', error));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClimbingMetricsStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.metrics, metrics) || other.metrics == metrics) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isLoading, metrics, error);

  /// Create a copy of ClimbingMetricsState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ClimbingMetricsStateImplCopyWith<_$ClimbingMetricsStateImpl>
      get copyWith =>
          __$$ClimbingMetricsStateImplCopyWithImpl<_$ClimbingMetricsStateImpl>(
              this, _$identity);
}

abstract class _ClimbingMetricsState implements ClimbingMetricsState {
  const factory _ClimbingMetricsState(
      {final bool isLoading,
      final ClimbingMetricsEntity? metrics,
      final String? error}) = _$ClimbingMetricsStateImpl;

  @override
  bool get isLoading;
  @override
  ClimbingMetricsEntity? get metrics;
  @override
  String? get error;

  /// Create a copy of ClimbingMetricsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ClimbingMetricsStateImplCopyWith<_$ClimbingMetricsStateImpl>
      get copyWith => throw _privateConstructorUsedError;
}
