import 'dart:convert';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../domain/entities/training_profile_entity.dart';

/// Service for creating compact array-based snapshots for training sessions
///
/// Array format (instead of JSON objects) reduces storage by ~40-50%:
/// - device_snapshot: [device_id, name, size_mm, color_hex]
/// - climbing_metrics_snapshot: [weight_kg, bouldering_scale, bouldering_grade, sport_scale, sport_grade]
/// - training_profile_snapshot: {n, d, m, s} (abbreviated keys)
class TrainingSnapshotService {
  /// Create device snapshot array
  /// Format: [device_id, name, size_mm, color_hex]
  /// Example: ["uuid-123", "Due True Edge", 20.0, "#FF4CAF50"]
  static String createDeviceSnapshot(TrainingDeviceEntity device) {
    return jsonEncode([
      device.id,
      device.nickname,
      device.sizeMm,
      device.colorHex,
    ]);
  }

  /// Create climbing metrics snapshot array
  /// Format: [weight_kg, bouldering_scale, bouldering_grade, sport_scale, sport_grade]
  /// Example: [76.0, "V-scale", "V6", "Ewbank (AUS/NZ)", "16"]
  /// Null values allowed for optional fields
  static String? createClimbingMetricsSnapshot({
    double? weightKg,
    String? boulderingScale,
    String? boulderingGrade,
    String? sportClimbingScale,
    String? sportClimbingGrade,
  }) {
    // Return null if no metrics provided
    if (weightKg == null &&
        boulderingScale == null &&
        sportClimbingScale == null) {
      return null;
    }

    return jsonEncode([
      weightKg != null ? double.parse(weightKg.toStringAsFixed(1)) : null,
      boulderingScale,
      boulderingGrade,
      sportClimbingScale,
      sportClimbingGrade,
    ]);
  }

  /// Create compact training profile snapshot with abbreviated keys
  /// Format: {n: name, d: device_id, m: mode, s: sets}
  /// This reduces ~30% storage compared to full key names
  static String createTrainingProfileSnapshot(TrainingProfileEntity profile) {
    final setsJson = profile.sets.map((set) {
      return {
        'i': set.id,
        'n': set.name,
        'r': set.repetitions.map((rep) {
          return {
            'i': rep.id,
            't': rep.type.name,
            'd': rep.durationSeconds,
            'l': rep.targetLoad,
          };
        }).toList(),
        'o': set.orderIndex,
      };
    }).toList();

    return jsonEncode({
      'i': profile.id,
      'n': profile.name,
      'd': profile.deviceId,
      'm': profile.targetPowerMode.name,
      's': setsJson,
    });
  }

  /// Parse device snapshot array back to map
  /// Returns: {device_id, name, size_mm, color_hex}
  static Map<String, dynamic>? parseDeviceSnapshot(String? snapshotJson) {
    if (snapshotJson == null) return null;

    try {
      final array = jsonDecode(snapshotJson) as List<dynamic>;
      if (array.length != 4) return null;

      return {
        'device_id': array[0] as String,
        'name': array[1] as String,
        'size_mm': array[2] as double,
        'color_hex': array[3] as String,
      };
    } catch (e) {
      return null;
    }
  }

  /// Parse climbing metrics snapshot array back to map
  /// Returns: {weight_kg, bouldering_scale, bouldering_grade, sport_climbing_scale, sport_climbing_grade}
  static Map<String, dynamic>? parseClimbingMetricsSnapshot(
      String? snapshotJson) {
    if (snapshotJson == null) return null;

    try {
      final array = jsonDecode(snapshotJson) as List<dynamic>;
      if (array.length != 5) return null;

      return {
        'weight_kg': array[0] as double?,
        'bouldering_scale': array[1] as String?,
        'bouldering_grade': array[2] as String?,
        'sport_climbing_scale': array[3] as String?,
        'sport_climbing_grade': array[4] as String?,
      };
    } catch (e) {
      return null;
    }
  }

  /// Parse compact training profile snapshot
  /// Handles abbreviated keys: {n, d, m, s}
  static Map<String, dynamic>? parseTrainingProfileSnapshot(
      String? snapshotJson) {
    if (snapshotJson == null) return null;

    try {
      final compact = jsonDecode(snapshotJson) as Map<String, dynamic>;

      // Convert abbreviated keys to full names for entity construction
      final sets = (compact['s'] as List<dynamic>).map((setJson) {
        final repetitions = (setJson['r'] as List<dynamic>).map((repJson) {
          return {
            'id': repJson['i'],
            'type': repJson['t'],
            'durationSeconds': repJson['d'],
            'targetLoad': repJson['l'],
          };
        }).toList();

        return {
          'id': setJson['i'],
          'name': setJson['n'],
          'repetitions': repetitions,
          'orderIndex': setJson['o'],
        };
      }).toList();

      return {
        'id': compact['i'],
        'name': compact['n'],
        'device_id': compact['d'],
        'target_power_mode': compact['m'],
        'sets': sets,
      };
    } catch (e) {
      return null;
    }
  }
}
