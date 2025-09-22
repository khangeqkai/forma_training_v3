// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'endurance_rep_breakdown_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

EnduranceRepBreakdownModel _$EnduranceRepBreakdownModelFromJson(
    Map<String, dynamic> json) {
  return _EnduranceRepBreakdownModel.fromJson(json);
}

/// @nodoc
mixin _$EnduranceRepBreakdownModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  String get userId => throw _privateConstructorUsedError;
  @JsonKey(name: 'endurance_session_id')
  String get enduranceSessionId => throw _privateConstructorUsedError;
  @JsonKey(name: 'rep_sequence_number')
  int get repSequenceNumber => throw _privateConstructorUsedError;
  String get hand => throw _privateConstructorUsedError;
  @JsonKey(name: 'set_number')
  int get setNumber => throw _privateConstructorUsedError;
  @JsonKey(name: 'rep_in_set_number')
  int get repInSetNumber => throw _privateConstructorUsedError;
  @JsonKey(name: 'start_sample_index')
  int get startSampleIndex => throw _privateConstructorUsedError;
  @JsonKey(name: 'end_sample_index')
  int get endSampleIndex => throw _privateConstructorUsedError;
  @JsonKey(name: 'sample_count')
  int get sampleCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'ending_type')
  String get endingType => throw _privateConstructorUsedError;
  @JsonKey(name: 'rep_duration_ms')
  int get repDurationMs => throw _privateConstructorUsedError;
  @JsonKey(name: 'work_time_ms')
  int? get workTimeMs => throw _privateConstructorUsedError;
  @JsonKey(name: 'max_force')
  double get maxForce => throw _privateConstructorUsedError;
  @JsonKey(name: 'avg_force')
  double get avgForce => throw _privateConstructorUsedError;
  @JsonKey(name: 'force_std_dev')
  double? get forceStdDev => throw _privateConstructorUsedError;
  @JsonKey(name: 'time_in_zone')
  double? get timeInZone => throw _privateConstructorUsedError;
  @JsonKey(name: 'event_count')
  int get eventCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'compressed_temporal_data')
  String get compressedTemporalData => throw _privateConstructorUsedError;
  @JsonKey(name: 'compression_ratio')
  double get compressionRatio => throw _privateConstructorUsedError;
  @JsonKey(name: 'start_timestamp')
  String get startTimestamp => throw _privateConstructorUsedError;
  @JsonKey(name: 'end_timestamp')
  String? get endTimestamp => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  String get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  String get updatedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'analysis_metadata')
  String? get analysisMetadata => throw _privateConstructorUsedError;

  /// Serializes this EnduranceRepBreakdownModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EnduranceRepBreakdownModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EnduranceRepBreakdownModelCopyWith<EnduranceRepBreakdownModel>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EnduranceRepBreakdownModelCopyWith<$Res> {
  factory $EnduranceRepBreakdownModelCopyWith(EnduranceRepBreakdownModel value,
          $Res Function(EnduranceRepBreakdownModel) then) =
      _$EnduranceRepBreakdownModelCopyWithImpl<$Res,
          EnduranceRepBreakdownModel>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      @JsonKey(name: 'endurance_session_id') String enduranceSessionId,
      @JsonKey(name: 'rep_sequence_number') int repSequenceNumber,
      String hand,
      @JsonKey(name: 'set_number') int setNumber,
      @JsonKey(name: 'rep_in_set_number') int repInSetNumber,
      @JsonKey(name: 'start_sample_index') int startSampleIndex,
      @JsonKey(name: 'end_sample_index') int endSampleIndex,
      @JsonKey(name: 'sample_count') int sampleCount,
      @JsonKey(name: 'ending_type') String endingType,
      @JsonKey(name: 'rep_duration_ms') int repDurationMs,
      @JsonKey(name: 'work_time_ms') int? workTimeMs,
      @JsonKey(name: 'max_force') double maxForce,
      @JsonKey(name: 'avg_force') double avgForce,
      @JsonKey(name: 'force_std_dev') double? forceStdDev,
      @JsonKey(name: 'time_in_zone') double? timeInZone,
      @JsonKey(name: 'event_count') int eventCount,
      @JsonKey(name: 'compressed_temporal_data') String compressedTemporalData,
      @JsonKey(name: 'compression_ratio') double compressionRatio,
      @JsonKey(name: 'start_timestamp') String startTimestamp,
      @JsonKey(name: 'end_timestamp') String? endTimestamp,
      @JsonKey(name: 'created_at') String createdAt,
      @JsonKey(name: 'updated_at') String updatedAt,
      @JsonKey(name: 'analysis_metadata') String? analysisMetadata});
}

/// @nodoc
class _$EnduranceRepBreakdownModelCopyWithImpl<$Res,
        $Val extends EnduranceRepBreakdownModel>
    implements $EnduranceRepBreakdownModelCopyWith<$Res> {
  _$EnduranceRepBreakdownModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EnduranceRepBreakdownModel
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
              as String,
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
              as String,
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
              as String,
      compressionRatio: null == compressionRatio
          ? _value.compressionRatio
          : compressionRatio // ignore: cast_nullable_to_non_nullable
              as double,
      startTimestamp: null == startTimestamp
          ? _value.startTimestamp
          : startTimestamp // ignore: cast_nullable_to_non_nullable
              as String,
      endTimestamp: freezed == endTimestamp
          ? _value.endTimestamp
          : endTimestamp // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String,
      analysisMetadata: freezed == analysisMetadata
          ? _value.analysisMetadata
          : analysisMetadata // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EnduranceRepBreakdownModelImplCopyWith<$Res>
    implements $EnduranceRepBreakdownModelCopyWith<$Res> {
  factory _$$EnduranceRepBreakdownModelImplCopyWith(
          _$EnduranceRepBreakdownModelImpl value,
          $Res Function(_$EnduranceRepBreakdownModelImpl) then) =
      __$$EnduranceRepBreakdownModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'user_id') String userId,
      @JsonKey(name: 'endurance_session_id') String enduranceSessionId,
      @JsonKey(name: 'rep_sequence_number') int repSequenceNumber,
      String hand,
      @JsonKey(name: 'set_number') int setNumber,
      @JsonKey(name: 'rep_in_set_number') int repInSetNumber,
      @JsonKey(name: 'start_sample_index') int startSampleIndex,
      @JsonKey(name: 'end_sample_index') int endSampleIndex,
      @JsonKey(name: 'sample_count') int sampleCount,
      @JsonKey(name: 'ending_type') String endingType,
      @JsonKey(name: 'rep_duration_ms') int repDurationMs,
      @JsonKey(name: 'work_time_ms') int? workTimeMs,
      @JsonKey(name: 'max_force') double maxForce,
      @JsonKey(name: 'avg_force') double avgForce,
      @JsonKey(name: 'force_std_dev') double? forceStdDev,
      @JsonKey(name: 'time_in_zone') double? timeInZone,
      @JsonKey(name: 'event_count') int eventCount,
      @JsonKey(name: 'compressed_temporal_data') String compressedTemporalData,
      @JsonKey(name: 'compression_ratio') double compressionRatio,
      @JsonKey(name: 'start_timestamp') String startTimestamp,
      @JsonKey(name: 'end_timestamp') String? endTimestamp,
      @JsonKey(name: 'created_at') String createdAt,
      @JsonKey(name: 'updated_at') String updatedAt,
      @JsonKey(name: 'analysis_metadata') String? analysisMetadata});
}

/// @nodoc
class __$$EnduranceRepBreakdownModelImplCopyWithImpl<$Res>
    extends _$EnduranceRepBreakdownModelCopyWithImpl<$Res,
        _$EnduranceRepBreakdownModelImpl>
    implements _$$EnduranceRepBreakdownModelImplCopyWith<$Res> {
  __$$EnduranceRepBreakdownModelImplCopyWithImpl(
      _$EnduranceRepBreakdownModelImpl _value,
      $Res Function(_$EnduranceRepBreakdownModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of EnduranceRepBreakdownModel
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
    return _then(_$EnduranceRepBreakdownModelImpl(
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
              as String,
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
              as String,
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
              as String,
      compressionRatio: null == compressionRatio
          ? _value.compressionRatio
          : compressionRatio // ignore: cast_nullable_to_non_nullable
              as double,
      startTimestamp: null == startTimestamp
          ? _value.startTimestamp
          : startTimestamp // ignore: cast_nullable_to_non_nullable
              as String,
      endTimestamp: freezed == endTimestamp
          ? _value.endTimestamp
          : endTimestamp // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String,
      analysisMetadata: freezed == analysisMetadata
          ? _value.analysisMetadata
          : analysisMetadata // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$EnduranceRepBreakdownModelImpl implements _EnduranceRepBreakdownModel {
  const _$EnduranceRepBreakdownModelImpl(
      {required this.id,
      @JsonKey(name: 'user_id') required this.userId,
      @JsonKey(name: 'endurance_session_id') required this.enduranceSessionId,
      @JsonKey(name: 'rep_sequence_number') required this.repSequenceNumber,
      required this.hand,
      @JsonKey(name: 'set_number') required this.setNumber,
      @JsonKey(name: 'rep_in_set_number') required this.repInSetNumber,
      @JsonKey(name: 'start_sample_index') required this.startSampleIndex,
      @JsonKey(name: 'end_sample_index') required this.endSampleIndex,
      @JsonKey(name: 'sample_count') required this.sampleCount,
      @JsonKey(name: 'ending_type') required this.endingType,
      @JsonKey(name: 'rep_duration_ms') required this.repDurationMs,
      @JsonKey(name: 'work_time_ms') this.workTimeMs,
      @JsonKey(name: 'max_force') required this.maxForce,
      @JsonKey(name: 'avg_force') required this.avgForce,
      @JsonKey(name: 'force_std_dev') this.forceStdDev,
      @JsonKey(name: 'time_in_zone') this.timeInZone,
      @JsonKey(name: 'event_count') required this.eventCount,
      @JsonKey(name: 'compressed_temporal_data')
      required this.compressedTemporalData,
      @JsonKey(name: 'compression_ratio') required this.compressionRatio,
      @JsonKey(name: 'start_timestamp') required this.startTimestamp,
      @JsonKey(name: 'end_timestamp') this.endTimestamp,
      @JsonKey(name: 'created_at') required this.createdAt,
      @JsonKey(name: 'updated_at') required this.updatedAt,
      @JsonKey(name: 'analysis_metadata') this.analysisMetadata});

  factory _$EnduranceRepBreakdownModelImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$EnduranceRepBreakdownModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'user_id')
  final String userId;
  @override
  @JsonKey(name: 'endurance_session_id')
  final String enduranceSessionId;
  @override
  @JsonKey(name: 'rep_sequence_number')
  final int repSequenceNumber;
  @override
  final String hand;
  @override
  @JsonKey(name: 'set_number')
  final int setNumber;
  @override
  @JsonKey(name: 'rep_in_set_number')
  final int repInSetNumber;
  @override
  @JsonKey(name: 'start_sample_index')
  final int startSampleIndex;
  @override
  @JsonKey(name: 'end_sample_index')
  final int endSampleIndex;
  @override
  @JsonKey(name: 'sample_count')
  final int sampleCount;
  @override
  @JsonKey(name: 'ending_type')
  final String endingType;
  @override
  @JsonKey(name: 'rep_duration_ms')
  final int repDurationMs;
  @override
  @JsonKey(name: 'work_time_ms')
  final int? workTimeMs;
  @override
  @JsonKey(name: 'max_force')
  final double maxForce;
  @override
  @JsonKey(name: 'avg_force')
  final double avgForce;
  @override
  @JsonKey(name: 'force_std_dev')
  final double? forceStdDev;
  @override
  @JsonKey(name: 'time_in_zone')
  final double? timeInZone;
  @override
  @JsonKey(name: 'event_count')
  final int eventCount;
  @override
  @JsonKey(name: 'compressed_temporal_data')
  final String compressedTemporalData;
  @override
  @JsonKey(name: 'compression_ratio')
  final double compressionRatio;
  @override
  @JsonKey(name: 'start_timestamp')
  final String startTimestamp;
  @override
  @JsonKey(name: 'end_timestamp')
  final String? endTimestamp;
  @override
  @JsonKey(name: 'created_at')
  final String createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final String updatedAt;
  @override
  @JsonKey(name: 'analysis_metadata')
  final String? analysisMetadata;

  @override
  String toString() {
    return 'EnduranceRepBreakdownModel(id: $id, userId: $userId, enduranceSessionId: $enduranceSessionId, repSequenceNumber: $repSequenceNumber, hand: $hand, setNumber: $setNumber, repInSetNumber: $repInSetNumber, startSampleIndex: $startSampleIndex, endSampleIndex: $endSampleIndex, sampleCount: $sampleCount, endingType: $endingType, repDurationMs: $repDurationMs, workTimeMs: $workTimeMs, maxForce: $maxForce, avgForce: $avgForce, forceStdDev: $forceStdDev, timeInZone: $timeInZone, eventCount: $eventCount, compressedTemporalData: $compressedTemporalData, compressionRatio: $compressionRatio, startTimestamp: $startTimestamp, endTimestamp: $endTimestamp, createdAt: $createdAt, updatedAt: $updatedAt, analysisMetadata: $analysisMetadata)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EnduranceRepBreakdownModelImpl &&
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
            (identical(other.compressedTemporalData, compressedTemporalData) ||
                other.compressedTemporalData == compressedTemporalData) &&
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
            (identical(other.analysisMetadata, analysisMetadata) ||
                other.analysisMetadata == analysisMetadata));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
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
        compressedTemporalData,
        compressionRatio,
        startTimestamp,
        endTimestamp,
        createdAt,
        updatedAt,
        analysisMetadata
      ]);

  /// Create a copy of EnduranceRepBreakdownModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EnduranceRepBreakdownModelImplCopyWith<_$EnduranceRepBreakdownModelImpl>
      get copyWith => __$$EnduranceRepBreakdownModelImplCopyWithImpl<
          _$EnduranceRepBreakdownModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EnduranceRepBreakdownModelImplToJson(
      this,
    );
  }
}

abstract class _EnduranceRepBreakdownModel
    implements EnduranceRepBreakdownModel {
  const factory _EnduranceRepBreakdownModel(
      {required final String id,
      @JsonKey(name: 'user_id') required final String userId,
      @JsonKey(name: 'endurance_session_id')
      required final String enduranceSessionId,
      @JsonKey(name: 'rep_sequence_number')
      required final int repSequenceNumber,
      required final String hand,
      @JsonKey(name: 'set_number') required final int setNumber,
      @JsonKey(name: 'rep_in_set_number') required final int repInSetNumber,
      @JsonKey(name: 'start_sample_index') required final int startSampleIndex,
      @JsonKey(name: 'end_sample_index') required final int endSampleIndex,
      @JsonKey(name: 'sample_count') required final int sampleCount,
      @JsonKey(name: 'ending_type') required final String endingType,
      @JsonKey(name: 'rep_duration_ms') required final int repDurationMs,
      @JsonKey(name: 'work_time_ms') final int? workTimeMs,
      @JsonKey(name: 'max_force') required final double maxForce,
      @JsonKey(name: 'avg_force') required final double avgForce,
      @JsonKey(name: 'force_std_dev') final double? forceStdDev,
      @JsonKey(name: 'time_in_zone') final double? timeInZone,
      @JsonKey(name: 'event_count') required final int eventCount,
      @JsonKey(name: 'compressed_temporal_data')
      required final String compressedTemporalData,
      @JsonKey(name: 'compression_ratio')
      required final double compressionRatio,
      @JsonKey(name: 'start_timestamp') required final String startTimestamp,
      @JsonKey(name: 'end_timestamp') final String? endTimestamp,
      @JsonKey(name: 'created_at') required final String createdAt,
      @JsonKey(name: 'updated_at') required final String updatedAt,
      @JsonKey(name: 'analysis_metadata')
      final String? analysisMetadata}) = _$EnduranceRepBreakdownModelImpl;

  factory _EnduranceRepBreakdownModel.fromJson(Map<String, dynamic> json) =
      _$EnduranceRepBreakdownModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'user_id')
  String get userId;
  @override
  @JsonKey(name: 'endurance_session_id')
  String get enduranceSessionId;
  @override
  @JsonKey(name: 'rep_sequence_number')
  int get repSequenceNumber;
  @override
  String get hand;
  @override
  @JsonKey(name: 'set_number')
  int get setNumber;
  @override
  @JsonKey(name: 'rep_in_set_number')
  int get repInSetNumber;
  @override
  @JsonKey(name: 'start_sample_index')
  int get startSampleIndex;
  @override
  @JsonKey(name: 'end_sample_index')
  int get endSampleIndex;
  @override
  @JsonKey(name: 'sample_count')
  int get sampleCount;
  @override
  @JsonKey(name: 'ending_type')
  String get endingType;
  @override
  @JsonKey(name: 'rep_duration_ms')
  int get repDurationMs;
  @override
  @JsonKey(name: 'work_time_ms')
  int? get workTimeMs;
  @override
  @JsonKey(name: 'max_force')
  double get maxForce;
  @override
  @JsonKey(name: 'avg_force')
  double get avgForce;
  @override
  @JsonKey(name: 'force_std_dev')
  double? get forceStdDev;
  @override
  @JsonKey(name: 'time_in_zone')
  double? get timeInZone;
  @override
  @JsonKey(name: 'event_count')
  int get eventCount;
  @override
  @JsonKey(name: 'compressed_temporal_data')
  String get compressedTemporalData;
  @override
  @JsonKey(name: 'compression_ratio')
  double get compressionRatio;
  @override
  @JsonKey(name: 'start_timestamp')
  String get startTimestamp;
  @override
  @JsonKey(name: 'end_timestamp')
  String? get endTimestamp;
  @override
  @JsonKey(name: 'created_at')
  String get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  String get updatedAt;
  @override
  @JsonKey(name: 'analysis_metadata')
  String? get analysisMetadata;

  /// Create a copy of EnduranceRepBreakdownModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EnduranceRepBreakdownModelImplCopyWith<_$EnduranceRepBreakdownModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
