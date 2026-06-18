import 'dart:convert';
import '../entities/training_profile_entity.dart';
import '../entities/repetition_entity.dart';

/// Service for building and analyzing completion_map data
///
/// New completion_map format: [[[hand,outcome,time],[2,duration]], [[hand,outcome,time],[2,duration]], ...]
///
/// Work rep: [hand_type, outcome, time_above_lower_bound]
/// - hand_type: 0=left, 1=right
/// - outcome: 0=failed_low_force, 1=success, 2=skipped/abandoned
/// - time_above_lower_bound: seconds above target (e.g., 3.1)
///
/// Rest rep: [2, actual_duration]
/// - 2: fixed marker for rest period
/// - actual_duration: seconds user actually rested (e.g., 1.5)
///
/// Example: [[[0,1,3.1],[2,1.5]],[[1,0,0.8],[2,3.0]],[[0,1,3.0],[2,0.0]]]
class TrainingCompletionService {
  /// Creates completion_map JSON from breakdown records
  ///
  /// [profile] - Training profile with set/rep structure
  /// [breakdownRecords] - Breakdown records including BOTH work and rest reps (with rep_type field)
  ///
  /// Returns JSON string: "[[[0,1,3.1],[2,1.5]],[[1,0,0.8],[2,3.0]]]"
  ///
  /// Format:
  /// - Work rep: [hand_type, outcome, time_above_lower_bound]
  /// - Rest rep: [2, actual_duration]
  static String createCompletionMap({
    required TrainingProfileEntity profile,
    required List<Map<String, dynamic>> breakdownRecords,
  }) {
    final List<List<List<dynamic>>> completionMap = [];

    // Create a map for quick lookup of breakdown records by set_index and rep_index
    final Map<String, Map<String, dynamic>> breakdownMap = {};
    for (final record in breakdownRecords) {
      final setIndex = record['set_index'] as int;
      final repIndex = record['rep_index'] as int;
      final key = '${setIndex}_$repIndex';
      breakdownMap[key] = record;
    }

    // Iterate through profile structure and build completion map
    for (int profileSetIndex = 0; profileSetIndex < profile.sets.length; profileSetIndex++) {
      final set = profile.sets[profileSetIndex];
      final List<List<dynamic>> setCompletionMap = [];

      // Convert 0-based profileSetIndex to 1-based set_index (as stored in breakdown)
      final setIndex = profileSetIndex + 1;

      for (int profileRepIndex = 0; profileRepIndex < set.repetitions.length; profileRepIndex++) {
        final rep = set.repetitions[profileRepIndex];

        // Convert 0-based profileRepIndex to 1-based rep_index (as stored in breakdown)
        final repIndex = profileRepIndex + 1;
        final key = '${setIndex}_$repIndex';

        if (rep.type == RepetitionType.rest) {
          // Rest rep: [2, actual_duration]
          if (breakdownMap.containsKey(key)) {
            final record = breakdownMap[key]!;
            final actualDuration = (record['actual_duration_seconds'] as num).toDouble();
            setCompletionMap.add([2, actualDuration]);
          } else {
            // No rest record - mark as skipped (0 seconds)
            setCompletionMap.add([2, 0.0]);
          }
        } else {
          // Work rep: [hand_type, outcome, time_above_lower_bound]
          if (breakdownMap.containsKey(key)) {
            final record = breakdownMap[key]!;

            // Get hand type from rep.type (0=left, 1=right)
            final handType = rep.type == RepetitionType.left ? 0 : 1;

            // Map outcome string to number: 0=failed, 1=success, 2=skipped
            final outcomeStr = record['rep_outcome'] as String;
            int outcome;
            if (outcomeStr == 'success') {
              outcome = 1;
            } else if (outcomeStr == 'skipped' || outcomeStr == 'abandoned') {
              outcome = 2;
            } else {  // 'failed_low_force'
              outcome = 0;
            }

            // Get time above lower bound
            final timeAboveTarget = (record['time_above_target_seconds'] as num).toDouble();

            setCompletionMap.add([handType, outcome, timeAboveTarget]);
          } else {
            // No breakdown record - rep not attempted, mark as skipped
            final handType = rep.type == RepetitionType.left ? 0 : 1;
            setCompletionMap.add([handType, 2, 0.0]);  // skipped, 0 seconds
          }
        }
      }

      completionMap.add(setCompletionMap);
    }

    return jsonEncode(completionMap);
  }

  /// Parses completion_map JSON string into nested list
  ///
  /// Returns: List<List<List<dynamic>>> where:
  /// - First level: sets
  /// - Second level: reps within set
  /// - Third level: rep data [hand_type, outcome, time] or [2, duration]
  static List<List<List<dynamic>>> parseCompletionMap(String completionMapJson) {
    final decoded = jsonDecode(completionMapJson) as List;
    return decoded.map((set) {
      return (set as List).map((rep) => (rep as List).cast<dynamic>()).toList();
    }).toList();
  }

  /// Helper: Checks if a rep entry is a rest period
  static bool _isRestRep(List<dynamic> repData) {
    return repData.length == 2 && repData[0] == 2;
  }

  /// Helper: Checks if a work rep succeeded (outcome == 1)
  static bool _isWorkRepSuccess(List<dynamic> repData) {
    return repData.length == 3 && repData[1] == 1;
  }

  /// Helper: Checks if a work rep failed (outcome == 0)
  static bool _isWorkRepFailed(List<dynamic> repData) {
    return repData.length == 3 && repData[1] == 0;
  }

  /// Calculates number of completed sets (all work reps in set = success)
  ///
  /// A set is "completed" if ALL work reps have outcome = 1 (success)
  /// Rest periods don't affect set completion status
  static int calculateCompletedSets({
    required String completionMapJson,
    required TrainingProfileEntity profile,
  }) {
    final completionMap = parseCompletionMap(completionMapJson);
    int completedSets = 0;

    for (int setIndex = 0; setIndex < completionMap.length; setIndex++) {
      final setCompletion = completionMap[setIndex];

      bool allWorkRepsSucceeded = true;
      for (final repData in setCompletion) {
        // Skip rest reps
        if (_isRestRep(repData)) continue;

        // Check if work rep succeeded
        if (!_isWorkRepSuccess(repData)) {
          allWorkRepsSucceeded = false;
          break;
        }
      }

      if (allWorkRepsSucceeded) {
        completedSets++;
      }
    }

    return completedSets;
  }

  /// Calculates rest compliance percentage (0.0 to 1.0)
  ///
  /// Returns ratio of completed rest periods to total rest periods
  /// A rest is "completed" if actual_duration >= planned_duration
  static double calculateRestCompliance({
    required String completionMapJson,
    required TrainingProfileEntity profile,
  }) {
    final completionMap = parseCompletionMap(completionMapJson);
    int totalRestPeriods = 0;
    int completedRestPeriods = 0;

    for (int setIndex = 0; setIndex < completionMap.length; setIndex++) {
      final setCompletion = completionMap[setIndex];
      final profileSet = profile.sets[setIndex];

      int repIndex = 0;
      for (final repData in setCompletion) {
        if (_isRestRep(repData)) {
          totalRestPeriods++;
          final actualDuration = repData[1] as num;
          final plannedDuration = profileSet.repetitions[repIndex].durationSeconds;

          // Allow 1 second tolerance
          if (actualDuration >= (plannedDuration - 1)) {
            completedRestPeriods++;
          }
        }
        repIndex++;
      }
    }

    return totalRestPeriods > 0 ? completedRestPeriods / totalRestPeriods : 1.0;
  }

  /// Finds index of first set with any work rep failure
  ///
  /// Returns set index (0-based) or -1 if no failures
  static int findFirstFailedSet({
    required String completionMapJson,
    required TrainingProfileEntity profile,
  }) {
    final completionMap = parseCompletionMap(completionMapJson);

    for (int setIndex = 0; setIndex < completionMap.length; setIndex++) {
      final setCompletion = completionMap[setIndex];

      for (final repData in setCompletion) {
        // Check for work rep failure
        if (_isWorkRepFailed(repData) || (repData.length == 3 && repData[1] == 2)) {  // failed or skipped
          return setIndex;
        }
      }
    }

    return -1; // No failures
  }

  /// Gets completion data for a specific rep
  ///
  /// Returns the rep data array [hand_type, outcome, time] or [2, duration], or null if not found
  static List<dynamic>? getRepCompletion({
    required String completionMapJson,
    required int setIndex,
    required int repIndex,
  }) {
    final completionMap = parseCompletionMap(completionMapJson);

    if (setIndex >= 0 && setIndex < completionMap.length) {
      final setCompletion = completionMap[setIndex];
      if (repIndex >= 0 && repIndex < setCompletion.length) {
        return setCompletion[repIndex];
      }
    }

    return null;
  }

  /// Checks if a specific set is fully completed (all work reps = success)
  static bool isSetCompleted({
    required String completionMapJson,
    required TrainingProfileEntity profile,
    required int setIndex,
  }) {
    final completionMap = parseCompletionMap(completionMapJson);

    if (setIndex < 0 || setIndex >= completionMap.length) {
      return false;
    }

    final setCompletion = completionMap[setIndex];

    for (final repData in setCompletion) {
      // Skip rest reps
      if (_isRestRep(repData)) continue;

      // Check if work rep failed or was skipped
      if (!_isWorkRepSuccess(repData)) {
        return false;
      }
    }

    return true;
  }

  /// Counts total completed work reps (outcome = 1, success)
  ///
  /// This replaces the old completed_reps column
  static int calculateCompletedReps({
    required String completionMapJson,
    required TrainingProfileEntity profile,
  }) {
    final completionMap = parseCompletionMap(completionMapJson);
    int completedCount = 0;

    for (final setCompletion in completionMap) {
      for (final repData in setCompletion) {
        if (_isWorkRepSuccess(repData)) {
          completedCount++;
        }
      }
    }

    return completedCount;
  }

  /// Counts total failed work reps (outcome = 0, failed_low_force)
  static int countFailedReps({
    required String completionMapJson,
    required TrainingProfileEntity profile,
  }) {
    final completionMap = parseCompletionMap(completionMapJson);
    int failedCount = 0;

    for (final setCompletion in completionMap) {
      for (final repData in setCompletion) {
        if (_isWorkRepFailed(repData)) {
          failedCount++;
        }
      }
    }

    return failedCount;
  }

  /// Counts total skipped work reps (outcome = 2, skipped/abandoned)
  static int countSkippedReps({
    required String completionMapJson,
    required TrainingProfileEntity profile,
  }) {
    final completionMap = parseCompletionMap(completionMapJson);
    int skippedCount = 0;

    for (final setCompletion in completionMap) {
      for (final repData in setCompletion) {
        // Work rep with outcome = 2 (skipped)
        if (repData.length == 3 && repData[1] == 2) {
          skippedCount++;
        }
      }
    }

    return skippedCount;
  }

  /// Counts total skipped rest periods (duration = 0)
  static int countSkippedRests({
    required String completionMapJson,
    required TrainingProfileEntity profile,
  }) {
    final completionMap = parseCompletionMap(completionMapJson);
    int skippedCount = 0;

    for (final setCompletion in completionMap) {
      for (final repData in setCompletion) {
        // Rest rep with 0 duration
        if (_isRestRep(repData) && (repData[1] as num) == 0) {
          skippedCount++;
        }
      }
    }

    return skippedCount;
  }

  /// Gets average time above target for all successful work reps
  static double getAverageTimeAboveTarget({
    required String completionMapJson,
    required TrainingProfileEntity profile,
  }) {
    final completionMap = parseCompletionMap(completionMapJson);
    double totalTime = 0;
    int successCount = 0;

    for (final setCompletion in completionMap) {
      for (final repData in setCompletion) {
        if (_isWorkRepSuccess(repData)) {
          totalTime += (repData[2] as num).toDouble();
          successCount++;
        }
      }
    }

    return successCount > 0 ? totalTime / successCount : 0.0;
  }
}
