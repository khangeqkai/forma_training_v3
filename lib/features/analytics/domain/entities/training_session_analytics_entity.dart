import 'dart:convert';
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

  factory TrainingProfileSnapshot.fromCompactJson(dynamic json) {
    // Handle if json is still a String (shouldn't be after double decode, but just in case)
    if (json is String) {
      json = jsonDecode(json);
    }

    final jsonMap = json as Map<String, dynamic>;

    print('📦 [TrainingProfileSnapshot] Parsing profile: ${jsonMap['n']}');
    print('📦 [TrainingProfileSnapshot] Sets count: ${(jsonMap['s'] as List).length}');

    return TrainingProfileSnapshot(
      name: jsonMap['n'] as String,
      deviceId: jsonMap['d'] as String,
      targetPowerMode: jsonMap['m'] as String,
      sets: (jsonMap['s'] as List)
          .map((s) {
            // Handle if set is still a String
            dynamic setData = s;
            if (setData is String) {
              print('  📦 Set is String, decoding...');
              setData = jsonDecode(setData);
            }

            if (setData == null) {
              print('  ❌ Set data is null!');
              throw Exception('Set data is null');
            }

            print('  📦 Set data type: ${setData.runtimeType}');
            print('  📦 Set data: $setData');

            return SetSnapshot.fromCompactJson(setData);
          })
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

  factory SetSnapshot.fromCompactJson(dynamic json) {
    print('    🎯 [SetSnapshot] Parsing set...');
    print('    🎯 [SetSnapshot] Input type: ${json.runtimeType}');
    print('    🎯 [SetSnapshot] Input: $json');

    // Handle if json is still a String
    if (json is String) {
      print('    🎯 [SetSnapshot] Is String, decoding...');
      json = jsonDecode(json);
    }

    if (json == null) {
      throw Exception('SetSnapshot json is null');
    }

    final jsonMap = json as Map<String, dynamic>;
    print('    🎯 [SetSnapshot] Keys: ${jsonMap.keys}');

    return SetSnapshot(
      id: jsonMap['i'] as String, // Use 'i' not 'id'
      name: jsonMap['n'] as String?,  // Use 'n' not 'name'
      repetitions: (jsonMap['r'] as List)
          .map((r) {
            // Handle if rep is still a String
            dynamic repData = r;
            if (repData is String) {
              repData = jsonDecode(repData);
            }
            return RepSnapshot.fromCompactJson(repData);
          })
          .toList(),
      orderIndex: jsonMap['o'] as int,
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

  factory RepSnapshot.fromCompactJson(dynamic json) {
    // Handle if json is still a String
    if (json is String) {
      json = jsonDecode(json);
    }

    final jsonMap = json as Map<String, dynamic>;

    return RepSnapshot(
      id: jsonMap['i'] as String,  // Use 'i' not 'id'
      type: jsonMap['t'] as String,
      durationSeconds: jsonMap['d'] as int,
      targetLoad: (jsonMap['l'] as num?)?.toDouble(), // Handle int or double
    );
  }
}

/// Device snapshot from JSON array
/// Format v1 (legacy): [device_id, name, size_mm, color_hex]
/// Format v2 (current): [device_id, name, size_mm, color_hex, max_left_kg, max_right_kg]
@freezed
class DeviceSnapshot with _$DeviceSnapshot {
  const factory DeviceSnapshot({
    required String deviceId,
    required String name,
    required double sizeMm,
    required String colorHex,
    double? maxLeftKg,   // Max pull left hand at time of training (v2+)
    double? maxRightKg,  // Max pull right hand at time of training (v2+)
  }) = _DeviceSnapshot;

  factory DeviceSnapshot.fromJsonArray(List<dynamic> array) {
    return DeviceSnapshot(
      deviceId: array[0] as String,
      name: array[1] as String,
      sizeMm: (array[2] as num).toDouble(),
      colorHex: array[3] as String,
      // Backward compatible: check array length before accessing max pull values
      maxLeftKg: array.length > 4 ? (array[4] as num?)?.toDouble() : null,
      maxRightKg: array.length > 5 ? (array[5] as num?)?.toDouble() : null,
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
