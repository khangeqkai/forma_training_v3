// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'endurance_rep_breakdown_entity_minimal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$EnduranceRepBreakdownEntityMinimal {
// Primary identification
  String get id =>
      throw _privateConstructorUsedError; // Simple UUID (no business logic)
  String get userId =>
      throw _privateConstructorUsedError; // User ID for PowerSync user-level sync
  String get enduranceSessionId =>
      throw _privateConstructorUsedError; // FK to parent endurance_sessions table
// Rep classification (minimal metadata for queries)
  HandSelection get hand =>
      throw _privateConstructorUsedError; // Left/Right/None hand selection
  int get setNumber =>
      throw _privateConstructorUsedError; // Set number (1, 2, 3...)
  int get repInSetNumber =>
      throw _privateConstructorUsedError; // Rep number within the set (1, 2, 3...)
// Core data storage
  Uint8List get compressedTemporalData =>
      throw _privateConstructorUsedError; // Compressed force+event data for this rep
// Audit fields
  DateTime get createdAt =>
      throw _privateConstructorUsedError; // Record creation timestamp
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Create a copy of EnduranceRepBreakdownEntityMinimal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EnduranceRepBreakdownEntityMinimalCopyWith<
          EnduranceRepBreakdownEntityMinimal>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EnduranceRepBreakdownEntityMinimalCopyWith<$Res> {
  factory $EnduranceRepBreakdownEntityMinimalCopyWith(
          EnduranceRepBreakdownEntityMinimal value,
          $Res Function(EnduranceRepBreakdownEntityMinimal) then) =
      _$EnduranceRepBreakdownEntityMinimalCopyWithImpl<$Res,
          EnduranceRepBreakdownEntityMinimal>;
  @useResult
  $Res call(
      {String id,
      String userId,
      String enduranceSessionId,
      HandSelection hand,
      int setNumber,
      int repInSetNumber,
      Uint8List compressedTemporalData,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class _$EnduranceRepBreakdownEntityMinimalCopyWithImpl<$Res,
        $Val extends EnduranceRepBreakdownEntityMinimal>
    implements $EnduranceRepBreakdownEntityMinimalCopyWith<$Res> {
  _$EnduranceRepBreakdownEntityMinimalCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EnduranceRepBreakdownEntityMinimal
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
              as HandSelection,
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
              as Uint8List,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EnduranceRepBreakdownEntityMinimalImplCopyWith<$Res>
    implements $EnduranceRepBreakdownEntityMinimalCopyWith<$Res> {
  factory _$$EnduranceRepBreakdownEntityMinimalImplCopyWith(
          _$EnduranceRepBreakdownEntityMinimalImpl value,
          $Res Function(_$EnduranceRepBreakdownEntityMinimalImpl) then) =
      __$$EnduranceRepBreakdownEntityMinimalImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String userId,
      String enduranceSessionId,
      HandSelection hand,
      int setNumber,
      int repInSetNumber,
      Uint8List compressedTemporalData,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class __$$EnduranceRepBreakdownEntityMinimalImplCopyWithImpl<$Res>
    extends _$EnduranceRepBreakdownEntityMinimalCopyWithImpl<$Res,
        _$EnduranceRepBreakdownEntityMinimalImpl>
    implements _$$EnduranceRepBreakdownEntityMinimalImplCopyWith<$Res> {
  __$$EnduranceRepBreakdownEntityMinimalImplCopyWithImpl(
      _$EnduranceRepBreakdownEntityMinimalImpl _value,
      $Res Function(_$EnduranceRepBreakdownEntityMinimalImpl) _then)
      : super(_value, _then);

  /// Create a copy of EnduranceRepBreakdownEntityMinimal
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
    return _then(_$EnduranceRepBreakdownEntityMinimalImpl(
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
              as HandSelection,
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
              as Uint8List,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$EnduranceRepBreakdownEntityMinimalImpl
    implements _EnduranceRepBreakdownEntityMinimal {
  const _$EnduranceRepBreakdownEntityMinimalImpl(
      {required this.id,
      required this.userId,
      required this.enduranceSessionId,
      required this.hand,
      required this.setNumber,
      required this.repInSetNumber,
      required this.compressedTemporalData,
      required this.createdAt,
      required this.updatedAt});

// Primary identification
  @override
  final String id;
// Simple UUID (no business logic)
  @override
  final String userId;
// User ID for PowerSync user-level sync
  @override
  final String enduranceSessionId;
// FK to parent endurance_sessions table
// Rep classification (minimal metadata for queries)
  @override
  final HandSelection hand;
// Left/Right/None hand selection
  @override
  final int setNumber;
// Set number (1, 2, 3...)
  @override
  final int repInSetNumber;
// Rep number within the set (1, 2, 3...)
// Core data storage
  @override
  final Uint8List compressedTemporalData;
// Compressed force+event data for this rep
// Audit fields
  @override
  final DateTime createdAt;
// Record creation timestamp
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'EnduranceRepBreakdownEntityMinimal(id: $id, userId: $userId, enduranceSessionId: $enduranceSessionId, hand: $hand, setNumber: $setNumber, repInSetNumber: $repInSetNumber, compressedTemporalData: $compressedTemporalData, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EnduranceRepBreakdownEntityMinimalImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.enduranceSessionId, enduranceSessionId) ||
                other.enduranceSessionId == enduranceSessionId) &&
            (identical(other.hand, hand) || other.hand == hand) &&
            (identical(other.setNumber, setNumber) ||
                other.setNumber == setNumber) &&
            (identical(other.repInSetNumber, repInSetNumber) ||
                other.repInSetNumber == repInSetNumber) &&
            const DeepCollectionEquality()
                .equals(other.compressedTemporalData, compressedTemporalData) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      enduranceSessionId,
      hand,
      setNumber,
      repInSetNumber,
      const DeepCollectionEquality().hash(compressedTemporalData),
      createdAt,
      updatedAt);

  /// Create a copy of EnduranceRepBreakdownEntityMinimal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EnduranceRepBreakdownEntityMinimalImplCopyWith<
          _$EnduranceRepBreakdownEntityMinimalImpl>
      get copyWith => __$$EnduranceRepBreakdownEntityMinimalImplCopyWithImpl<
          _$EnduranceRepBreakdownEntityMinimalImpl>(this, _$identity);
}

abstract class _EnduranceRepBreakdownEntityMinimal
    implements EnduranceRepBreakdownEntityMinimal {
  const factory _EnduranceRepBreakdownEntityMinimal(
          {required final String id,
          required final String userId,
          required final String enduranceSessionId,
          required final HandSelection hand,
          required final int setNumber,
          required final int repInSetNumber,
          required final Uint8List compressedTemporalData,
          required final DateTime createdAt,
          required final DateTime updatedAt}) =
      _$EnduranceRepBreakdownEntityMinimalImpl;

// Primary identification
  @override
  String get id; // Simple UUID (no business logic)
  @override
  String get userId; // User ID for PowerSync user-level sync
  @override
  String get enduranceSessionId; // FK to parent endurance_sessions table
// Rep classification (minimal metadata for queries)
  @override
  HandSelection get hand; // Left/Right/None hand selection
  @override
  int get setNumber; // Set number (1, 2, 3...)
  @override
  int get repInSetNumber; // Rep number within the set (1, 2, 3...)
// Core data storage
  @override
  Uint8List
      get compressedTemporalData; // Compressed force+event data for this rep
// Audit fields
  @override
  DateTime get createdAt; // Record creation timestamp
  @override
  DateTime get updatedAt;

  /// Create a copy of EnduranceRepBreakdownEntityMinimal
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EnduranceRepBreakdownEntityMinimalImplCopyWith<
          _$EnduranceRepBreakdownEntityMinimalImpl>
      get copyWith => throw _privateConstructorUsedError;
}
