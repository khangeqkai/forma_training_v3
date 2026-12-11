import 'dart:convert';
import 'dart:typed_data';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:powersync/sqlite3_common.dart' as sqlite;
import '../../../../core/utils/stored_time.dart';
import '../../domain/entities/max_pull_session_entity.dart';

part 'max_pull_session_model.freezed.dart';
part 'max_pull_session_model.g.dart';

@freezed
class MaxPullSessionModel with _$MaxPullSessionModel {
  const factory MaxPullSessionModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'session_rating') required String sessionRating,
    @JsonKey(name: 'device_id') String? deviceId,
    // Device snapshot fields for historical preservation
    @JsonKey(name: 'device_name') String? deviceName,
    @JsonKey(name: 'device_size_mm') double? deviceSizeMm,
    @JsonKey(name: 'device_color_hex') String? deviceColorHex,
    String? notes,
    @JsonKey(name: 'current_weight') double? currentWeight,
    @JsonKey(name: 'bouldering_scale') String? boulderingScale,
    @JsonKey(name: 'bouldering_grade') String? boulderingGrade,
    @JsonKey(name: 'sport_climbing_scale') String? sportClimbingScale,
    @JsonKey(name: 'sport_climbing_grade') String? sportClimbingGrade,
    @JsonKey(name: 'max_pull_left') required double maxPullLeft,
    @JsonKey(name: 'max_pull_right') required double maxPullRight,
    @JsonKey(name: 'workload_left') required double workloadLeft,
    @JsonKey(name: 'workload_right') required double workloadRight,
    @JsonKey(name: 'temporal_data_blob', includeFromJson: false, includeToJson: false) Uint8List? temporalDataBlob,
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(false)
    bool temporalDataUnreadable,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _MaxPullSessionModel;

  factory MaxPullSessionModel.fromJson(Map<String, dynamic> json) =>
      _$MaxPullSessionModelFromJson(json);
}

extension MaxPullSessionModelX on MaxPullSessionModel {
  MaxPullSessionEntity toEntity() => MaxPullSessionEntity(
        id: id,
        userId: userId,
        sessionRating: sessionRating,
        deviceId: deviceId,
        deviceName: deviceName,
        deviceSizeMm: deviceSizeMm,
        deviceColorHex: deviceColorHex,
        notes: notes,
        currentWeight: currentWeight,
        boulderingScale: boulderingScale,
        boulderingGrade: boulderingGrade,
        sportClimbingScale: sportClimbingScale,
        sportClimbingGrade: sportClimbingGrade,
        maxPullLeft: maxPullLeft,
        maxPullRight: maxPullRight,
        workloadLeft: workloadLeft,
        workloadRight: workloadRight,
        temporalDataBlob: temporalDataBlob,
        temporalDataUnreadable: temporalDataUnreadable,
        // Rows from Supabase arrive as UTC; the app shows local time.
        createdAt: createdAt.toLocal(),
        updatedAt: updatedAt.toLocal(),
      );

  static MaxPullSessionModel fromEntity(MaxPullSessionEntity entity) =>
      MaxPullSessionModel(
        id: entity.id,
        userId: entity.userId,
        sessionRating: entity.sessionRating,
        deviceId: entity.deviceId,
        deviceName: entity.deviceName,
        deviceSizeMm: entity.deviceSizeMm != null 
            ? double.parse(entity.deviceSizeMm!.toStringAsFixed(1))
            : null,
        deviceColorHex: entity.deviceColorHex,
        notes: entity.notes,
        currentWeight: entity.currentWeight != null 
            ? double.parse(entity.currentWeight!.toStringAsFixed(1))
            : null,
        boulderingScale: entity.boulderingScale,
        boulderingGrade: entity.boulderingGrade,
        sportClimbingScale: entity.sportClimbingScale,
        sportClimbingGrade: entity.sportClimbingGrade,
        maxPullLeft: double.parse(entity.maxPullLeft.toStringAsFixed(1)),
        maxPullRight: double.parse(entity.maxPullRight.toStringAsFixed(1)),
        workloadLeft: double.parse(entity.workloadLeft.toStringAsFixed(1)),
        workloadRight: double.parse(entity.workloadRight.toStringAsFixed(1)),
        temporalDataBlob: entity.temporalDataBlob,
        temporalDataUnreadable: entity.temporalDataUnreadable,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );

  /// [withSamples] false reads a row selected without `temporal_data_blob`
  /// (the datasource's list queries): the session then carries no samples.
  static MaxPullSessionModel fromRow(sqlite.Row row, {bool withSamples = true}) {
    // Helper function to safely get values from row
    T? safeGet<T>(String key) {
      try {
        return row[key] as T?;
      } catch (e) {
        throw Exception(
            'Missing or invalid column "$key" in maxpull_sessions row. Available columns: ${row.keys.toList()}');
      }
    }

    // Timestamps are never substituted with "now": a missing one is an error.
    String requiredText(String key) {
      final value = safeGet<String>(key);
      if (value == null) {
        throw FormatException('Max pull session row has no "$key" value');
      }
      return value;
    }

    final storedBlob =
        withSamples ? safeGet<String>('temporal_data_blob') : null;
    final temporalDataBlob = _decodeTemporalDataBlob(storedBlob);

    return MaxPullSessionModel(
      id: safeGet<String>('id') ?? '',
      userId: safeGet<String>('user_id') ?? '',
      sessionRating: safeGet<String>('session_rating') ?? '',
      deviceId: safeGet<String>('device_id'),
      deviceName: safeGet<String>('device_name'),
      deviceSizeMm: safeGet<num>('device_size_mm')?.toDouble() != null 
          ? double.parse(safeGet<num>('device_size_mm')!.toDouble().toStringAsFixed(1))
          : null,
      deviceColorHex: safeGet<String>('device_color_hex'),
      notes: safeGet<String>('notes'),
      currentWeight: safeGet<num>('current_weight')?.toDouble() != null 
          ? double.parse(safeGet<num>('current_weight')!.toDouble().toStringAsFixed(1))
          : null,
      boulderingScale: safeGet<String>('bouldering_scale'),
      boulderingGrade: safeGet<String>('bouldering_grade'),
      sportClimbingScale: safeGet<String>('sport_climbing_scale'),
      sportClimbingGrade: safeGet<String>('sport_climbing_grade'),
      maxPullLeft: double.parse((safeGet<num>('max_pull_left') ?? 0.0).toDouble().toStringAsFixed(1)),
      maxPullRight: double.parse((safeGet<num>('max_pull_right') ?? 0.0).toDouble().toStringAsFixed(1)),
      workloadLeft: double.parse((safeGet<num>('workload_left') ?? 0.0).toDouble().toStringAsFixed(1)),
      workloadRight: double.parse((safeGet<num>('workload_right') ?? 0.0).toDouble().toStringAsFixed(1)),
      temporalDataBlob: temporalDataBlob,
      temporalDataUnreadable:
          storedBlob != null && storedBlob.isNotEmpty && temporalDataBlob == null,
      // Stored as UTC (see StoredTime); entities carry local time.
      createdAt: StoredTime.parseUtcInstant(requiredText('created_at')),
      updatedAt: StoredTime.parseUtcInstant(requiredText('updated_at')),
    );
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