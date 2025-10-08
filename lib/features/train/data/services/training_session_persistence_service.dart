import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

/// Service for persisting active training session metadata
/// Uses SharedPreferences to track in-progress sessions for recovery
class TrainingSessionPersistence {
  static const String _sessionTempIdKey = 'active_training_session_temp_id';
  static const String _profileIdKey = 'active_training_profile_id';
  static const String _startTimeKey = 'active_training_start_time';

  /// Save active session metadata
  /// Call this when starting a new training session
  Future<void> saveActiveSession({
    required String sessionTempId,
    required String profileId,
    required DateTime startTime,
  }) async {
    debugPrint('💾 [TrainingSessionPersistence] Saving active session: tempId=$sessionTempId, profileId=$profileId');

    final prefs = await SharedPreferences.getInstance();

    await Future.wait([
      prefs.setString(_sessionTempIdKey, sessionTempId),
      prefs.setString(_profileIdKey, profileId),
      prefs.setString(_startTimeKey, startTime.toIso8601String()),
    ]);

    debugPrint('✅ [TrainingSessionPersistence] Active session saved successfully');
  }

  /// Get active session metadata if exists
  /// Returns null if no active session
  Future<Map<String, dynamic>?> getActiveSession() async {
    final prefs = await SharedPreferences.getInstance();

    final sessionTempId = prefs.getString(_sessionTempIdKey);
    final profileId = prefs.getString(_profileIdKey);
    final startTimeStr = prefs.getString(_startTimeKey);

    if (sessionTempId == null || profileId == null || startTimeStr == null) {
      debugPrint('📭 [TrainingSessionPersistence] No active session found');
      return null;
    }

    final startTime = DateTime.parse(startTimeStr);

    debugPrint('📬 [TrainingSessionPersistence] Active session found: tempId=$sessionTempId, profileId=$profileId');

    return {
      'sessionTempId': sessionTempId,
      'profileId': profileId,
      'startTime': startTime,
    };
  }

  /// Clear active session metadata
  /// Call this after session is saved or discarded
  Future<void> clearActiveSession() async {
    debugPrint('🧹 [TrainingSessionPersistence] Clearing active session');

    final prefs = await SharedPreferences.getInstance();

    await Future.wait([
      prefs.remove(_sessionTempIdKey),
      prefs.remove(_profileIdKey),
      prefs.remove(_startTimeKey),
    ]);

    debugPrint('✅ [TrainingSessionPersistence] Active session cleared');
  }

  /// Check if there is an active session
  Future<bool> hasActiveSession() async {
    final session = await getActiveSession();
    return session != null;
  }
}
