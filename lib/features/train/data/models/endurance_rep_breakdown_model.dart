import 'dart:convert';
import 'dart:typed_data';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/endurance_rep_breakdown_entity.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../domain/services/endurance_rep_breakdown_service.dart';

part 'endurance_rep_breakdown_model.freezed.dart';
part 'endurance_rep_breakdown_model.g.dart';

/// Data model for endurance rep breakdown database operations
@freezed
class EnduranceRepBreakdownModel with _$EnduranceRepBreakdownModel {
  const factory EnduranceRepBreakdownModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'endurance_session_id') required String enduranceSessionId,
    @JsonKey(name: 'rep_sequence_number') required int repSequenceNumber,
    required String hand,
    @JsonKey(name: 'set_number') required int setNumber,
    @JsonKey(name: 'rep_in_set_number') required int repInSetNumber,
    @JsonKey(name: 'start_sample_index') required int startSampleIndex,
    @JsonKey(name: 'end_sample_index') required int endSampleIndex,
    @JsonKey(name: 'sample_count') required int sampleCount,
    @JsonKey(name: 'ending_type') required String endingType,
    @JsonKey(name: 'rep_duration_ms') required int repDurationMs,
    @JsonKey(name: 'work_time_ms') int? workTimeMs,
    @JsonKey(name: 'max_force') required double maxForce,
    @JsonKey(name: 'avg_force') required double avgForce,
    @JsonKey(name: 'force_std_dev') double? forceStdDev,
    @JsonKey(name: 'time_in_zone') double? timeInZone,
    @JsonKey(name: 'event_count') required int eventCount,
    @JsonKey(name: 'compressed_temporal_data') required String compressedTemporalData,
    @JsonKey(name: 'compression_ratio') required double compressionRatio,
    @JsonKey(name: 'start_timestamp') required String startTimestamp,
    @JsonKey(name: 'end_timestamp') String? endTimestamp,
    @JsonKey(name: 'created_at') required String createdAt,
    @JsonKey(name: 'updated_at') required String updatedAt,
    @JsonKey(name: 'analysis_metadata') String? analysisMetadata,
  }) = _EnduranceRepBreakdownModel;

  factory EnduranceRepBreakdownModel.fromJson(Map<String, dynamic> json) =>
      _$EnduranceRepBreakdownModelFromJson(json);
}

/// Extension for entity conversions
extension EnduranceRepBreakdownModelX on EnduranceRepBreakdownModel {
  /// Convert model to domain entity
  EnduranceRepBreakdownEntity toEntity() {
    return EnduranceRepBreakdownEntity(
      id: id,
      userId: userId,
      enduranceSessionId: enduranceSessionId,
      repSequenceNumber: repSequenceNumber,
      hand: _stringToHandSelection(hand),
      setNumber: setNumber,
      repInSetNumber: repInSetNumber,
      startSampleIndex: startSampleIndex,
      endSampleIndex: endSampleIndex,
      sampleCount: sampleCount,
      endingType: _stringToRepEndingType(endingType),
      repDurationMs: repDurationMs,
      workTimeMs: workTimeMs,
      maxForce: maxForce,
      avgForce: avgForce,
      forceStdDev: forceStdDev,
      timeInZone: timeInZone,
      eventCount: eventCount,
      compressedTemporalData: _base64ToUint8List(compressedTemporalData),
      compressionRatio: compressionRatio,
      startTimestamp: DateTime.parse(startTimestamp),
      endTimestamp: endTimestamp != null ? DateTime.parse(endTimestamp!) : null,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
      analysisMetadata: analysisMetadata != null 
        ? _parseJsonMap(analysisMetadata!)
        : null,
    );
  }
}

/// Create model from domain entity
EnduranceRepBreakdownModel enduranceRepBreakdownModelFromEntity(EnduranceRepBreakdownEntity entity) {
  return EnduranceRepBreakdownModel(
    id: entity.id,
    userId: entity.userId,
    enduranceSessionId: entity.enduranceSessionId,
    repSequenceNumber: entity.repSequenceNumber,
    hand: _handSelectionToString(entity.hand),
    setNumber: entity.setNumber,
    repInSetNumber: entity.repInSetNumber,
    startSampleIndex: entity.startSampleIndex,
    endSampleIndex: entity.endSampleIndex,
    sampleCount: entity.sampleCount,
    endingType: _repEndingTypeToString(entity.endingType),
    repDurationMs: entity.repDurationMs,
    workTimeMs: entity.workTimeMs,
    maxForce: entity.maxForce,
    avgForce: entity.avgForce,
    forceStdDev: entity.forceStdDev,
    timeInZone: entity.timeInZone,
    eventCount: entity.eventCount,
    compressedTemporalData: _uint8ListToBase64(entity.compressedTemporalData),
    compressionRatio: entity.compressionRatio,
    startTimestamp: entity.startTimestamp.toIso8601String(),
    endTimestamp: entity.endTimestamp?.toIso8601String(),
    createdAt: entity.createdAt.toIso8601String(),
    updatedAt: entity.updatedAt.toIso8601String(),
    analysisMetadata: entity.analysisMetadata != null 
      ? _mapToJsonString(entity.analysisMetadata!)
      : null,
  );
}

// Helper functions for type conversions
HandSelection _stringToHandSelection(String hand) {
  switch (hand) {
    case 'left': return HandSelection.left;
    case 'right': return HandSelection.right;
    case 'none': return HandSelection.none;
    default: return HandSelection.none;
  }
}

String _handSelectionToString(HandSelection hand) {
  switch (hand) {
    case HandSelection.left: return 'left';
    case HandSelection.right: return 'right';
    case HandSelection.none: return 'none';
  }
}

RepEndingType _stringToRepEndingType(String endingType) {
  switch (endingType) {
    case 'success': return RepEndingType.success;
    case 'failed': return RepEndingType.failed;
    case 'skip': return RepEndingType.skip;
    case 'rest_skip': return RepEndingType.restSkip;
    case 'set_rest_skip': return RepEndingType.setRestSkip;
    case 'session_end_mid_rep': return RepEndingType.sessionEndMidRep;
    default: return RepEndingType.sessionEndMidRep;
  }
}

String _repEndingTypeToString(RepEndingType endingType) {
  switch (endingType) {
    case RepEndingType.success: return 'success';
    case RepEndingType.failed: return 'failed';
    case RepEndingType.skip: return 'skip';
    case RepEndingType.restSkip: return 'rest_skip';
    case RepEndingType.setRestSkip: return 'set_rest_skip';
    case RepEndingType.sessionEndMidRep: return 'session_end_mid_rep';
  }
}

Uint8List _base64ToUint8List(String base64String) {
  return base64Decode(base64String);
}

String _uint8ListToBase64(Uint8List data) {
  return base64Encode(data);
}

Map<String, dynamic>? _parseJsonMap(String jsonString) {
  try {
    return json.decode(jsonString) as Map<String, dynamic>;
  } catch (e) {
    return null;
  }
}

String? _mapToJsonString(Map<String, dynamic> map) {
  try {
    return json.encode(map);
  } catch (e) {
    return null;
  }
}