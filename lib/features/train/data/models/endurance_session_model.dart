import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:powersync/sqlite3_common.dart' as sqlite;
import '../../domain/entities/endurance_session_entity.dart';

part 'endurance_session_model.freezed.dart';
part 'endurance_session_model.g.dart';

@freezed
class EnduranceSessionModel with _$EnduranceSessionModel {
  const factory EnduranceSessionModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    
    // Session rating and notes (similar to max pull sessions)
    @JsonKey(name: 'session_rating') String? sessionRating,
    String? notes,
    
    // Session-level essential fields (cannot be computed)
    @JsonKey(name: 'session_duration_seconds') required int sessionDurationSeconds,
    @JsonKey(name: 'total_work_time_seconds') required int totalWorkTimeSeconds,
    
    // Training effort totals (force-time integral per hand)
    @JsonKey(name: 'left_effort_total') required double leftEffortTotal,
    @JsonKey(name: 'right_effort_total') required double rightEffortTotal,
    
    // Per-rep JSON data (detailed performance data separated by hand)
    @JsonKey(name: 'per_rep_json') required Map<String, dynamic> perRepJson,
    
    // Snapshots for historical preservation (original data at session time)
    @JsonKey(name: 'endurance_profile_snapshot') required Map<String, dynamic> enduranceProfileSnapshot,
    @JsonKey(name: 'device_snapshot') required Map<String, dynamic> deviceSnapshot,
    @JsonKey(name: 'user_profile_snapshot') required Map<String, dynamic> userProfileSnapshot,
    @JsonKey(name: 'max_pull_snapshot') required Map<String, dynamic> maxPullSnapshot,
    
    // Temporal data blob (compressed 60Hz force data for entire session)
    @JsonKey(name: 'temporal_data_blob', includeFromJson: false, includeToJson: false) Uint8List? temporalDataBlob,
    
    // Timestamps
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _EnduranceSessionModel;

  factory EnduranceSessionModel.fromJson(Map<String, dynamic> json) =>
      _$EnduranceSessionModelFromJson(json);
}

extension EnduranceSessionModelX on EnduranceSessionModel {
  EnduranceSessionEntity toEntity() => EnduranceSessionEntity(
    id: id,
    userId: userId,
    sessionRating: sessionRating,
    notes: notes,
    sessionDurationSeconds: sessionDurationSeconds,
    totalWorkTimeSeconds: totalWorkTimeSeconds,
    leftEffortTotal: leftEffortTotal,
    rightEffortTotal: rightEffortTotal,
    perRepJson: perRepJson,
    enduranceProfileSnapshot: enduranceProfileSnapshot,
    deviceSnapshot: deviceSnapshot,
    userProfileSnapshot: userProfileSnapshot,
    maxPullSnapshot: maxPullSnapshot,
    temporalDataBlob: temporalDataBlob,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  static EnduranceSessionModel fromEntity(EnduranceSessionEntity entity) =>
      EnduranceSessionModel(
        id: entity.id,
        userId: entity.userId,
        sessionRating: entity.sessionRating,
        notes: entity.notes,
        sessionDurationSeconds: entity.sessionDurationSeconds,
        totalWorkTimeSeconds: entity.totalWorkTimeSeconds,
        leftEffortTotal: entity.leftEffortTotal,
        rightEffortTotal: entity.rightEffortTotal,
        perRepJson: entity.perRepJson,
        enduranceProfileSnapshot: entity.enduranceProfileSnapshot,
        deviceSnapshot: entity.deviceSnapshot,
        userProfileSnapshot: entity.userProfileSnapshot,
        maxPullSnapshot: entity.maxPullSnapshot,
        temporalDataBlob: entity.temporalDataBlob,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );

  static EnduranceSessionModel fromRow(sqlite.Row row) {
    // Helper function to safely get values from row
    T? safeGet<T>(String key) {
      try {
        return row[key] as T?;
      } catch (e) {
        throw Exception(
            'Missing or invalid column "$key" in endurance_sessions row. Available columns: ${row.keys.toList()}');
      }
    }

    // Helper function to safely parse JSON
    Map<String, dynamic> parseJsonSafe(String? jsonString, String fieldName) {
      if (jsonString == null || jsonString.isEmpty) {
        return {};
      }
      try {
        var decoded = json.decode(jsonString);
        
        // Handle double-encoded JSON (JSON string containing JSON string)
        if (decoded is String) {
          decoded = json.decode(decoded);
        }
        
        if (decoded is Map<String, dynamic>) {
          return decoded;
        } else {
          throw Exception('$fieldName is not a valid JSON object: ${decoded.runtimeType}');
        }
      } catch (e) {
        // For effort calculation purposes, JSON parsing errors shouldn't block the entire session
        // Return empty map to allow other fields to be used
        return {};
      }
    }

    return EnduranceSessionModel(
      id: safeGet<String>('id') ?? '',
      userId: safeGet<String>('user_id') ?? '',
      sessionRating: safeGet<String>('session_rating'),
      notes: safeGet<String>('notes'),
      sessionDurationSeconds: safeGet<num>('session_duration_seconds')?.toInt() ?? 0,
      totalWorkTimeSeconds: safeGet<num>('total_work_time_seconds')?.toInt() ?? 0,
      leftEffortTotal: safeGet<num>('left_effort_total')?.toDouble() ?? 0.0,
      rightEffortTotal: safeGet<num>('right_effort_total')?.toDouble() ?? 0.0,
      
      // Parse JSON fields safely
      perRepJson: parseJsonSafe(safeGet<String>('per_rep_json'), 'per_rep_json'),
      enduranceProfileSnapshot: parseJsonSafe(safeGet<String>('endurance_profile_snapshot'), 'endurance_profile_snapshot'),
      deviceSnapshot: parseJsonSafe(safeGet<String>('device_snapshot'), 'device_snapshot'),
      userProfileSnapshot: parseJsonSafe(safeGet<String>('user_profile_snapshot'), 'user_profile_snapshot'),
      maxPullSnapshot: parseJsonSafe(safeGet<String>('max_pull_snapshot'), 'max_pull_snapshot'),
      
      // Handle temporal data blob
      temporalDataBlob: _decodeTemporalDataBlob(safeGet<String>('temporal_data_blob')),
      
      // Parse timestamps
      createdAt: DateTime.parse(
          safeGet<String>('created_at') ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(
          safeGet<String>('updated_at') ?? DateTime.now().toIso8601String()),
    );
  }

  /// Convert model to map for database insertion/update
  Map<String, dynamic> toDatabaseMap() {
    final map = <String, dynamic>{
      'id': id,
      'user_id': userId,
      'session_duration_seconds': sessionDurationSeconds,
      'total_work_time_seconds': totalWorkTimeSeconds,
      'left_effort_total': leftEffortTotal,
      'right_effort_total': rightEffortTotal,
      'per_rep_json': () {
        final encoded = json.encode(perRepJson);
        debugPrint('🔍 [EnduranceModel] per_rep_json length: ${encoded.length} chars');
        if (encoded.length > 1000) {
          debugPrint('📏 [EnduranceModel] Large JSON detected - first 100 chars: ${encoded.substring(0, 100)}');
        }
        return encoded;
      }(),
      'endurance_profile_snapshot': json.encode(enduranceProfileSnapshot),
      'device_snapshot': json.encode(deviceSnapshot),
      'user_profile_snapshot': json.encode(userProfileSnapshot),
      'max_pull_snapshot': json.encode(maxPullSnapshot),
      'temporal_data_blob': temporalDataBlob != null ? base64Encode(temporalDataBlob!) : null,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
    
    // Add session_rating and notes only if they are not null
    // This allows the save to work even if the database columns don't exist yet
    if (sessionRating != null) {
      map['session_rating'] = sessionRating;
      debugPrint('🔍 [EnduranceModel] Adding session_rating to database map: "$sessionRating"');
    } else {
      debugPrint('⚠️ [EnduranceModel] sessionRating is null, not adding to database map');
    }
    if (notes != null) {
      map['notes'] = notes;
      debugPrint('🔍 [EnduranceModel] Adding notes to database map: "$notes"');
    } else {
      debugPrint('⚠️ [EnduranceModel] notes is null, not adding to database map');
    }
    
    debugPrint('🔍 [EnduranceModel] Final database map keys: ${map.keys.toList()}');
    
    return map;
  }

  /// Decode base64 encoded temporal data blob
  static Uint8List? _decodeTemporalDataBlob(String? base64Data) {
    if (base64Data == null || base64Data.isEmpty) {
      return null;
    }
    try {
      return base64Decode(base64Data);
    } catch (e) {
      return null;
    }
  }
}