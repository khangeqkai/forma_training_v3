// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'endurance_rep_breakdown_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$EnduranceRepBreakdownEntity {
  String get id =>
      throw _privateConstructorUsedError; // Unique rep ID: {sessionId}_rep_{sequenceNumber}
  String get userId =>
      throw _privateConstructorUsedError; // User ID for PowerSync sync
  String get enduranceSessionId =>
      throw _privateConstructorUsedError; // Parent session reference
  int get repSequenceNumber =>
      throw _privateConstructorUsedError; // Rep number in entire session (1, 2, 3...)
  HandSelection get hand =>
      throw _privateConstructorUsedError; // Left/Right/Both hand selection
  int get setNumber =>
      throw _privateConstructorUsedError; // Set number (1, 2, 3...)
  int get repInSetNumber =>
      throw _privateConstructorUsedError; // Rep number within the set (1, 2, 3...)
// Temporal data boundaries
  int get startSampleIndex =>
      throw _privateConstructorUsedError; // Start index in original temporal data
  int get endSampleIndex =>
      throw _privateConstructorUsedError; // End index in original temporal data
  int get sampleCount =>
      throw _privateConstructorUsedError; // Number of samples in this rep
// Rep outcome and timing
  RepEndingType get endingType =>
      throw _privateConstructorUsedError; // How the rep ended
  int get repDurationMs =>
      throw _privateConstructorUsedError; // Total rep duration (including hold)
  int? get workTimeMs =>
      throw _privateConstructorUsedError; // Active work time (in target zone)
// Force metrics for this rep
  double get maxForce =>
      throw _privateConstructorUsedError; // Peak force during rep
  double get avgForce =>
      throw _privateConstructorUsedError; // Average force during rep
  double? get forceStdDev =>
      throw _privateConstructorUsedError; // Force standard deviation
  double? get timeInZone =>
      throw _privateConstructorUsedError; // Time spent in target zone (percentage)
// Event tracking
  int get eventCount =>
      throw _privateConstructorUsedError; // Number of events during this rep
// Compressed temporal data for this rep only
  Uint8List get compressedTemporalData =>
      throw _privateConstructorUsedError; // Compressed force + events for this rep
  double get compressionRatio =>
      throw _privateConstructorUsedError; // Achieved compression ratio
// Timestamps
  DateTime get startTimestamp =>
      throw _privateConstructorUsedError; // When rep actually started
  DateTime? get endTimestamp =>
      throw _privateConstructorUsedError; // When rep ended (null if session ended mid-rep)
// Metadata
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt =>
      throw _privateConstructorUsedError; // Optional analysis data
  Map<String, dynamic>? get analysisMetadata =>
      throw _privateConstructorUsedError;

  /// Create a copy of EnduranceRepBreakdownEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EnduranceRepBreakdownEntityCopyWith<EnduranceRepBreakdownEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EnduranceRepBreakdownEntityCopyWith<$Res> {
  factory $EnduranceRepBreakdownEntityCopyWith(
          EnduranceRepBreakdownEntity value,
          $Res Function(EnduranceRepBreakdownEntity) then) =
      _$EnduranceRepBreakdownEntityCopyWithImpl<$Res,
          EnduranceRepBreakdownEntity>;
  @useResult
  $Res call(
      {String id,
      String userId,
      String enduranceSessionId,
      int repSequenceNumber,
      HandSelection hand,
      int setNumber,
      int repInSetNumber,
      int startSampleIndex,
      int endSampleIndex,
      int sampleCount,
      RepEndingType endingType,
      int repDurationMs,
      int? workTimeMs,
      double maxForce,
      double avgForce,
      double? forceStdDev,
      double? timeInZone,
      int eventCount,
      Uint8List compressedTemporalData,
      double compressionRatio,
      DateTime startTimestamp,
      DateTime? endTimestamp,
      DateTime createdAt,
      DateTime updatedAt,
      Map<String, dynamic>? analysisMetadata});
}

/// @nodoc
class _$EnduranceRepBreakdownEntityCopyWithImpl<$Res,
        $Val extends EnduranceRepBreakdownEntity>
    implements $EnduranceRepBreakdownEntityCopyWith<$Res> {
  _$EnduranceRepBreakdownEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EnduranceRepBreakdownEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? enduranceSessionId = null,
    Object? repSequenceNumber = null,
    Object? hand = null,
    Object? setNumber = null,
    Object? repInSetNumber = null,
    Object? startSampleIndex = null,
    Object? endSampleIndex = null,
    Object? sampleCount = null,
    Object? endingType = null,
    Object? repDurationMs = null,
    Object? workTimeMs = freezed,
    Object? maxForce = null,
    Object? avgForce = null,
    Object? forceStdDev = freezed,
    Object? timeInZone = freezed,
    Object? eventCount = null,
    Object? compressedTemporalData = null,
    Object? compressionRatio = null,
    Object? startTimestamp = null,
    Object? endTimestamp = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? analysisMetadata = freezed,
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
      repSequenceNumber: null == repSequenceNumber
          ? _value.repSequenceNumber
          : repSequenceNumber // ignore: cast_nullable_to_non_nullable
              as int,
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
      startSampleIndex: null == startSampleIndex
          ? _value.startSampleIndex
          : startSampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
      endSampleIndex: null == endSampleIndex
          ? _value.endSampleIndex
          : endSampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
      sampleCount: null == sampleCount
          ? _value.sampleCount
          : sampleCount // ignore: cast_nullable_to_non_nullable
              as int,
      endingType: null == endingType
          ? _value.endingType
          : endingType // ignore: cast_nullable_to_non_nullable
              as RepEndingType,
      repDurationMs: null == repDurationMs
          ? _value.repDurationMs
          : repDurationMs // ignore: cast_nullable_to_non_nullable
              as int,
      workTimeMs: freezed == workTimeMs
          ? _value.workTimeMs
          : workTimeMs // ignore: cast_nullable_to_non_nullable
              as int?,
      maxForce: null == maxForce
          ? _value.maxForce
          : maxForce // ignore: cast_nullable_to_non_nullable
              as double,
      avgForce: null == avgForce
          ? _value.avgForce
          : avgForce // ignore: cast_nullable_to_non_nullable
              as double,
      forceStdDev: freezed == forceStdDev
          ? _value.forceStdDev
          : forceStdDev // ignore: cast_nullable_to_non_nullable
              as double?,
      timeInZone: freezed == timeInZone
          ? _value.timeInZone
          : timeInZone // ignore: cast_nullable_to_non_nullable
              as double?,
      eventCount: null == eventCount
          ? _value.eventCount
          : eventCount // ignore: cast_nullable_to_non_nullable
              as int,
      compressedTemporalData: null == compressedTemporalData
          ? _value.compressedTemporalData
          : compressedTemporalData // ignore: cast_nullable_to_non_nullable
              as Uint8List,
      compressionRatio: null == compressionRatio
          ? _value.compressionRatio
          : compressionRatio // ignore: cast_nullable_to_non_nullable
              as double,
      startTimestamp: null == startTimestamp
          ? _value.startTimestamp
          : startTimestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endTimestamp: freezed == endTimestamp
          ? _value.endTimestamp
          : endTimestamp // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      analysisMetadata: freezed == analysisMetadata
          ? _value.analysisMetadata
          : analysisMetadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EnduranceRepBreakdownEntityImplCopyWith<$Res>
    implements $EnduranceRepBreakdownEntityCopyWith<$Res> {
  factory _$$EnduranceRepBreakdownEntityImplCopyWith(
          _$EnduranceRepBreakdownEntityImpl value,
          $Res Function(_$EnduranceRepBreakdownEntityImpl) then) =
      __$$EnduranceRepBreakdownEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String userId,
      String enduranceSessionId,
      int repSequenceNumber,
      HandSelection hand,
      int setNumber,
      int repInSetNumber,
      int startSampleIndex,
      int endSampleIndex,
      int sampleCount,
      RepEndingType endingType,
      int repDurationMs,
      int? workTimeMs,
      double maxForce,
      double avgForce,
      double? forceStdDev,
      double? timeInZone,
      int eventCount,
      Uint8List compressedTemporalData,
      double compressionRatio,
      DateTime startTimestamp,
      DateTime? endTimestamp,
      DateTime createdAt,
      DateTime updatedAt,
      Map<String, dynamic>? analysisMetadata});
}

/// @nodoc
class __$$EnduranceRepBreakdownEntityImplCopyWithImpl<$Res>
    extends _$EnduranceRepBreakdownEntityCopyWithImpl<$Res,
        _$EnduranceRepBreakdownEntityImpl>
    implements _$$EnduranceRepBreakdownEntityImplCopyWith<$Res> {
  __$$EnduranceRepBreakdownEntityImplCopyWithImpl(
      _$EnduranceRepBreakdownEntityImpl _value,
      $Res Function(_$EnduranceRepBreakdownEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of EnduranceRepBreakdownEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? enduranceSessionId = null,
    Object? repSequenceNumber = null,
    Object? hand = null,
    Object? setNumber = null,
    Object? repInSetNumber = null,
    Object? startSampleIndex = null,
    Object? endSampleIndex = null,
    Object? sampleCount = null,
    Object? endingType = null,
    Object? repDurationMs = null,
    Object? workTimeMs = freezed,
    Object? maxForce = null,
    Object? avgForce = null,
    Object? forceStdDev = freezed,
    Object? timeInZone = freezed,
    Object? eventCount = null,
    Object? compressedTemporalData = null,
    Object? compressionRatio = null,
    Object? startTimestamp = null,
    Object? endTimestamp = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? analysisMetadata = freezed,
  }) {
    return _then(_$EnduranceRepBreakdownEntityImpl(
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
      repSequenceNumber: null == repSequenceNumber
          ? _value.repSequenceNumber
          : repSequenceNumber // ignore: cast_nullable_to_non_nullable
              as int,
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
      startSampleIndex: null == startSampleIndex
          ? _value.startSampleIndex
          : startSampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
      endSampleIndex: null == endSampleIndex
          ? _value.endSampleIndex
          : endSampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
      sampleCount: null == sampleCount
          ? _value.sampleCount
          : sampleCount // ignore: cast_nullable_to_non_nullable
              as int,
      endingType: null == endingType
          ? _value.endingType
          : endingType // ignore: cast_nullable_to_non_nullable
              as RepEndingType,
      repDurationMs: null == repDurationMs
          ? _value.repDurationMs
          : repDurationMs // ignore: cast_nullable_to_non_nullable
              as int,
      workTimeMs: freezed == workTimeMs
          ? _value.workTimeMs
          : workTimeMs // ignore: cast_nullable_to_non_nullable
              as int?,
      maxForce: null == maxForce
          ? _value.maxForce
          : maxForce // ignore: cast_nullable_to_non_nullable
              as double,
      avgForce: null == avgForce
          ? _value.avgForce
          : avgForce // ignore: cast_nullable_to_non_nullable
              as double,
      forceStdDev: freezed == forceStdDev
          ? _value.forceStdDev
          : forceStdDev // ignore: cast_nullable_to_non_nullable
              as double?,
      timeInZone: freezed == timeInZone
          ? _value.timeInZone
          : timeInZone // ignore: cast_nullable_to_non_nullable
              as double?,
      eventCount: null == eventCount
          ? _value.eventCount
          : eventCount // ignore: cast_nullable_to_non_nullable
              as int,
      compressedTemporalData: null == compressedTemporalData
          ? _value.compressedTemporalData
          : compressedTemporalData // ignore: cast_nullable_to_non_nullable
              as Uint8List,
      compressionRatio: null == compressionRatio
          ? _value.compressionRatio
          : compressionRatio // ignore: cast_nullable_to_non_nullable
              as double,
      startTimestamp: null == startTimestamp
          ? _value.startTimestamp
          : startTimestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endTimestamp: freezed == endTimestamp
          ? _value.endTimestamp
          : endTimestamp // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      analysisMetadata: freezed == analysisMetadata
          ? _value._analysisMetadata
          : analysisMetadata // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// @nodoc

class _$EnduranceRepBreakdownEntityImpl
    implements _EnduranceRepBreakdownEntity {
  const _$EnduranceRepBreakdownEntityImpl(
      {required this.id,
      required this.userId,
      required this.enduranceSessionId,
      required this.repSequenceNumber,
      required this.hand,
      required this.setNumber,
      required this.repInSetNumber,
      required this.startSampleIndex,
      required this.endSampleIndex,
      required this.sampleCount,
      required this.endingType,
      required this.repDurationMs,
      this.workTimeMs,
      required this.maxForce,
      required this.avgForce,
      this.forceStdDev,
      this.timeInZone,
      required this.eventCount,
      required this.compressedTemporalData,
      required this.compressionRatio,
      required this.startTimestamp,
      this.endTimestamp,
      required this.createdAt,
      required this.updatedAt,
      final Map<String, dynamic>? analysisMetadata})
      : _analysisMetadata = analysisMetadata;

  @override
  final String id;
// Unique rep ID: {sessionId}_rep_{sequenceNumber}
  @override
  final String userId;
// User ID for PowerSync sync
  @override
  final String enduranceSessionId;
// Parent session reference
  @override
  final int repSequenceNumber;
// Rep number in entire session (1, 2, 3...)
  @override
  final HandSelection hand;
// Left/Right/Both hand selection
  @override
  final int setNumber;
// Set number (1, 2, 3...)
  @override
  final int repInSetNumber;
// Rep number within the set (1, 2, 3...)
// Temporal data boundaries
  @override
  final int startSampleIndex;
// Start index in original temporal data
  @override
  final int endSampleIndex;
// End index in original temporal data
  @override
  final int sampleCount;
// Number of samples in this rep
// Rep outcome and timing
  @override
  final RepEndingType endingType;
// How the rep ended
  @override
  final int repDurationMs;
// Total rep duration (including hold)
  @override
  final int? workTimeMs;
// Active work time (in target zone)
// Force metrics for this rep
  @override
  final double maxForce;
// Peak force during rep
  @override
  final double avgForce;
// Average force during rep
  @override
  final double? forceStdDev;
// Force standard deviation
  @override
  final double? timeInZone;
// Time spent in target zone (percentage)
// Event tracking
  @override
  final int eventCount;
// Number of events during this rep
// Compressed temporal data for this rep only
  @override
  final Uint8List compressedTemporalData;
// Compressed force + events for this rep
  @override
  final double compressionRatio;
// Achieved compression ratio
// Timestamps
  @override
  final DateTime startTimestamp;
// When rep actually started
  @override
  final DateTime? endTimestamp;
// When rep ended (null if session ended mid-rep)
// Metadata
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
// Optional analysis data
  final Map<String, dynamic>? _analysisMetadata;
// Optional analysis data
  @override
  Map<String, dynamic>? get analysisMetadata {
    final value = _analysisMetadata;
    if (value == null) return null;
    if (_analysisMetadata is EqualUnmodifiableMapView) return _analysisMetadata;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'EnduranceRepBreakdownEntity(id: $id, userId: $userId, enduranceSessionId: $enduranceSessionId, repSequenceNumber: $repSequenceNumber, hand: $hand, setNumber: $setNumber, repInSetNumber: $repInSetNumber, startSampleIndex: $startSampleIndex, endSampleIndex: $endSampleIndex, sampleCount: $sampleCount, endingType: $endingType, repDurationMs: $repDurationMs, workTimeMs: $workTimeMs, maxForce: $maxForce, avgForce: $avgForce, forceStdDev: $forceStdDev, timeInZone: $timeInZone, eventCount: $eventCount, compressedTemporalData: $compressedTemporalData, compressionRatio: $compressionRatio, startTimestamp: $startTimestamp, endTimestamp: $endTimestamp, createdAt: $createdAt, updatedAt: $updatedAt, analysisMetadata: $analysisMetadata)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EnduranceRepBreakdownEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.enduranceSessionId, enduranceSessionId) ||
                other.enduranceSessionId == enduranceSessionId) &&
            (identical(other.repSequenceNumber, repSequenceNumber) ||
                other.repSequenceNumber == repSequenceNumber) &&
            (identical(other.hand, hand) || other.hand == hand) &&
            (identical(other.setNumber, setNumber) ||
                other.setNumber == setNumber) &&
            (identical(other.repInSetNumber, repInSetNumber) ||
                other.repInSetNumber == repInSetNumber) &&
            (identical(other.startSampleIndex, startSampleIndex) ||
                other.startSampleIndex == startSampleIndex) &&
            (identical(other.endSampleIndex, endSampleIndex) ||
                other.endSampleIndex == endSampleIndex) &&
            (identical(other.sampleCount, sampleCount) ||
                other.sampleCount == sampleCount) &&
            (identical(other.endingType, endingType) ||
                other.endingType == endingType) &&
            (identical(other.repDurationMs, repDurationMs) ||
                other.repDurationMs == repDurationMs) &&
            (identical(other.workTimeMs, workTimeMs) ||
                other.workTimeMs == workTimeMs) &&
            (identical(other.maxForce, maxForce) ||
                other.maxForce == maxForce) &&
            (identical(other.avgForce, avgForce) ||
                other.avgForce == avgForce) &&
            (identical(other.forceStdDev, forceStdDev) ||
                other.forceStdDev == forceStdDev) &&
            (identical(other.timeInZone, timeInZone) ||
                other.timeInZone == timeInZone) &&
            (identical(other.eventCount, eventCount) ||
                other.eventCount == eventCount) &&
            const DeepCollectionEquality()
                .equals(other.compressedTemporalData, compressedTemporalData) &&
            (identical(other.compressionRatio, compressionRatio) ||
                other.compressionRatio == compressionRatio) &&
            (identical(other.startTimestamp, startTimestamp) ||
                other.startTimestamp == startTimestamp) &&
            (identical(other.endTimestamp, endTimestamp) ||
                other.endTimestamp == endTimestamp) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            const DeepCollectionEquality()
                .equals(other._analysisMetadata, _analysisMetadata));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        userId,
        enduranceSessionId,
        repSequenceNumber,
        hand,
        setNumber,
        repInSetNumber,
        startSampleIndex,
        endSampleIndex,
        sampleCount,
        endingType,
        repDurationMs,
        workTimeMs,
        maxForce,
        avgForce,
        forceStdDev,
        timeInZone,
        eventCount,
        const DeepCollectionEquality().hash(compressedTemporalData),
        compressionRatio,
        startTimestamp,
        endTimestamp,
        createdAt,
        updatedAt,
        const DeepCollectionEquality().hash(_analysisMetadata)
      ]);

  /// Create a copy of EnduranceRepBreakdownEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EnduranceRepBreakdownEntityImplCopyWith<_$EnduranceRepBreakdownEntityImpl>
      get copyWith => __$$EnduranceRepBreakdownEntityImplCopyWithImpl<
          _$EnduranceRepBreakdownEntityImpl>(this, _$identity);
}

abstract class _EnduranceRepBreakdownEntity
    implements EnduranceRepBreakdownEntity {
  const factory _EnduranceRepBreakdownEntity(
          {required final String id,
          required final String userId,
          required final String enduranceSessionId,
          required final int repSequenceNumber,
          required final HandSelection hand,
          required final int setNumber,
          required final int repInSetNumber,
          required final int startSampleIndex,
          required final int endSampleIndex,
          required final int sampleCount,
          required final RepEndingType endingType,
          required final int repDurationMs,
          final int? workTimeMs,
          required final double maxForce,
          required final double avgForce,
          final double? forceStdDev,
          final double? timeInZone,
          required final int eventCount,
          required final Uint8List compressedTemporalData,
          required final double compressionRatio,
          required final DateTime startTimestamp,
          final DateTime? endTimestamp,
          required final DateTime createdAt,
          required final DateTime updatedAt,
          final Map<String, dynamic>? analysisMetadata}) =
      _$EnduranceRepBreakdownEntityImpl;

  @override
  String get id; // Unique rep ID: {sessionId}_rep_{sequenceNumber}
  @override
  String get userId; // User ID for PowerSync sync
  @override
  String get enduranceSessionId; // Parent session reference
  @override
  int get repSequenceNumber; // Rep number in entire session (1, 2, 3...)
  @override
  HandSelection get hand; // Left/Right/Both hand selection
  @override
  int get setNumber; // Set number (1, 2, 3...)
  @override
  int get repInSetNumber; // Rep number within the set (1, 2, 3...)
// Temporal data boundaries
  @override
  int get startSampleIndex; // Start index in original temporal data
  @override
  int get endSampleIndex; // End index in original temporal data
  @override
  int get sampleCount; // Number of samples in this rep
// Rep outcome and timing
  @override
  RepEndingType get endingType; // How the rep ended
  @override
  int get repDurationMs; // Total rep duration (including hold)
  @override
  int? get workTimeMs; // Active work time (in target zone)
// Force metrics for this rep
  @override
  double get maxForce; // Peak force during rep
  @override
  double get avgForce; // Average force during rep
  @override
  double? get forceStdDev; // Force standard deviation
  @override
  double? get timeInZone; // Time spent in target zone (percentage)
// Event tracking
  @override
  int get eventCount; // Number of events during this rep
// Compressed temporal data for this rep only
  @override
  Uint8List
      get compressedTemporalData; // Compressed force + events for this rep
  @override
  double get compressionRatio; // Achieved compression ratio
// Timestamps
  @override
  DateTime get startTimestamp; // When rep actually started
  @override
  DateTime? get endTimestamp; // When rep ended (null if session ended mid-rep)
// Metadata
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt; // Optional analysis data
  @override
  Map<String, dynamic>? get analysisMetadata;

  /// Create a copy of EnduranceRepBreakdownEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EnduranceRepBreakdownEntityImplCopyWith<_$EnduranceRepBreakdownEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
