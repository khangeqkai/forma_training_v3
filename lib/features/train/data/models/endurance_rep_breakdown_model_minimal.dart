import 'dart:convert';
import 'dart:typed_data';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/endurance_rep_breakdown_entity_minimal.dart';
import '../../../device/domain/entities/training_session_entity.dart';

part 'endurance_rep_breakdown_model_minimal.freezed.dart';
part 'endurance_rep_breakdown_model_minimal.g.dart';

/// Minimal data model for endurance rep breakdown database operations
/// Matches the simplified database schema with only essential columns
@freezed
class EnduranceRepBreakdownModelMinimal with _$EnduranceRepBreakdownModelMinimal {
  const factory EnduranceRepBreakdownModelMinimal({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'endurance_session_id') required String enduranceSessionId,
    required String hand,
    @JsonKey(name: 'set_number') required int setNumber,
    @JsonKey(name: 'rep_in_set_number') required int repInSetNumber,
    @JsonKey(name: 'compressed_temporal_data') required String compressedTemporalData,
    @JsonKey(name: 'created_at') required String createdAt,
    @JsonKey(name: 'updated_at') required String updatedAt,
  }) = _EnduranceRepBreakdownModelMinimal;

  factory EnduranceRepBreakdownModelMinimal.fromJson(Map<String, dynamic> json) =>
      _$EnduranceRepBreakdownModelMinimalFromJson(json);
}

/// Extension for entity conversions
extension EnduranceRepBreakdownModelMinimalX on EnduranceRepBreakdownModelMinimal {
  /// Convert model to domain entity
  EnduranceRepBreakdownEntityMinimal toEntity() {
    return EnduranceRepBreakdownEntityMinimal(
      id: id,
      userId: userId,
      enduranceSessionId: enduranceSessionId,
      hand: _stringToHandSelection(hand),
      setNumber: setNumber,
      repInSetNumber: repInSetNumber,
      compressedTemporalData: _base64ToUint8List(compressedTemporalData),
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
    );
  }
}

/// Create model from domain entity
EnduranceRepBreakdownModelMinimal enduranceRepBreakdownModelMinimalFromEntity(EnduranceRepBreakdownEntityMinimal entity) {
  return EnduranceRepBreakdownModelMinimal(
    id: entity.id,
    userId: entity.userId,
    enduranceSessionId: entity.enduranceSessionId,
    hand: _handSelectionToString(entity.hand),
    setNumber: entity.setNumber,
    repInSetNumber: entity.repInSetNumber,
    compressedTemporalData: _uint8ListToBase64(entity.compressedTemporalData),
    createdAt: entity.createdAt.toIso8601String(),
    updatedAt: entity.updatedAt.toIso8601String(),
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

Uint8List _base64ToUint8List(String base64String) {
  return base64Decode(base64String);
}

String _uint8ListToBase64(Uint8List data) {
  return base64Encode(data);
}