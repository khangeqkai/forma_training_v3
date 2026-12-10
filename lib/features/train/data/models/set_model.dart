import 'dart:convert';
import '../../domain/entities/set_entity.dart';
import '../../domain/entities/repetition_entity.dart';

class SetModel {
  /// Convert SetEntity to ultra-compact array format
  /// Format: [[type, load, duration], [type, duration], ...]
  /// - Work rep: [type, load, duration]  e.g., [0, 90, 10] = left, 90%, 10s
  /// - Rest rep: [type, duration]        e.g., [2, 60] = rest, 60s
  /// Type encoding: 0=left, 1=right, 2=rest
  static List<dynamic> toJson(SetEntity set) {
    return set.repetitions.map((rep) {
      final typeCode = _repTypeToInt(rep.type);

      // Rest reps: [type, duration] (no load)
      if (rep.type == RepetitionType.rest) {
        return [typeCode, rep.durationSeconds];
      }

      // Work reps: [type, load, duration]. A work rep with no target
      // can't be stored: 0 would read back as a real (zero) target.
      final targetLoad = rep.targetLoad;
      if (targetLoad == null) {
        throw ArgumentError(
            'A work rep in this workout has no target load. Set one before saving.');
      }
      return [
        typeCode,
        targetLoad.toInt(), // Convert to int to save space
        rep.durationSeconds,
      ];
    }).toList();
  }

  /// Convert ultra-compact array to SetEntity
  static SetEntity fromJson(List<dynamic> json, String setId, int setIndex) {
    final reps = json.asMap().entries.map((entry) {
      final item = entry.value as List<dynamic>;

      if (item.length < 2) {
        throw const FormatException('Invalid repetition array: must have at least 2 elements');
      }

      final type = _intToRepType(item[0] as int);

      // Rest rep: [type, duration]
      if (type == RepetitionType.rest) {
        return RepetitionEntity(
          id: '${setId}_rep_${entry.key}',
          type: type,
          targetLoad: null,
          durationSeconds: item[1] as int,
        );
      }

      // Work rep: [type, load, duration]
      return RepetitionEntity(
        id: '${setId}_rep_${entry.key}',
        type: type,
        targetLoad: (item[1] as num).toDouble(),
        durationSeconds: item[2] as int,
      );
    }).toList();

    return SetEntity(
      id: setId,
      name: null,  // No custom names
      repetitions: reps,
      orderIndex: setIndex,
    );
  }

  /// Convert list of sets to ultra-compact JSON string
  /// Final format: [[[0,90,10],[2,60],...], [[0,80,10],...], ...]
  static String setsToJsonString(List<SetEntity> sets) {
    return jsonEncode(sets.map((set) => toJson(set)).toList());
  }

  /// Convert JSON string to list of SetEntity.
  ///
  /// Throws [FormatException] when the stored sets can't be read: a workout
  /// shown with no sets would look valid and train nothing.
  static List<SetEntity> jsonStringToSets(String json) {
    try {
      final List<dynamic> decoded = jsonDecode(json);
      return decoded.asMap().entries.map((entry) {
        final setId = 'set_${entry.key}';
        return fromJson(entry.value as List<dynamic>, setId, entry.key);
      }).toList();
    } catch (e) {
      throw FormatException('Workout sets could not be read: $e');
    }
  }

  /// Convert RepetitionType to int code
  static int _repTypeToInt(RepetitionType type) {
    switch (type) {
      case RepetitionType.left:
        return 0;
      case RepetitionType.right:
        return 1;
      case RepetitionType.rest:
        return 2;
    }
  }

  /// Convert int code to RepetitionType
  static RepetitionType _intToRepType(int code) {
    switch (code) {
      case 0:
        return RepetitionType.left;
      case 1:
        return RepetitionType.right;
      case 2:
        return RepetitionType.rest;
      default:
        throw FormatException('Invalid repetition type code: $code');
    }
  }
}
