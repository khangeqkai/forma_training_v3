// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_insights_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrainingInsightsEntity {
// Adherence metrics
  double get overallAdherencePct =>
      throw _privateConstructorUsedError; // % time in target zone
  AdherenceRating get adherenceRating => throw _privateConstructorUsedError;
  double get averageTargetForce => throw _privateConstructorUsedError;
  double get averageActualForce => throw _privateConstructorUsedError;
  double get maximumActualForce =>
      throw _privateConstructorUsedError; // Best/Worst rep identification
  TrainingBreakdownAnalyticsEntity? get bestRep =>
      throw _privateConstructorUsedError;
  TrainingBreakdownAnalyticsEntity? get mostChallengingRep =>
      throw _privateConstructorUsedError;

  /// Create a copy of TrainingInsightsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingInsightsEntityCopyWith<TrainingInsightsEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingInsightsEntityCopyWith<$Res> {
  factory $TrainingInsightsEntityCopyWith(TrainingInsightsEntity value,
          $Res Function(TrainingInsightsEntity) then) =
      _$TrainingInsightsEntityCopyWithImpl<$Res, TrainingInsightsEntity>;
  @useResult
  $Res call(
      {double overallAdherencePct,
      AdherenceRating adherenceRating,
      double averageTargetForce,
      double averageActualForce,
      double maximumActualForce,
      TrainingBreakdownAnalyticsEntity? bestRep,
      TrainingBreakdownAnalyticsEntity? mostChallengingRep});

  $TrainingBreakdownAnalyticsEntityCopyWith<$Res>? get bestRep;
  $TrainingBreakdownAnalyticsEntityCopyWith<$Res>? get mostChallengingRep;
}

/// @nodoc
class _$TrainingInsightsEntityCopyWithImpl<$Res,
        $Val extends TrainingInsightsEntity>
    implements $TrainingInsightsEntityCopyWith<$Res> {
  _$TrainingInsightsEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingInsightsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? overallAdherencePct = null,
    Object? adherenceRating = null,
    Object? averageTargetForce = null,
    Object? averageActualForce = null,
    Object? maximumActualForce = null,
    Object? bestRep = freezed,
    Object? mostChallengingRep = freezed,
  }) {
    return _then(_value.copyWith(
      overallAdherencePct: null == overallAdherencePct
          ? _value.overallAdherencePct
          : overallAdherencePct // ignore: cast_nullable_to_non_nullable
              as double,
      adherenceRating: null == adherenceRating
          ? _value.adherenceRating
          : adherenceRating // ignore: cast_nullable_to_non_nullable
              as AdherenceRating,
      averageTargetForce: null == averageTargetForce
          ? _value.averageTargetForce
          : averageTargetForce // ignore: cast_nullable_to_non_nullable
              as double,
      averageActualForce: null == averageActualForce
          ? _value.averageActualForce
          : averageActualForce // ignore: cast_nullable_to_non_nullable
              as double,
      maximumActualForce: null == maximumActualForce
          ? _value.maximumActualForce
          : maximumActualForce // ignore: cast_nullable_to_non_nullable
              as double,
      bestRep: freezed == bestRep
          ? _value.bestRep
          : bestRep // ignore: cast_nullable_to_non_nullable
              as TrainingBreakdownAnalyticsEntity?,
      mostChallengingRep: freezed == mostChallengingRep
          ? _value.mostChallengingRep
          : mostChallengingRep // ignore: cast_nullable_to_non_nullable
              as TrainingBreakdownAnalyticsEntity?,
    ) as $Val);
  }

  /// Create a copy of TrainingInsightsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrainingBreakdownAnalyticsEntityCopyWith<$Res>? get bestRep {
    if (_value.bestRep == null) {
      return null;
    }

    return $TrainingBreakdownAnalyticsEntityCopyWith<$Res>(_value.bestRep!,
        (value) {
      return _then(_value.copyWith(bestRep: value) as $Val);
    });
  }

  /// Create a copy of TrainingInsightsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrainingBreakdownAnalyticsEntityCopyWith<$Res>? get mostChallengingRep {
    if (_value.mostChallengingRep == null) {
      return null;
    }

    return $TrainingBreakdownAnalyticsEntityCopyWith<$Res>(
        _value.mostChallengingRep!, (value) {
      return _then(_value.copyWith(mostChallengingRep: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TrainingInsightsEntityImplCopyWith<$Res>
    implements $TrainingInsightsEntityCopyWith<$Res> {
  factory _$$TrainingInsightsEntityImplCopyWith(
          _$TrainingInsightsEntityImpl value,
          $Res Function(_$TrainingInsightsEntityImpl) then) =
      __$$TrainingInsightsEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {double overallAdherencePct,
      AdherenceRating adherenceRating,
      double averageTargetForce,
      double averageActualForce,
      double maximumActualForce,
      TrainingBreakdownAnalyticsEntity? bestRep,
      TrainingBreakdownAnalyticsEntity? mostChallengingRep});

  @override
  $TrainingBreakdownAnalyticsEntityCopyWith<$Res>? get bestRep;
  @override
  $TrainingBreakdownAnalyticsEntityCopyWith<$Res>? get mostChallengingRep;
}

/// @nodoc
class __$$TrainingInsightsEntityImplCopyWithImpl<$Res>
    extends _$TrainingInsightsEntityCopyWithImpl<$Res,
        _$TrainingInsightsEntityImpl>
    implements _$$TrainingInsightsEntityImplCopyWith<$Res> {
  __$$TrainingInsightsEntityImplCopyWithImpl(
      _$TrainingInsightsEntityImpl _value,
      $Res Function(_$TrainingInsightsEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingInsightsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? overallAdherencePct = null,
    Object? adherenceRating = null,
    Object? averageTargetForce = null,
    Object? averageActualForce = null,
    Object? maximumActualForce = null,
    Object? bestRep = freezed,
    Object? mostChallengingRep = freezed,
  }) {
    return _then(_$TrainingInsightsEntityImpl(
      overallAdherencePct: null == overallAdherencePct
          ? _value.overallAdherencePct
          : overallAdherencePct // ignore: cast_nullable_to_non_nullable
              as double,
      adherenceRating: null == adherenceRating
          ? _value.adherenceRating
          : adherenceRating // ignore: cast_nullable_to_non_nullable
              as AdherenceRating,
      averageTargetForce: null == averageTargetForce
          ? _value.averageTargetForce
          : averageTargetForce // ignore: cast_nullable_to_non_nullable
              as double,
      averageActualForce: null == averageActualForce
          ? _value.averageActualForce
          : averageActualForce // ignore: cast_nullable_to_non_nullable
              as double,
      maximumActualForce: null == maximumActualForce
          ? _value.maximumActualForce
          : maximumActualForce // ignore: cast_nullable_to_non_nullable
              as double,
      bestRep: freezed == bestRep
          ? _value.bestRep
          : bestRep // ignore: cast_nullable_to_non_nullable
              as TrainingBreakdownAnalyticsEntity?,
      mostChallengingRep: freezed == mostChallengingRep
          ? _value.mostChallengingRep
          : mostChallengingRep // ignore: cast_nullable_to_non_nullable
              as TrainingBreakdownAnalyticsEntity?,
    ));
  }
}

/// @nodoc

class _$TrainingInsightsEntityImpl extends _TrainingInsightsEntity {
  const _$TrainingInsightsEntityImpl(
      {required this.overallAdherencePct,
      required this.adherenceRating,
      required this.averageTargetForce,
      required this.averageActualForce,
      required this.maximumActualForce,
      this.bestRep,
      this.mostChallengingRep})
      : super._();

// Adherence metrics
  @override
  final double overallAdherencePct;
// % time in target zone
  @override
  final AdherenceRating adherenceRating;
  @override
  final double averageTargetForce;
  @override
  final double averageActualForce;
  @override
  final double maximumActualForce;
// Best/Worst rep identification
  @override
  final TrainingBreakdownAnalyticsEntity? bestRep;
  @override
  final TrainingBreakdownAnalyticsEntity? mostChallengingRep;

  @override
  String toString() {
    return 'TrainingInsightsEntity(overallAdherencePct: $overallAdherencePct, adherenceRating: $adherenceRating, averageTargetForce: $averageTargetForce, averageActualForce: $averageActualForce, maximumActualForce: $maximumActualForce, bestRep: $bestRep, mostChallengingRep: $mostChallengingRep)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingInsightsEntityImpl &&
            (identical(other.overallAdherencePct, overallAdherencePct) ||
                other.overallAdherencePct == overallAdherencePct) &&
            (identical(other.adherenceRating, adherenceRating) ||
                other.adherenceRating == adherenceRating) &&
            (identical(other.averageTargetForce, averageTargetForce) ||
                other.averageTargetForce == averageTargetForce) &&
            (identical(other.averageActualForce, averageActualForce) ||
                other.averageActualForce == averageActualForce) &&
            (identical(other.maximumActualForce, maximumActualForce) ||
                other.maximumActualForce == maximumActualForce) &&
            (identical(other.bestRep, bestRep) || other.bestRep == bestRep) &&
            (identical(other.mostChallengingRep, mostChallengingRep) ||
                other.mostChallengingRep == mostChallengingRep));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      overallAdherencePct,
      adherenceRating,
      averageTargetForce,
      averageActualForce,
      maximumActualForce,
      bestRep,
      mostChallengingRep);

  /// Create a copy of TrainingInsightsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingInsightsEntityImplCopyWith<_$TrainingInsightsEntityImpl>
      get copyWith => __$$TrainingInsightsEntityImplCopyWithImpl<
          _$TrainingInsightsEntityImpl>(this, _$identity);
}

abstract class _TrainingInsightsEntity extends TrainingInsightsEntity {
  const factory _TrainingInsightsEntity(
          {required final double overallAdherencePct,
          required final AdherenceRating adherenceRating,
          required final double averageTargetForce,
          required final double averageActualForce,
          required final double maximumActualForce,
          final TrainingBreakdownAnalyticsEntity? bestRep,
          final TrainingBreakdownAnalyticsEntity? mostChallengingRep}) =
      _$TrainingInsightsEntityImpl;
  const _TrainingInsightsEntity._() : super._();

// Adherence metrics
  @override
  double get overallAdherencePct; // % time in target zone
  @override
  AdherenceRating get adherenceRating;
  @override
  double get averageTargetForce;
  @override
  double get averageActualForce;
  @override
  double get maximumActualForce; // Best/Worst rep identification
  @override
  TrainingBreakdownAnalyticsEntity? get bestRep;
  @override
  TrainingBreakdownAnalyticsEntity? get mostChallengingRep;

  /// Create a copy of TrainingInsightsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingInsightsEntityImplCopyWith<_$TrainingInsightsEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
