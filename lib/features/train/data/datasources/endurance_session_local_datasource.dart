import 'dart:convert';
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
      // Convert temporal data blob to base64 string for storage
      final temporalDataBase64 = session.temporalDataBlob != null 
          ? base64Encode(session.temporalDataBlob!) 
          : null;
      
      final results = await db.execute('''
        INSERT INTO $enduranceSessionsTable(
          id, user_id, session_duration_seconds, total_work_time_seconds, 
          left_effort_total, right_effort_total, per_rep_json,
          endurance_profile_snapshot, device_snapshot, user_profile_snapshot, 
          max_pull_snapshot, temporal_data_blob,
          created_at, updated_at
        ) VALUES(uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime(), datetime())
        RETURNING *
      ''', [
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
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure('Failed to create endurance session',
            'create_endurance_session_failed');
      }

      final createdSession = EnduranceSessionModelX.fromRow(results.first);
      return createdSession;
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
    throw const DatabaseFailure('EnduranceSession datasource not implemented yet', 'not_implemented');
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