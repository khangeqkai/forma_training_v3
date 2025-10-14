import 'package:freezed_annotation/freezed_annotation.dart';

part 'training_session_analytics_entity.freezed.dart';

/// Entity for training session analytics display
/// Maps data from training_session table
@freezed
class TrainingSessionAnalyticsEntity with _$TrainingSessionAnalyticsEntity {
  const TrainingSessionAnalyticsEntity._();

  const factory TrainingSessionAnalyticsEntity({
    required String id,
    required String userId,
    required TrainingProfileSnapshot trainingProfileSnapshot,
    required String sessionRating,
    DeviceSnapshot? deviceSnapshot,
    String? notes,
    ClimbingMetricsSnapshot? climbingMetricsSnapshot,
    required List<List<int>> completionMap,
    required double actualDurationSeconds,
    required bool allRepsCompleted,
    required DateTime startedAt,
    required DateTime completedAt,
    required DateTime createdAt,
  }) = _TrainingSessionAnalyticsEntity;

  /// Calculate total completed reps from completion map
  int get completedRepsCount {
    return completionMap.fold<int>(
      0,
      (sum, set) => sum + set.where((rep) => rep == 1).length,
    );
  }

  /// Calculate total reps from completion map
  int get totalRepsCount {
    return completionMap.fold<int>(
      0,
      (sum, set) => sum + set.length,
    );
  }

  /// Calculate completion percentage
  double get completionPercentage {
    if (totalRepsCount == 0) return 0.0;
    return (completedRepsCount / totalRepsCount) * 100;
  }

  /// Get formatted duration (e.g., "45:30")
  String get formattedDuration {
    final minutes = actualDurationSeconds ~/ 60;
    final seconds = (actualDurationSeconds % 60).round();
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Get number of completed sets
  int get completedSetsCount {
    return completionMap.where((set) => set.every((rep) => rep == 1)).length;
  }

  /// Get total number of sets
  int get totalSetsCount {
    return completionMap.length;
  }
}

/// Compact training profile snapshot from JSON
@freezed
class TrainingProfileSnapshot with _$TrainingProfileSnapshot {
  const factory TrainingProfileSnapshot({
    required String name, // 'n' in JSON
    required String deviceId, // 'd' in JSON
    required String targetPowerMode, // 'm' in JSON
    required List<SetSnapshot> sets, // 's' in JSON
  }) = _TrainingProfileSnapshot;

  factory TrainingProfileSnapshot.fromCompactJson(Map<String, dynamic> json) {
    return TrainingProfileSnapshot(
      name: json['n'] as String,
      deviceId: json['d'] as String,
      targetPowerMode: json['m'] as String,
      sets: (json['s'] as List)
          .map((s) => SetSnapshot.fromCompactJson(s as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Compact set snapshot
@freezed
class SetSnapshot with _$SetSnapshot {
  const factory SetSnapshot({
    required String id,
    String? name,
    required List<RepSnapshot> repetitions,
    required int orderIndex,
  }) = _SetSnapshot;

  factory SetSnapshot.fromCompactJson(Map<String, dynamic> json) {
    return SetSnapshot(
      id: json['id'] as String,
      name: json['name'] as String?,
      repetitions: (json['r'] as List)
          .map((r) => RepSnapshot.fromCompactJson(r as Map<String, dynamic>))
          .toList(),
      orderIndex: json['o'] as int,
    );
  }
}

/// Compact repetition snapshot
@freezed
class RepSnapshot with _$RepSnapshot {
  const factory RepSnapshot({
    required String id,
    required String type, // 'left', 'right', 'rest'
    required int durationSeconds,
    double? targetLoad, // null for rest
  }) = _RepSnapshot;

  factory RepSnapshot.fromCompactJson(Map<String, dynamic> json) {
    return RepSnapshot(
      id: json['id'] as String,
      type: json['t'] as String,
      durationSeconds: json['d'] as int,
      targetLoad: json['l'] as double?,
    );
  }
}

/// Device snapshot from JSON array: [device_id, name, size_mm, color_hex]
@freezed
class DeviceSnapshot with _$DeviceSnapshot {
  const factory DeviceSnapshot({
    required String deviceId,
    required String name,
    required double sizeMm,
    required String colorHex,
  }) = _DeviceSnapshot;

  factory DeviceSnapshot.fromJsonArray(List<dynamic> array) {
    return DeviceSnapshot(
      deviceId: array[0] as String,
      name: array[1] as String,
      sizeMm: array[2] as double,
      colorHex: array[3] as String,
    );
  }
}

/// Climbing metrics snapshot from JSON array:
/// [weight_kg, bouldering_scale, bouldering_grade, sport_climbing_scale, sport_climbing_grade]
@freezed
class ClimbingMetricsSnapshot with _$ClimbingMetricsSnapshot {
  const factory ClimbingMetricsSnapshot({
    required double weightKg,
    String? boulderingScale,
    String? boulderingGrade,
    String? sportClimbingScale,
    String? sportClimbingGrade,
  }) = _ClimbingMetricsSnapshot;

  factory ClimbingMetricsSnapshot.fromJsonArray(List<dynamic> array) {
    return ClimbingMetricsSnapshot(
      weightKg: array[0] as double,
      boulderingScale: array.length > 1 ? array[1] as String? : null,
      boulderingGrade: array.length > 2 ? array[2] as String? : null,
      sportClimbingScale: array.length > 3 ? array[3] as String? : null,
      sportClimbingGrade: array.length > 4 ? array[4] as String? : null,
    );
  }
}
