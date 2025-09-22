// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'endurance_rep_breakdown_model_minimal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

EnduranceRepBreakdownModelMinimal _$EnduranceRepBreakdownModelMinimalFromJson(
    Map<String, dynamic> json) {
  return _EnduranceRepBreakdownModelMinimal.fromJson(json);
}

/// @nodoc
mixin _$EnduranceRepBreakdownModelMinimal {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  String get userId => throw _privateConstructorUsedError;
  @JsonKey(name: 'endurance_session_id')
  String get enduranceSessionId => throw _privateConstructorUsedError;
  String get hand => throw _privateConstructorUsedError;
  @JsonKey(name: 'set_number')
  int get setNumber => throw _privateConstructorUsedError;
  @JsonKey(name: 'rep_in_set_number')
  int get repInSetNumber => throw _privateConstructorUsedError;
  @JsonKey(name: 'compressed_temporal_data')
  String get compressedTemporalData => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  String get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  String get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this EnduranceRepBreakdownModelMinimal to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EnduranceRepBreakdownModelMinimal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EnduranceRepBreakdownModelMinimalCopyWith<EnduranceRepBreakdownModelMinimal>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EnduranceRepBreakdownModelMinimalCopyWith<$Res> {
  factory $EnduranceRepBreakdownModelMinimalCopyWith(
          EnduranceRepBreakdownModelMinimal value,
          $Res Function(EnduranceRepBreakdownModelMinimal) then) =
      _$EnduranceRepBreakdownModelMinimalCopyWithImpl<$Res,
          EnduranceRepBreakdownModelMinimal>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      @JsonKey(name: 'endurance_session_id') String enduranceSessionId,
      String hand,
      @JsonKey(name: 'set_number') int setNumber,
      @JsonKey(name: 'rep_in_set_number') int repInSetNumber,
      @JsonKey(name: 'compressed_temporal_data') String compressedTemporalData,
      @JsonKey(name: 'created_at') String createdAt,
      @JsonKey(name: 'updated_at') String updatedAt});
}

/// @nodoc
class _$EnduranceRepBreakdownModelMinimalCopyWithImpl<$Res,
        $Val extends EnduranceRepBreakdownModelMinimal>
    implements $EnduranceRepBreakdownModelMinimalCopyWith<$Res> {
  _$EnduranceRepBreakdownModelMinimalCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EnduranceRepBreakdownModelMinimal
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? enduranceSessionId = null,
    Object? hand = null,
    Object? setNumber = null,
    Object? repInSetNumber = null,
    Object? compressedTemporalData = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      enduranceSessionId: null == enduranceSessionId
          ? _value.enduranceSessionId
          : enduranceSessionId // ignore: cast_nullable_to_non_nullable
              as String,
      hand: null == hand
          ? _value.hand
          : hand // ignore: cast_nullable_to_non_nullable
              as String,
      setNumber: null == setNumber
          ? _value.setNumber
          : setNumber // ignore: cast_nullable_to_non_nullable
              as int,
      repInSetNumber: null == repInSetNumber
          ? _value.repInSetNumber
          : repInSetNumber // ignore: cast_nullable_to_non_nullable
              as int,
      compressedTemporalData: null == compressedTemporalData
          ? _value.compressedTemporalData
          : compressedTemporalData // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EnduranceRepBreakdownModelMinimalImplCopyWith<$Res>
    implements $EnduranceRepBreakdownModelMinimalCopyWith<$Res> {
  factory _$$EnduranceRepBreakdownModelMinimalImplCopyWith(
          _$EnduranceRepBreakdownModelMinimalImpl value,
          $Res Function(_$EnduranceRepBreakdownModelMinimalImpl) then) =
      __$$EnduranceRepBreakdownModelMinimalImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      @JsonKey(name: 'endurance_session_id') String enduranceSessionId,
      String hand,
      @JsonKey(name: 'set_number') int setNumber,
      @JsonKey(name: 'rep_in_set_number') int repInSetNumber,
      @JsonKey(name: 'compressed_temporal_data') String compressedTemporalData,
      @JsonKey(name: 'created_at') String createdAt,
      @JsonKey(name: 'updated_at') String updatedAt});
}

/// @nodoc
class __$$EnduranceRepBreakdownModelMinimalImplCopyWithImpl<$Res>
    extends _$EnduranceRepBreakdownModelMinimalCopyWithImpl<$Res,
        _$EnduranceRepBreakdownModelMinimalImpl>
    implements _$$EnduranceRepBreakdownModelMinimalImplCopyWith<$Res> {
  __$$EnduranceRepBreakdownModelMinimalImplCopyWithImpl(
      _$EnduranceRepBreakdownModelMinimalImpl _value,
      $Res Function(_$EnduranceRepBreakdownModelMinimalImpl) _then)
      : super(_value, _then);

  /// Create a copy of EnduranceRepBreakdownModelMinimal
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? enduranceSessionId = null,
    Object? hand = null,
    Object? setNumber = null,
    Object? repInSetNumber = null,
    Object? compressedTemporalData = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$EnduranceRepBreakdownModelMinimalImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      enduranceSessionId: null == enduranceSessionId
          ? _value.enduranceSessionId
          : enduranceSessionId // ignore: cast_nullable_to_non_nullable
              as String,
      hand: null == hand
          ? _value.hand
          : hand // ignore: cast_nullable_to_non_nullable
              as String,
      setNumber: null == setNumber
          ? _value.setNumber
          : setNumber // ignore: cast_nullable_to_non_nullable
              as int,
      repInSetNumber: null == repInSetNumber
          ? _value.repInSetNumber
          : repInSetNumber // ignore: cast_nullable_to_non_nullable
              as int,
      compressedTemporalData: null == compressedTemporalData
          ? _value.compressedTemporalData
          : compressedTemporalData // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$EnduranceRepBreakdownModelMinimalImpl
    implements _EnduranceRepBreakdownModelMinimal {
  const _$EnduranceRepBreakdownModelMinimalImpl(
      {required this.id,
      @JsonKey(name: 'user_id') required this.userId,
      @JsonKey(name: 'endurance_session_id') required this.enduranceSessionId,
      required this.hand,
      @JsonKey(name: 'set_number') required this.setNumber,
      @JsonKey(name: 'rep_in_set_number') required this.repInSetNumber,
      @JsonKey(name: 'compressed_temporal_data')
      required this.compressedTemporalData,
      @JsonKey(name: 'created_at') required this.createdAt,
      @JsonKey(name: 'updated_at') required this.updatedAt});

  factory _$EnduranceRepBreakdownModelMinimalImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$EnduranceRepBreakdownModelMinimalImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'user_id')
  final String userId;
  @override
  @JsonKey(name: 'endurance_session_id')
  final String enduranceSessionId;
  @override
  final String hand;
  @override
  @JsonKey(name: 'set_number')
  final int setNumber;
  @override
  @JsonKey(name: 'rep_in_set_number')
  final int repInSetNumber;
  @override
  @JsonKey(name: 'compressed_temporal_data')
  final String compressedTemporalData;
  @override
  @JsonKey(name: 'created_at')
  final String createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final String updatedAt;

  @override
  String toString() {
    return 'EnduranceRepBreakdownModelMinimal(id: $id, userId: $userId, enduranceSessionId: $enduranceSessionId, hand: $hand, setNumber: $setNumber, repInSetNumber: $repInSetNumber, compressedTemporalData: $compressedTemporalData, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EnduranceRepBreakdownModelMinimalImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.enduranceSessionId, enduranceSessionId) ||
                other.enduranceSessionId == enduranceSessionId) &&
            (identical(other.hand, hand) || other.hand == hand) &&
            (identical(other.setNumber, setNumber) ||
                other.setNumber == setNumber) &&
            (identical(other.repInSetNumber, repInSetNumber) ||
                other.repInSetNumber == repInSetNumber) &&
            (identical(other.compressedTemporalData, compressedTemporalData) ||
                other.compressedTemporalData == compressedTemporalData) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      enduranceSessionId,
      hand,
      setNumber,
      repInSetNumber,
      compressedTemporalData,
      createdAt,
      updatedAt);

  /// Create a copy of EnduranceRepBreakdownModelMinimal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EnduranceRepBreakdownModelMinimalImplCopyWith<
          _$EnduranceRepBreakdownModelMinimalImpl>
      get copyWith => __$$EnduranceRepBreakdownModelMinimalImplCopyWithImpl<
          _$EnduranceRepBreakdownModelMinimalImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EnduranceRepBreakdownModelMinimalImplToJson(
      this,
    );
  }
}

abstract class _EnduranceRepBreakdownModelMinimal
    implements EnduranceRepBreakdownModelMinimal {
  const factory _EnduranceRepBreakdownModelMinimal(
          {required final String id,
          @JsonKey(name: 'user_id') required final String userId,
          @JsonKey(name: 'endurance_session_id')
          required final String enduranceSessionId,
          required final String hand,
          @JsonKey(name: 'set_number') required final int setNumber,
          @JsonKey(name: 'rep_in_set_number') required final int repInSetNumber,
          @JsonKey(name: 'compressed_temporal_data')
          required final String compressedTemporalData,
          @JsonKey(name: 'created_at') required final String createdAt,
          @JsonKey(name: 'updated_at') required final String updatedAt}) =
      _$EnduranceRepBreakdownModelMinimalImpl;

  factory _EnduranceRepBreakdownModelMinimal.fromJson(
          Map<String, dynamic> json) =
      _$EnduranceRepBreakdownModelMinimalImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'user_id')
  String get userId;
  @override
  @JsonKey(name: 'endurance_session_id')
  String get enduranceSessionId;
  @override
  String get hand;
  @override
  @JsonKey(name: 'set_number')
  int get setNumber;
  @override
  @JsonKey(name: 'rep_in_set_number')
  int get repInSetNumber;
  @override
  @JsonKey(name: 'compressed_temporal_data')
  String get compressedTemporalData;
  @override
  @JsonKey(name: 'created_at')
  String get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  String get updatedAt;

  /// Create a copy of EnduranceRepBreakdownModelMinimal
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EnduranceRepBreakdownModelMinimalImplCopyWith<
          _$EnduranceRepBreakdownModelMinimalImpl>
      get copyWith => throw _privateConstructorUsedError;
}
