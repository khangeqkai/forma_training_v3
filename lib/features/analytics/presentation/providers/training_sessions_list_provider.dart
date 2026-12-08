import '../../../../core/utils/stored_time.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../../powersync.dart';
import 'dart:convert';
import 'dart:developer' as developer;

part 'training_sessions_list_provider.g.dart';

/// Simple list item for training sessions (not full analytics)
class TrainingSessionListItem {
  final String id;
  final DateTime completedAt;
  final String profileName;
  final String sessionRating;
  final double actualDurationSeconds;
  final bool allRepsCompleted;
  final int completedReps;
  final int totalReps;
  final String? notes;
  final String? deviceName;
  final double? deviceSize;
  final String? deviceColorHex;

  TrainingSessionListItem({
    required this.id,
    required this.completedAt,
    required this.profileName,
    required this.sessionRating,
    required this.actualDurationSeconds,
    required this.allRepsCompleted,
    required this.completedReps,
    required this.totalReps,
    this.notes,
    this.deviceName,
    this.deviceSize,
    this.deviceColorHex,
  });
}

/// Provider to fetch training sessions for list display
@riverpod
Future<List<TrainingSessionListItem>> trainingSessionsList(Ref ref) async {
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return [];
  }

  try {

    final results = await db.getAll(
      '''
      SELECT id, training_profile_snapshot, session_rating,
             actual_duration_seconds, all_reps_completed,
             completion_map, completed_at, notes, device_snapshot
      FROM training_session
      WHERE user_id = ?
      ORDER BY completed_at DESC
      LIMIT 50
      ''',
      [user.id],
    );

    return results.map((row) {
      final profileSnapshotRaw = row['training_profile_snapshot'];

      // Handle double-escaped JSON strings
      dynamic profileJson = profileSnapshotRaw;
      if (profileJson is String) {
        profileJson = jsonDecode(profileJson);
        // If still a string, decode again (double-escaped)
        if (profileJson is String) {
          profileJson = jsonDecode(profileJson);
        }
      }

      final profileName = profileJson['n'] as String;

      // Parse device_snapshot for device info
      // Format: [device_id, device_name, device_size, device_color_hex]
      String? deviceName;
      double? deviceSize;
      String? deviceColorHex;

      final deviceSnapshotRaw = row['device_snapshot'];
      developer.log('Device snapshot raw: $deviceSnapshotRaw (type: ${deviceSnapshotRaw.runtimeType})');

      if (deviceSnapshotRaw != null) {
        try {
          dynamic deviceSnapshot = deviceSnapshotRaw;

          // Handle multiple levels of escaping (same as profile snapshot)
          if (deviceSnapshot is String) {
            deviceSnapshot = jsonDecode(deviceSnapshot);
            developer.log('Device snapshot after first decode: $deviceSnapshot (type: ${deviceSnapshot.runtimeType})');

            // If still a string, decode again (double-escaped)
            if (deviceSnapshot is String) {
              deviceSnapshot = jsonDecode(deviceSnapshot);
              developer.log('Device snapshot after second decode: $deviceSnapshot (type: ${deviceSnapshot.runtimeType})');
            }
          }

          developer.log('Device snapshot final type: ${deviceSnapshot.runtimeType}, is List: ${deviceSnapshot is List}');

          if (deviceSnapshot is List && deviceSnapshot.length >= 4) {
            deviceName = deviceSnapshot[1] as String?;
            deviceSize = (deviceSnapshot[2] as num?)?.toDouble();
            deviceColorHex = deviceSnapshot[3] as String?;
            developer.log('Parsed device: name=$deviceName, size=$deviceSize, color=$deviceColorHex');
          }
        } catch (e) {
          developer.log('ERROR parsing device snapshot: $e');
        }
      }

      // Parse completion_map to count completed and total reps
      // Format: [[[hand, status, duration], ...], ...]
      final completionMapRaw = row['completion_map'];
      final completionMapJson = completionMapRaw is String
          ? jsonDecode(completionMapRaw) as List
          : completionMapRaw as List;

      int completedReps = 0;
      int totalReps = 0;

      for (var set in completionMapJson) {
        if (set is! List) continue;

        for (var rep in set) {
          if (rep is! List || rep.length < 2) continue;

          // Check if this is a work rep (not rest)
          // Format: [hand/rest_marker, status, duration]
          // hand: 0=left, 1=right, 2=rest period
          final handOrRest = rep[0];

          // Only count work reps (hand 0 or 1), skip rest periods (2)
          if (handOrRest == 2 || (handOrRest is num && handOrRest.toInt() == 2)) {
            continue;
          }

          // This is a work rep, count it
          totalReps++;

          final status = rep[1];
          if (status == 1 || (status is num && status.toInt() == 1)) {
            completedReps++;
          }
        }
      }

      return TrainingSessionListItem(
        id: row['id'] as String,
        completedAt: StoredTime.parseWallClock(row['completed_at'] as String),
        profileName: profileName,
        sessionRating: row['session_rating'] as String,
        actualDurationSeconds: (row['actual_duration_seconds'] as num).toDouble(),
        allRepsCompleted: (row['all_reps_completed'] as int) == 1,
        completedReps: completedReps,
        totalReps: totalReps,
        notes: row['notes'] as String?,
        deviceName: deviceName,
        deviceSize: deviceSize,
        deviceColorHex: deviceColorHex,
      );
    }).toList();
  } catch (e, stackTrace) {
    developer.log('ERROR in trainingSessionsList: $e');
    developer.log('Stack trace: $stackTrace');
    rethrow;
  }
}
