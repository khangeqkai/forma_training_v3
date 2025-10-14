// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_overview_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BestMetric {
  double get value => throw _privateConstructorUsedError;
  int get pullIndex => throw _privateConstructorUsedError;
  PullEntity get pull => throw _privateConstructorUsedError;

  /// Create a copy of BestMetric
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BestMetricCopyWith<BestMetric> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BestMetricCopyWith<$Res> {
  factory $BestMetricCopyWith(
          BestMetric value, $Res Function(BestMetric) then) =
      _$BestMetricCopyWithImpl<$Res, BestMetric>;
  @useResult
  $Res call({double value, int pullIndex, PullEntity pull});

  $PullEntityCopyWith<$Res> get pull;
}

/// @nodoc
class _$BestMetricCopyWithImpl<$Res, $Val extends BestMetric>
    implements $BestMetricCopyWith<$Res> {
  _$BestMetricCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BestMetric
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = null,
    Object? pullIndex = null,
    Object? pull = null,
  }) {
    return _then(_value.copyWith(
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      pullIndex: null == pullIndex
          ? _value.pullIndex
          : pullIndex // ignore: cast_nullable_to_non_nullable
              as int,
      pull: null == pull
          ? _value.pull
          : pull // ignore: cast_nullable_to_non_nullable
              as PullEntity,
    ) as $Val);
  }

  /// Create a copy of BestMetric
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PullEntityCopyWith<$Res> get pull {
    return $PullEntityCopyWith<$Res>(_value.pull, (value) {
      return _then(_value.copyWith(pull: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$BestMetricImplCopyWith<$Res>
    implements $BestMetricCopyWith<$Res> {
  factory _$$BestMetricImplCopyWith(
          _$BestMetricImpl value, $Res Function(_$BestMetricImpl) then) =
      __$$BestMetricImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({double value, int pullIndex, PullEntity pull});

  @override
  $PullEntityCopyWith<$Res> get pull;
}

/// @nodoc
class __$$BestMetricImplCopyWithImpl<$Res>
    extends _$BestMetricCopyWithImpl<$Res, _$BestMetricImpl>
    implements _$$BestMetricImplCopyWith<$Res> {
  __$$BestMetricImplCopyWithImpl(
      _$BestMetricImpl _value, $Res Function(_$BestMetricImpl) _then)
      : super(_value, _then);

  /// Create a copy of BestMetric
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = null,
    Object? pullIndex = null,
    Object? pull = null,
  }) {
    return _then(_$BestMetricImpl(
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      pullIndex: null == pullIndex
          ? _value.pullIndex
          : pullIndex // ignore: cast_nullable_to_non_nullable
              as int,
      pull: null == pull
          ? _value.pull
          : pull // ignore: cast_nullable_to_non_nullable
              as PullEntity,
    ));
  }
}

/// @nodoc

class _$BestMetricImpl implements _BestMetric {
  const _$BestMetricImpl(
      {required this.value, required this.pullIndex, required this.pull});

  @override
  final double value;
  @override
  final int pullIndex;
  @override
  final PullEntity pull;

  @override
  String toString() {
    return 'BestMetric(value: $value, pullIndex: $pullIndex, pull: $pull)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BestMetricImpl &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.pullIndex, pullIndex) ||
                other.pullIndex == pullIndex) &&
            (identical(other.pull, pull) || other.pull == pull));
  }

  @override
  int get hashCode => Object.hash(runtimeType, value, pullIndex, pull);

  /// Create a copy of BestMetric
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BestMetricImplCopyWith<_$BestMetricImpl> get copyWith =>
      __$$BestMetricImplCopyWithImpl<_$BestMetricImpl>(this, _$identity);
}

abstract class _BestMetric implements BestMetric {
  const factory _BestMetric(
      {required final double value,
      required final int pullIndex,
      required final PullEntity pull}) = _$BestMetricImpl;

  @override
  double get value;
  @override
  int get pullIndex;
  @override
  PullEntity get pull;

  /// Create a copy of BestMetric
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BestMetricImplCopyWith<_$BestMetricImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$HandMetrics {
  int get totalPulls => throw _privateConstructorUsedError;
  BestMetric? get peakForce => throw _privateConstructorUsedError;
  BestMetric? get rfd => throw _privateConstructorUsedError;
  BestMetric? get sustainableForce => throw _privateConstructorUsedError;
  BestMetric? get contactStrength100ms => throw _privateConstructorUsedError;
  BestMetric? get contactStrength200ms => throw _privateConstructorUsedError;
  double get averageForce => throw _privateConstructorUsedError;
  double get averageDuration => throw _privateConstructorUsedError;

  /// Create a copy of HandMetrics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HandMetricsCopyWith<HandMetrics> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HandMetricsCopyWith<$Res> {
  factory $HandMetricsCopyWith(
          HandMetrics value, $Res Function(HandMetrics) then) =
      _$HandMetricsCopyWithImpl<$Res, HandMetrics>;
  @useResult
  $Res call(
      {int totalPulls,
      BestMetric? peakForce,
      BestMetric? rfd,
      BestMetric? sustainableForce,
      BestMetric? contactStrength100ms,
      BestMetric? contactStrength200ms,
      double averageForce,
      double averageDuration});

  $BestMetricCopyWith<$Res>? get peakForce;
  $BestMetricCopyWith<$Res>? get rfd;
  $BestMetricCopyWith<$Res>? get sustainableForce;
  $BestMetricCopyWith<$Res>? get contactStrength100ms;
  $BestMetricCopyWith<$Res>? get contactStrength200ms;
}

/// @nodoc
class _$HandMetricsCopyWithImpl<$Res, $Val extends HandMetrics>
    implements $HandMetricsCopyWith<$Res> {
  _$HandMetricsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HandMetrics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalPulls = null,
    Object? peakForce = freezed,
    Object? rfd = freezed,
    Object? sustainableForce = freezed,
    Object? contactStrength100ms = freezed,
    Object? contactStrength200ms = freezed,
    Object? averageForce = null,
    Object? averageDuration = null,
  }) {
    return _then(_value.copyWith(
      totalPulls: null == totalPulls
          ? _value.totalPulls
          : totalPulls // ignore: cast_nullable_to_non_nullable
              as int,
      peakForce: freezed == peakForce
          ? _value.peakForce
          : peakForce // ignore: cast_nullable_to_non_nullable
              as BestMetric?,
      rfd: freezed == rfd
          ? _value.rfd
          : rfd // ignore: cast_nullable_to_non_nullable
              as BestMetric?,
      sustainableForce: freezed == sustainableForce
          ? _value.sustainableForce
          : sustainableForce // ignore: cast_nullable_to_non_nullable
              as BestMetric?,
      contactStrength100ms: freezed == contactStrength100ms
          ? _value.contactStrength100ms
          : contactStrength100ms // ignore: cast_nullable_to_non_nullable
              as BestMetric?,
      contactStrength200ms: freezed == contactStrength200ms
          ? _value.contactStrength200ms
          : contactStrength200ms // ignore: cast_nullable_to_non_nullable
              as BestMetric?,
      averageForce: null == averageForce
          ? _value.averageForce
          : averageForce // ignore: cast_nullable_to_non_nullable
              as double,
      averageDuration: null == averageDuration
          ? _value.averageDuration
          : averageDuration // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }

  /// Create a copy of HandMetrics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BestMetricCopyWith<$Res>? get peakForce {
    if (_value.peakForce == null) {
      return null;
    }

    return $BestMetricCopyWith<$Res>(_value.peakForce!, (value) {
      return _then(_value.copyWith(peakForce: value) as $Val);
    });
  }

  /// Create a copy of HandMetrics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BestMetricCopyWith<$Res>? get rfd {
    if (_value.rfd == null) {
      return null;
    }

    return $BestMetricCopyWith<$Res>(_value.rfd!, (value) {
      return _then(_value.copyWith(rfd: value) as $Val);
    });
  }

  /// Create a copy of HandMetrics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BestMetricCopyWith<$Res>? get sustainableForce {
    if (_value.sustainableForce == null) {
      return null;
    }

    return $BestMetricCopyWith<$Res>(_value.sustainableForce!, (value) {
      return _then(_value.copyWith(sustainableForce: value) as $Val);
    });
  }

  /// Create a copy of HandMetrics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BestMetricCopyWith<$Res>? get contactStrength100ms {
    if (_value.contactStrength100ms == null) {
      return null;
    }

    return $BestMetricCopyWith<$Res>(_value.contactStrength100ms!, (value) {
      return _then(_value.copyWith(contactStrength100ms: value) as $Val);
    });
  }

  /// Create a copy of HandMetrics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BestMetricCopyWith<$Res>? get contactStrength200ms {
    if (_value.contactStrength200ms == null) {
      return null;
    }

    return $BestMetricCopyWith<$Res>(_value.contactStrength200ms!, (value) {
      return _then(_value.copyWith(contactStrength200ms: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$HandMetricsImplCopyWith<$Res>
    implements $HandMetricsCopyWith<$Res> {
  factory _$$HandMetricsImplCopyWith(
          _$HandMetricsImpl value, $Res Function(_$HandMetricsImpl) then) =
      __$$HandMetricsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int totalPulls,
      BestMetric? peakForce,
      BestMetric? rfd,
      BestMetric? sustainableForce,
      BestMetric? contactStrength100ms,
      BestMetric? contactStrength200ms,
      double averageForce,
      double averageDuration});

  @override
  $BestMetricCopyWith<$Res>? get peakForce;
  @override
  $BestMetricCopyWith<$Res>? get rfd;
  @override
  $BestMetricCopyWith<$Res>? get sustainableForce;
  @override
  $BestMetricCopyWith<$Res>? get contactStrength100ms;
  @override
  $BestMetricCopyWith<$Res>? get contactStrength200ms;
}

/// @nodoc
class __$$HandMetricsImplCopyWithImpl<$Res>
    extends _$HandMetricsCopyWithImpl<$Res, _$HandMetricsImpl>
    implements _$$HandMetricsImplCopyWith<$Res> {
  __$$HandMetricsImplCopyWithImpl(
      _$HandMetricsImpl _value, $Res Function(_$HandMetricsImpl) _then)
      : super(_value, _then);

  /// Create a copy of HandMetrics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalPulls = null,
    Object? peakForce = freezed,
    Object? rfd = freezed,
    Object? sustainableForce = freezed,
    Object? contactStrength100ms = freezed,
    Object? contactStrength200ms = freezed,
    Object? averageForce = null,
    Object? averageDuration = null,
  }) {
    return _then(_$HandMetricsImpl(
      totalPulls: null == totalPulls
          ? _value.totalPulls
          : totalPulls // ignore: cast_nullable_to_non_nullable
              as int,
      peakForce: freezed == peakForce
          ? _value.peakForce
          : peakForce // ignore: cast_nullable_to_non_nullable
              as BestMetric?,
      rfd: freezed == rfd
          ? _value.rfd
          : rfd // ignore: cast_nullable_to_non_nullable
              as BestMetric?,
      sustainableForce: freezed == sustainableForce
          ? _value.sustainableForce
          : sustainableForce // ignore: cast_nullable_to_non_nullable
              as BestMetric?,
      contactStrength100ms: freezed == contactStrength100ms
          ? _value.contactStrength100ms
          : contactStrength100ms // ignore: cast_nullable_to_non_nullable
              as BestMetric?,
      contactStrength200ms: freezed == contactStrength200ms
          ? _value.contactStrength200ms
          : contactStrength200ms // ignore: cast_nullable_to_non_nullable
              as BestMetric?,
      averageForce: null == averageForce
          ? _value.averageForce
          : averageForce // ignore: cast_nullable_to_non_nullable
              as double,
      averageDuration: null == averageDuration
          ? _value.averageDuration
          : averageDuration // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc

class _$HandMetricsImpl implements _HandMetrics {
  const _$HandMetricsImpl(
      {required this.totalPulls,
      required this.peakForce,
      required this.rfd,
      required this.sustainableForce,
      required this.contactStrength100ms,
      required this.contactStrength200ms,
      required this.averageForce,
      required this.averageDuration});

  @override
  final int totalPulls;
  @override
  final BestMetric? peakForce;
  @override
  final BestMetric? rfd;
  @override
  final BestMetric? sustainableForce;
  @override
  final BestMetric? contactStrength100ms;
  @override
  final BestMetric? contactStrength200ms;
  @override
  final double averageForce;
  @override
  final double averageDuration;

  @override
  String toString() {
    return 'HandMetrics(totalPulls: $totalPulls, peakForce: $peakForce, rfd: $rfd, sustainableForce: $sustainableForce, contactStrength100ms: $contactStrength100ms, contactStrength200ms: $contactStrength200ms, averageForce: $averageForce, averageDuration: $averageDuration)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HandMetricsImpl &&
            (identical(other.totalPulls, totalPulls) ||
                other.totalPulls == totalPulls) &&
            (identical(other.peakForce, peakForce) ||
                other.peakForce == peakForce) &&
            (identical(other.rfd, rfd) || other.rfd == rfd) &&
            (identical(other.sustainableForce, sustainableForce) ||
                other.sustainableForce == sustainableForce) &&
            (identical(other.contactStrength100ms, contactStrength100ms) ||
                other.contactStrength100ms == contactStrength100ms) &&
            (identical(other.contactStrength200ms, contactStrength200ms) ||
                other.contactStrength200ms == contactStrength200ms) &&
            (identical(other.averageForce, averageForce) ||
                other.averageForce == averageForce) &&
            (identical(other.averageDuration, averageDuration) ||
                other.averageDuration == averageDuration));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      totalPulls,
      peakForce,
      rfd,
      sustainableForce,
      contactStrength100ms,
      contactStrength200ms,
      averageForce,
      averageDuration);

  /// Create a copy of HandMetrics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HandMetricsImplCopyWith<_$HandMetricsImpl> get copyWith =>
      __$$HandMetricsImplCopyWithImpl<_$HandMetricsImpl>(this, _$identity);
}

abstract class _HandMetrics implements HandMetrics {
  const factory _HandMetrics(
      {required final int totalPulls,
      required final BestMetric? peakForce,
      required final BestMetric? rfd,
      required final BestMetric? sustainableForce,
      required final BestMetric? contactStrength100ms,
      required final BestMetric? contactStrength200ms,
      required final double averageForce,
      required final double averageDuration}) = _$HandMetricsImpl;

  @override
  int get totalPulls;
  @override
  BestMetric? get peakForce;
  @override
  BestMetric? get rfd;
  @override
  BestMetric? get sustainableForce;
  @override
  BestMetric? get contactStrength100ms;
  @override
  BestMetric? get contactStrength200ms;
  @override
  double get averageForce;
  @override
  double get averageDuration;

  /// Create a copy of HandMetrics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HandMetricsImplCopyWith<_$HandMetricsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$SessionOverviewEntity {
  HandMetrics get leftHand => throw _privateConstructorUsedError;
  HandMetrics get rightHand => throw _privateConstructorUsedError;
  int get totalPulls => throw _privateConstructorUsedError;

  /// Create a copy of SessionOverviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SessionOverviewEntityCopyWith<SessionOverviewEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SessionOverviewEntityCopyWith<$Res> {
  factory $SessionOverviewEntityCopyWith(SessionOverviewEntity value,
          $Res Function(SessionOverviewEntity) then) =
      _$SessionOverviewEntityCopyWithImpl<$Res, SessionOverviewEntity>;
  @useResult
  $Res call({HandMetrics leftHand, HandMetrics rightHand, int totalPulls});

  $HandMetricsCopyWith<$Res> get leftHand;
  $HandMetricsCopyWith<$Res> get rightHand;
}

/// @nodoc
class _$SessionOverviewEntityCopyWithImpl<$Res,
        $Val extends SessionOverviewEntity>
    implements $SessionOverviewEntityCopyWith<$Res> {
  _$SessionOverviewEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SessionOverviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? leftHand = null,
    Object? rightHand = null,
    Object? totalPulls = null,
  }) {
    return _then(_value.copyWith(
      leftHand: null == leftHand
          ? _value.leftHand
          : leftHand // ignore: cast_nullable_to_non_nullable
              as HandMetrics,
      rightHand: null == rightHand
          ? _value.rightHand
          : rightHand // ignore: cast_nullable_to_non_nullable
              as HandMetrics,
      totalPulls: null == totalPulls
          ? _value.totalPulls
          : totalPulls // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }

  /// Create a copy of SessionOverviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HandMetricsCopyWith<$Res> get leftHand {
    return $HandMetricsCopyWith<$Res>(_value.leftHand, (value) {
      return _then(_value.copyWith(leftHand: value) as $Val);
    });
  }

  /// Create a copy of SessionOverviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HandMetricsCopyWith<$Res> get rightHand {
    return $HandMetricsCopyWith<$Res>(_value.rightHand, (value) {
      return _then(_value.copyWith(rightHand: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$SessionOverviewEntityImplCopyWith<$Res>
    implements $SessionOverviewEntityCopyWith<$Res> {
  factory _$$SessionOverviewEntityImplCopyWith(
          _$SessionOverviewEntityImpl value,
          $Res Function(_$SessionOverviewEntityImpl) then) =
      __$$SessionOverviewEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({HandMetrics leftHand, HandMetrics rightHand, int totalPulls});

  @override
  $HandMetricsCopyWith<$Res> get leftHand;
  @override
  $HandMetricsCopyWith<$Res> get rightHand;
}

/// @nodoc
class __$$SessionOverviewEntityImplCopyWithImpl<$Res>
    extends _$SessionOverviewEntityCopyWithImpl<$Res,
        _$SessionOverviewEntityImpl>
    implements _$$SessionOverviewEntityImplCopyWith<$Res> {
  __$$SessionOverviewEntityImplCopyWithImpl(_$SessionOverviewEntityImpl _value,
      $Res Function(_$SessionOverviewEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of SessionOverviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? leftHand = null,
    Object? rightHand = null,
    Object? totalPulls = null,
  }) {
    return _then(_$SessionOverviewEntityImpl(
      leftHand: null == leftHand
          ? _value.leftHand
          : leftHand // ignore: cast_nullable_to_non_nullable
              as HandMetrics,
      rightHand: null == rightHand
          ? _value.rightHand
          : rightHand // ignore: cast_nullable_to_non_nullable
              as HandMetrics,
      totalPulls: null == totalPulls
          ? _value.totalPulls
          : totalPulls // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$SessionOverviewEntityImpl implements _SessionOverviewEntity {
  const _$SessionOverviewEntityImpl(
      {required this.leftHand,
      required this.rightHand,
      required this.totalPulls});

  @override
  final HandMetrics leftHand;
  @override
  final HandMetrics rightHand;
  @override
  final int totalPulls;

  @override
  String toString() {
    return 'SessionOverviewEntity(leftHand: $leftHand, rightHand: $rightHand, totalPulls: $totalPulls)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SessionOverviewEntityImpl &&
            (identical(other.leftHand, leftHand) ||
                other.leftHand == leftHand) &&
            (identical(other.rightHand, rightHand) ||
                other.rightHand == rightHand) &&
            (identical(other.totalPulls, totalPulls) ||
                other.totalPulls == totalPulls));
  }

  @override
  int get hashCode => Object.hash(runtimeType, leftHand, rightHand, totalPulls);

  /// Create a copy of SessionOverviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SessionOverviewEntityImplCopyWith<_$SessionOverviewEntityImpl>
      get copyWith => __$$SessionOverviewEntityImplCopyWithImpl<
          _$SessionOverviewEntityImpl>(this, _$identity);
}

abstract class _SessionOverviewEntity implements SessionOverviewEntity {
  const factory _SessionOverviewEntity(
      {required final HandMetrics leftHand,
      required final HandMetrics rightHand,
      required final int totalPulls}) = _$SessionOverviewEntityImpl;

  @override
  HandMetrics get leftHand;
  @override
  HandMetrics get rightHand;
  @override
  int get totalPulls;

  /// Create a copy of SessionOverviewEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SessionOverviewEntityImplCopyWith<_$SessionOverviewEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
