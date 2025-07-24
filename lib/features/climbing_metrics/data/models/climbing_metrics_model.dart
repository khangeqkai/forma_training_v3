import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:powersync/sqlite3_common.dart' as sqlite;
import '../../domain/entities/climbing_metrics_entity.dart';
import '../../../profile/domain/entities/user_profile_entity.dart';

part 'climbing_metrics_model.freezed.dart';
part 'climbing_metrics_model.g.dart';

@freezed
class ClimbingMetricsModel with _$ClimbingMetricsModel {
  const factory ClimbingMetricsModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String gender,
    @JsonKey(name: 'weight_kg') required double weightKg,
    @JsonKey(name: 'height_cm') required double heightCm,
    // Dual climbing grade fields
    @JsonKey(name: 'bouldering_scale') String? boulderingScale,
    @JsonKey(name: 'bouldering_grade') String? boulderingGrade,
    @JsonKey(name: 'sport_climbing_scale') String? sportClimbingScale,
    @JsonKey(name: 'sport_climbing_grade') String? sportClimbingGrade,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _ClimbingMetricsModel;

  factory ClimbingMetricsModel.fromJson(Map<String, dynamic> json) =>
      _$ClimbingMetricsModelFromJson(json);
}

extension ClimbingMetricsModelX on ClimbingMetricsModel {
  ClimbingMetricsEntity toEntity() => ClimbingMetricsEntity(
        id: id,
        userId: userId,
        gender: Gender.fromString(gender),
        weightKg: weightKg,
        heightCm: heightCm,
        // Dual climbing grade fields
        boulderingScale: boulderingScale,
        boulderingGrade: boulderingGrade,
        sportClimbingScale: sportClimbingScale,
        sportClimbingGrade: sportClimbingGrade,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  static ClimbingMetricsModel fromEntity(ClimbingMetricsEntity entity) =>
      ClimbingMetricsModel(
        id: entity.id,
        userId: entity.userId,
        gender: entity.gender.value,
        weightKg: entity.weightKg,
        heightCm: entity.heightCm,
        // Dual climbing grade fields
        boulderingScale: entity.boulderingScale,
        boulderingGrade: entity.boulderingGrade,
        sportClimbingScale: entity.sportClimbingScale,
        sportClimbingGrade: entity.sportClimbingGrade,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );

  static ClimbingMetricsModel fromRow(sqlite.Row row) {
    // Helper function to safely get values from row
    T? safeGet<T>(String key) {
      try {
        return row[key] as T?;
      } catch (e) {
        throw Exception(
            'Missing or invalid column "$key" in climbing_metrics row. Available columns: ${row.keys.toList()}');
      }
    }

    return ClimbingMetricsModel(
      id: safeGet<String>('id') ?? '',
      userId: safeGet<String>('user_id') ?? '',
      gender: safeGet<String>('gender') ?? '',
      weightKg: (safeGet<num>('weight_kg') ?? 70.0).toDouble(),
      heightCm: (safeGet<num>('height_cm') ?? 170.0).toDouble(),
      // Dual climbing grade fields
      boulderingScale: safeGet<String>('bouldering_scale'),
      boulderingGrade: safeGet<String>('bouldering_grade'),
      sportClimbingScale: safeGet<String>('sport_climbing_scale'),
      sportClimbingGrade: safeGet<String>('sport_climbing_grade'),
      createdAt: DateTime.parse(
          safeGet<String>('created_at') ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(
          safeGet<String>('updated_at') ?? DateTime.now().toIso8601String()),
    );
  }
}
