// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_rating_chart_data_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$RatingDistribution {
  String get rating =>
      throw _privateConstructorUsedError; // 'very_easy', 'easy', 'moderate', 'hard', 'very_hard'
  int get count => throw _privateConstructorUsedError;

  /// Create a copy of RatingDistribution
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RatingDistributionCopyWith<RatingDistribution> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RatingDistributionCopyWith<$Res> {
  factory $RatingDistributionCopyWith(
          RatingDistribution value, $Res Function(RatingDistribution) then) =
      _$RatingDistributionCopyWithImpl<$Res, RatingDistribution>;
  @useResult
  $Res call({String rating, int count});
}

/// @nodoc
class _$RatingDistributionCopyWithImpl<$Res, $Val extends RatingDistribution>
    implements $RatingDistributionCopyWith<$Res> {
  _$RatingDistributionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RatingDistribution
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rating = null,
    Object? count = null,
  }) {
    return _then(_value.copyWith(
      rating: null == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as String,
      count: null == count
          ? _value.count
          : count // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RatingDistributionImplCopyWith<$Res>
    implements $RatingDistributionCopyWith<$Res> {
  factory _$$RatingDistributionImplCopyWith(_$RatingDistributionImpl value,
          $Res Function(_$RatingDistributionImpl) then) =
      __$$RatingDistributionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String rating, int count});
}

/// @nodoc
class __$$RatingDistributionImplCopyWithImpl<$Res>
    extends _$RatingDistributionCopyWithImpl<$Res, _$RatingDistributionImpl>
    implements _$$RatingDistributionImplCopyWith<$Res> {
  __$$RatingDistributionImplCopyWithImpl(_$RatingDistributionImpl _value,
      $Res Function(_$RatingDistributionImpl) _then)
      : super(_value, _then);

  /// Create a copy of RatingDistribution
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rating = null,
    Object? count = null,
  }) {
    return _then(_$RatingDistributionImpl(
      rating: null == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as String,
      count: null == count
          ? _value.count
          : count // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$RatingDistributionImpl implements _RatingDistribution {
  const _$RatingDistributionImpl({required this.rating, required this.count});

  @override
  final String rating;
// 'very_easy', 'easy', 'moderate', 'hard', 'very_hard'
  @override
  final int count;

  @override
  String toString() {
    return 'RatingDistribution(rating: $rating, count: $count)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RatingDistributionImpl &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.count, count) || other.count == count));
  }

  @override
  int get hashCode => Object.hash(runtimeType, rating, count);

  /// Create a copy of RatingDistribution
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RatingDistributionImplCopyWith<_$RatingDistributionImpl> get copyWith =>
      __$$RatingDistributionImplCopyWithImpl<_$RatingDistributionImpl>(
          this, _$identity);
}

abstract class _RatingDistribution implements RatingDistribution {
  const factory _RatingDistribution(
      {required final String rating,
      required final int count}) = _$RatingDistributionImpl;

  @override
  String get rating; // 'very_easy', 'easy', 'moderate', 'hard', 'very_hard'
  @override
  int get count;

  /// Create a copy of RatingDistribution
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RatingDistributionImplCopyWith<_$RatingDistributionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$SessionRatingChartDataEntity {
  List<RatingDistribution> get distribution =>
      throw _privateConstructorUsedError;
  int get totalSessions => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;
  SessionRatingDateRange get dateRange => throw _privateConstructorUsedError;

  /// Create a copy of SessionRatingChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SessionRatingChartDataEntityCopyWith<SessionRatingChartDataEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SessionRatingChartDataEntityCopyWith<$Res> {
  factory $SessionRatingChartDataEntityCopyWith(
          SessionRatingChartDataEntity value,
          $Res Function(SessionRatingChartDataEntity) then) =
      _$SessionRatingChartDataEntityCopyWithImpl<$Res,
          SessionRatingChartDataEntity>;
  @useResult
  $Res call(
      {List<RatingDistribution> distribution,
      int totalSessions,
      DateTime startDate,
      DateTime endDate,
      SessionRatingDateRange dateRange});
}

/// @nodoc
class _$SessionRatingChartDataEntityCopyWithImpl<$Res,
        $Val extends SessionRatingChartDataEntity>
    implements $SessionRatingChartDataEntityCopyWith<$Res> {
  _$SessionRatingChartDataEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SessionRatingChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? distribution = null,
    Object? totalSessions = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? dateRange = null,
  }) {
    return _then(_value.copyWith(
      distribution: null == distribution
          ? _value.distribution
          : distribution // ignore: cast_nullable_to_non_nullable
              as List<RatingDistribution>,
      totalSessions: null == totalSessions
          ? _value.totalSessions
          : totalSessions // ignore: cast_nullable_to_non_nullable
              as int,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      dateRange: null == dateRange
          ? _value.dateRange
          : dateRange // ignore: cast_nullable_to_non_nullable
              as SessionRatingDateRange,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SessionRatingChartDataEntityImplCopyWith<$Res>
    implements $SessionRatingChartDataEntityCopyWith<$Res> {
  factory _$$SessionRatingChartDataEntityImplCopyWith(
          _$SessionRatingChartDataEntityImpl value,
          $Res Function(_$SessionRatingChartDataEntityImpl) then) =
      __$$SessionRatingChartDataEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<RatingDistribution> distribution,
      int totalSessions,
      DateTime startDate,
      DateTime endDate,
      SessionRatingDateRange dateRange});
}

/// @nodoc
class __$$SessionRatingChartDataEntityImplCopyWithImpl<$Res>
    extends _$SessionRatingChartDataEntityCopyWithImpl<$Res,
        _$SessionRatingChartDataEntityImpl>
    implements _$$SessionRatingChartDataEntityImplCopyWith<$Res> {
  __$$SessionRatingChartDataEntityImplCopyWithImpl(
      _$SessionRatingChartDataEntityImpl _value,
      $Res Function(_$SessionRatingChartDataEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of SessionRatingChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? distribution = null,
    Object? totalSessions = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? dateRange = null,
  }) {
    return _then(_$SessionRatingChartDataEntityImpl(
      distribution: null == distribution
          ? _value._distribution
          : distribution // ignore: cast_nullable_to_non_nullable
              as List<RatingDistribution>,
      totalSessions: null == totalSessions
          ? _value.totalSessions
          : totalSessions // ignore: cast_nullable_to_non_nullable
              as int,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      dateRange: null == dateRange
          ? _value.dateRange
          : dateRange // ignore: cast_nullable_to_non_nullable
              as SessionRatingDateRange,
    ));
  }
}

/// @nodoc

class _$SessionRatingChartDataEntityImpl extends _SessionRatingChartDataEntity {
  const _$SessionRatingChartDataEntityImpl(
      {required final List<RatingDistribution> distribution,
      required this.totalSessions,
      required this.startDate,
      required this.endDate,
      required this.dateRange})
      : _distribution = distribution,
        super._();

  final List<RatingDistribution> _distribution;
  @override
  List<RatingDistribution> get distribution {
    if (_distribution is EqualUnmodifiableListView) return _distribution;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_distribution);
  }

  @override
  final int totalSessions;
  @override
  final DateTime startDate;
  @override
  final DateTime endDate;
  @override
  final SessionRatingDateRange dateRange;

  @override
  String toString() {
    return 'SessionRatingChartDataEntity(distribution: $distribution, totalSessions: $totalSessions, startDate: $startDate, endDate: $endDate, dateRange: $dateRange)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SessionRatingChartDataEntityImpl &&
            const DeepCollectionEquality()
                .equals(other._distribution, _distribution) &&
            (identical(other.totalSessions, totalSessions) ||
                other.totalSessions == totalSessions) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.dateRange, dateRange) ||
                other.dateRange == dateRange));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_distribution),
      totalSessions,
      startDate,
      endDate,
      dateRange);

  /// Create a copy of SessionRatingChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SessionRatingChartDataEntityImplCopyWith<
          _$SessionRatingChartDataEntityImpl>
      get copyWith => __$$SessionRatingChartDataEntityImplCopyWithImpl<
          _$SessionRatingChartDataEntityImpl>(this, _$identity);
}

abstract class _SessionRatingChartDataEntity
    extends SessionRatingChartDataEntity {
  const factory _SessionRatingChartDataEntity(
          {required final List<RatingDistribution> distribution,
          required final int totalSessions,
          required final DateTime startDate,
          required final DateTime endDate,
          required final SessionRatingDateRange dateRange}) =
      _$SessionRatingChartDataEntityImpl;
  const _SessionRatingChartDataEntity._() : super._();

  @override
  List<RatingDistribution> get distribution;
  @override
  int get totalSessions;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;
  @override
  SessionRatingDateRange get dateRange;

  /// Create a copy of SessionRatingChartDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SessionRatingChartDataEntityImplCopyWith<
          _$SessionRatingChartDataEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
