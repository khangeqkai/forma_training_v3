import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../core/errors/failures.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../../domain/repositories/endurance_session_repository.dart';
import '../models/endurance_session_model.dart';

abstract class EnduranceSessionLocalDataSource {
  Future<EnduranceSessionModel> createEnduranceSession(EnduranceSessionModel session);
  Future<EnduranceSessionModel> createEnduranceSessionWithId(EnduranceSessionModel session);
  Future<EnduranceSessionModel?> getEnduranceSession(String sessionId);
  Future<List<EnduranceSessionModel>> getEnduranceSessions(String userId);
  Future<List<EnduranceSessionModel>> getRecentEnduranceSessions(String userId, {int limit = 10});
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  );
  Future<EnduranceSessionModel> updateEnduranceSession(EnduranceSessionModel session);
  Future<void> deleteEnduranceSession(String sessionId);
  Stream<List<EnduranceSessionModel>> watchEnduranceSessions(String userId);
  
  // Device-specific filtering methods
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDevice(String userId, String deviceId);
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDeviceAndDateRange(
    String userId,
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  );
  
  // Profile-specific filtering methods
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByProfile(String userId, String profileName);
  
  // Statistics methods
  Future<EnduranceSessionStats> getEnduranceSessionStats(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  });
}

class EnduranceSessionLocalDataSourceImpl implements EnduranceSessionLocalDataSource {
  @override
  Future<EnduranceSessionModel> createEnduranceSession(EnduranceSessionModel session) async {
    try {
      debugPrint('🔍 [EnduranceDataSource] Received session with session_rating: "${session.sessionRating}" and notes: "${session.notes}"');
      // Convert temporal data blob to base64 string for storage
      final temporalDataBase64 = session.temporalDataBlob != null 
          ? base64Encode(session.temporalDataBlob!) 
          : null;
          
      final parameters = [
        session.userId,
        session.sessionRating,
        session.notes,
        session.sessionDurationSeconds,
        session.totalWorkTimeSeconds,
        session.leftEffortTotal,
        session.rightEffortTotal,
        jsonEncode(session.perRepJson),
        jsonEncode(session.enduranceProfileSnapshot),
        jsonEncode(session.deviceSnapshot),
        jsonEncode(session.userProfileSnapshot),
        jsonEncode(session.maxPullSnapshot),
        temporalDataBase64,
      ];
      debugPrint('🔍 [EnduranceDataSource] Parameter count: ${parameters.length}');
      for (int i = 0; i < parameters.length; i++) {
        final param = parameters[i];
        debugPrint('🔍 [EnduranceDataSource] Param $i: ${param.runtimeType} = "${param.toString().length > 100 ? '${param.toString().substring(0, 100)}...' : param}"');
      }
      
      // Let's try without session_rating and notes first to see if it works
      final basicParameters = [
        session.userId,
        session.sessionDurationSeconds,
        session.totalWorkTimeSeconds,
        session.leftEffortTotal,
        session.rightEffortTotal,
        jsonEncode(session.perRepJson),
        jsonEncode(session.enduranceProfileSnapshot),
        jsonEncode(session.deviceSnapshot),
        jsonEncode(session.userProfileSnapshot),
        jsonEncode(session.maxPullSnapshot),
        temporalDataBase64,
      ];
      
      debugPrint('🔍 [EnduranceDataSource] Testing basic insert first with ${basicParameters.length} parameters');
      
      try {
        final results = await db.execute('''
          INSERT INTO $enduranceSessionsTable(
            id, user_id, session_duration_seconds, total_work_time_seconds, 
            left_effort_total, right_effort_total, per_rep_json,
            endurance_profile_snapshot, device_snapshot, user_profile_snapshot, 
            max_pull_snapshot, temporal_data_blob,
            created_at, updated_at
          ) VALUES(uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime(), datetime())
          RETURNING *
        ''', basicParameters);
        
        debugPrint('✅ [EnduranceDataSource] Basic insert succeeded, now adding session_rating and notes manually');
        
        // If basic insert worked, the issue is with our new fields
        // Let's try to update the row with the new fields
        final sessionId = results.first['id'] as String;
        await db.execute('''
          UPDATE $enduranceSessionsTable 
          SET session_rating = ?, notes = ?
          WHERE id = ?
        ''', [session.sessionRating, session.notes, sessionId]);
        
        debugPrint('✅ [EnduranceDataSource] Successfully updated session with rating and notes');
        
        // Return the updated session
        final updatedResults = await db.execute('''
          SELECT * FROM $enduranceSessionsTable WHERE id = ?
        ''', [sessionId]);
        
        if (updatedResults.isEmpty) {
          throw const DatabaseFailure('Failed to retrieve created endurance session',
              'create_endurance_session_failed');
        }

        final createdSession = EnduranceSessionModelX.fromRow(updatedResults.first);
        return createdSession;
        
      } catch (e) {
        debugPrint('❌ [EnduranceDataSource] Even basic insert failed: $e');
        rethrow;
      }
    } catch (e) {
      throw DatabaseFailure('Failed to create endurance session: $e',
          'create_endurance_session_failed');
    }
  }

  @override
  Future<EnduranceSessionModel> createEnduranceSessionWithId(EnduranceSessionModel session) async {
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
  }

  @override
  Future<EnduranceSessionModel?> getEnduranceSession(String sessionId) async {
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getEnduranceSessions(String userId) async {
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getRecentEnduranceSessions(String userId, {int limit = 10}) async {
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDateRange(
      String userId, DateTime startDate, DateTime endDate) async {
    try {
      final results = await db.execute('''
        SELECT * FROM $enduranceSessionsTable 
        WHERE user_id = ? AND created_at >= ? AND created_at <= ? 
        ORDER BY created_at DESC
      ''', [userId, startDate.toIso8601String(), endDate.toIso8601String()]);

      return results.map((row) => EnduranceSessionModelX.fromRow(row)).toList();
    } catch (e) {
      throw DatabaseFailure(
          'Failed to get endurance sessions by date range: ${e.toString()}',
          'get_endurance_sessions_by_date_range_failed');
    }
  }

  @override
  Future<EnduranceSessionModel> updateEnduranceSession(EnduranceSessionModel session) async {
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
  }

  @override
  Future<void> deleteEnduranceSession(String sessionId) async {
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
  }

  @override
  Stream<List<EnduranceSessionModel>> watchEnduranceSessions(String userId) {
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDevice(String userId, String deviceId) async {
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByDeviceAndDateRange(
      String userId, String deviceId, DateTime startDate, DateTime endDate) async {
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
  }

  @override
  Future<List<EnduranceSessionModel>> getEnduranceSessionsByProfile(String userId, String profileName) async {
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
  }

  @override
  Future<EnduranceSessionStats> getEnduranceSessionStats(
      String userId, {DateTime? startDate, DateTime? endDate}) async {
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
  }
}