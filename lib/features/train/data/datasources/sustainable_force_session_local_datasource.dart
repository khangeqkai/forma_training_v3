import 'package:flutter/foundation.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/temporal_blob_storage_service.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../models/sustainable_force_session_model.dart';

abstract class SustainableForceSessionLocalDataSource {
  Future<SustainableForceSessionModel> createSustainableForceSession(SustainableForceSessionModel session);
  Future<SustainableForceSessionModel> createSustainableForceSessionWithId(SustainableForceSessionModel session);
  Future<SustainableForceSessionModel?> getSustainableForceSession(String sessionId);
  Future<List<SustainableForceSessionModel>> getSustainableForceSessions(String userId);
  Future<List<SustainableForceSessionModel>> getRecentSustainableForceSessions(String userId, int limit);
  Future<List<SustainableForceSessionModel>> getSustainableForceSessionsPaginated(String userId, {int? limit, int? offset});
  Future<List<SustainableForceSessionModel>> getSustainableForceSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  );
  Future<SustainableForceSessionModel> updateSustainableForceSession(SustainableForceSessionModel session);
  Future<void> deleteSustainableForceSession(String sessionId);
  Stream<List<SustainableForceSessionModel>> watchSustainableForceSessions(String userId);

  // Device-specific filtering methods for structured training target calculations
  Future<List<SustainableForceSessionModel>> getSustainableForceSessionsByDevice(String userId, String deviceId);
  Future<List<SustainableForceSessionModel>> getSustainableForceSessionsByDeviceAndDateRange(
    String userId,
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  );

  // Comprehensive filtering method
  Future<List<SustainableForceSessionModel>> getFilteredSustainableForceSessions(
    String userId, {
    int limit = 20,
    int offset = 0,
    DateTime? startDate,
    DateTime? endDate,
    String? sessionRating,
    String? deviceId,
  });
}

class SustainableForceSessionLocalDataSourceImpl implements SustainableForceSessionLocalDataSource {
  @override
  Future<SustainableForceSessionModel> createSustainableForceSession(SustainableForceSessionModel session) async {
    try {
      final encodedBlob = await _encodeTemporalDataBlob(session.temporalDataBlob);

      final results = await db.execute('''
        INSERT INTO $sustainableSessionsTable(
          id, user_id, session_rating, device_id, device_name, device_size_mm, device_color_hex,
          notes, current_weight, bouldering_scale, bouldering_grade, sport_climbing_scale, sport_climbing_grade,
          max_pull_left, max_pull_right, workload_left, workload_right, temporal_data_blob,
          created_at, updated_at
        ) VALUES(uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        RETURNING *
      ''', [
        session.userId,
        session.sessionRating,
        session.deviceId,
        session.deviceName,
        session.deviceSizeMm,
        session.deviceColorHex,
        session.notes,
        session.currentWeight,
        session.boulderingScale,
        session.boulderingGrade,
        session.sportClimbingScale,
        session.sportClimbingGrade,
        session.maxPullLeft,
        session.maxPullRight,
        session.workloadLeft,
        session.workloadRight,
        encodedBlob,
        DateTime.now().toIso8601String(),
        DateTime.now().toIso8601String(),
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure(
          'Failed to create sustainable force session',
          'create_sustainable_force_session_failed',
        );
      }

      final createdSession = SustainableForceSessionModelX.fromRow(results.first);
      return createdSession;
    } catch (e) {

      if (e is Failure) rethrow;
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'create_sustainable_force_session_error',
      );
    }
  }

  @override
  Future<SustainableForceSessionModel> createSustainableForceSessionWithId(SustainableForceSessionModel session) async {
    try {
      final encodedBlob = await _encodeTemporalDataBlob(session.temporalDataBlob);

      final results = await db.execute('''
        INSERT INTO $sustainableSessionsTable(
          id, user_id, session_rating, device_id, device_name, device_size_mm, device_color_hex,
          notes, current_weight, bouldering_scale, bouldering_grade, sport_climbing_scale, sport_climbing_grade,
          max_pull_left, max_pull_right, workload_left, workload_right, temporal_data_blob,
          created_at, updated_at
        ) VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        RETURNING *
      ''', [
        session.id,
        session.userId,
        session.sessionRating,
        session.deviceId,
        session.deviceName,
        session.deviceSizeMm,
        session.deviceColorHex,
        session.notes,
        session.currentWeight,
        session.boulderingScale,
        session.boulderingGrade,
        session.sportClimbingScale,
        session.sportClimbingGrade,
        session.maxPullLeft,
        session.maxPullRight,
        session.workloadLeft,
        session.workloadRight,
        encodedBlob,
        session.createdAt.toIso8601String(),
        session.updatedAt.toIso8601String(),
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure(
          'Failed to create sustainable force session with ID',
          'create_sustainable_force_session_with_id_failed',
        );
      }

      final createdSession = SustainableForceSessionModelX.fromRow(results.first);
      return createdSession;
    } catch (e) {

      if (e is Failure) rethrow;
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'create_sustainable_force_session_with_id_error',
      );
    }
  }

  @override
  Future<SustainableForceSessionModel?> getSustainableForceSession(String sessionId) async {
    try {
      final results = await db.execute('''
        SELECT * FROM $sustainableSessionsTable WHERE id = ?
      ''', [sessionId]);

      if (results.isNotEmpty) {
        final row = results.first;
        return SustainableForceSessionModelX.fromRow(row);
      }
      return null;
    } catch (e) {
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'get_sustainable_force_session_error',
      );
    }
  }

  @override
  Future<List<SustainableForceSessionModel>> getSustainableForceSessions(String userId) async {
    try {
      final results = await db.execute('''
        SELECT * FROM $sustainableSessionsTable
        WHERE user_id = ?
        ORDER BY created_at DESC
      ''', [userId]);

      return results.map((row) => SustainableForceSessionModelX.fromRow(row)).toList();
    } catch (e) {
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'get_sustainable_force_sessions_error',
      );
    }
  }

  @override
  Future<List<SustainableForceSessionModel>> getRecentSustainableForceSessions(String userId, int limit) async {
    try {
      final results = await db.execute('''
        SELECT * FROM $sustainableSessionsTable
        WHERE user_id = ?
        ORDER BY created_at DESC
        LIMIT ?
      ''', [userId, limit]);

      return results.map((row) => SustainableForceSessionModelX.fromRow(row)).toList();
    } catch (e) {
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'get_recent_sustainable_force_sessions_error',
      );
    }
  }

  @override
  Future<List<SustainableForceSessionModel>> getSustainableForceSessionsPaginated(
    String userId, {
    int? limit,
    int? offset,
  }) async {
    try {
      final results = await db.execute('''
        SELECT * FROM $sustainableSessionsTable
        WHERE user_id = ?
        ORDER BY created_at DESC
        ${limit != null ? 'LIMIT $limit' : ''}
        ${offset != null ? 'OFFSET $offset' : ''}
      ''', [userId]);

      return results.map((row) => SustainableForceSessionModelX.fromRow(row)).toList();
    } catch (e) {
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'get_sustainable_force_sessions_paginated_error',
      );
    }
  }

  @override
  Future<List<SustainableForceSessionModel>> getSustainableForceSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final results = await db.execute('''
        SELECT * FROM $sustainableSessionsTable
        WHERE user_id = ? AND created_at >= ? AND created_at <= ?
        ORDER BY created_at DESC
      ''', [userId, startDate.toIso8601String(), endDate.toIso8601String()]);

      return results.map((row) => SustainableForceSessionModelX.fromRow(row)).toList();
    } catch (e) {
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'get_sustainable_force_sessions_by_date_range_error',
      );
    }
  }

  @override
  Future<SustainableForceSessionModel> updateSustainableForceSession(SustainableForceSessionModel session) async {
    try {
      await db.execute('''
        UPDATE $sustainableSessionsTable SET
          session_rating = ?, device_id = ?, device_name = ?, device_size_mm = ?,
          device_color_hex = ?, notes = ?, current_weight = ?, bouldering_scale = ?,
          bouldering_grade = ?, sport_climbing_scale = ?, sport_climbing_grade = ?,
          max_pull_left = ?, max_pull_right = ?, workload_left = ?, workload_right = ?,
          temporal_data_blob = ?, updated_at = ?
        WHERE id = ?
      ''', [
        session.sessionRating,
        session.deviceId,
        session.deviceName,
        session.deviceSizeMm,
        session.deviceColorHex,
        session.notes,
        session.currentWeight,
        session.boulderingScale,
        session.boulderingGrade,
        session.sportClimbingScale,
        session.sportClimbingGrade,
        session.maxPullLeft,
        session.maxPullRight,
        session.workloadLeft,
        session.workloadRight,
        await _encodeTemporalDataBlob(session.temporalDataBlob),
        session.updatedAt.toIso8601String(),
        session.id,
      ]);

      return session;
    } catch (e) {
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'update_sustainable_force_session_error',
      );
    }
  }

  @override
  Future<void> deleteSustainableForceSession(String sessionId) async {
    try {
      await db.execute('''
        DELETE FROM $sustainableSessionsTable WHERE id = ?
      ''', [sessionId]);
    } catch (e) {
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'delete_sustainable_force_session_error',
      );
    }
  }

  @override
  Stream<List<SustainableForceSessionModel>> watchSustainableForceSessions(String userId) {
    return db.watch('''
      SELECT * FROM $sustainableSessionsTable
      WHERE user_id = ?
      ORDER BY created_at DESC
    ''', parameters: [userId]).map((results) =>
      results.map((row) => SustainableForceSessionModelX.fromRow(row)).toList()
    );
  }

  @override
  Future<List<SustainableForceSessionModel>> getSustainableForceSessionsByDevice(String userId, String deviceId) async {
    try {
      final results = await db.execute('''
        SELECT * FROM $sustainableSessionsTable
        WHERE user_id = ? AND device_id = ?
        ORDER BY created_at DESC
      ''', [userId, deviceId]);

      return results.map((row) => SustainableForceSessionModelX.fromRow(row)).toList();
    } catch (e) {
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'get_sustainable_force_sessions_by_device_error',
      );
    }
  }

  @override
  Future<List<SustainableForceSessionModel>> getSustainableForceSessionsByDeviceAndDateRange(
    String userId,
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final results = await db.execute('''
        SELECT * FROM $sustainableSessionsTable
        WHERE user_id = ? AND device_id = ? AND created_at >= ? AND created_at <= ?
        ORDER BY created_at DESC
      ''', [userId, deviceId, startDate.toIso8601String(), endDate.toIso8601String()]);

      return results.map((row) => SustainableForceSessionModelX.fromRow(row)).toList();
    } catch (e) {
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'get_sustainable_force_sessions_by_device_and_date_range_error',
      );
    }
  }

  @override
  Future<List<SustainableForceSessionModel>> getFilteredSustainableForceSessions(
    String userId, {
    int limit = 20,
    int offset = 0,
    DateTime? startDate,
    DateTime? endDate,
    String? sessionRating,
    String? deviceId,
  }) async {
    try {
      String query = 'SELECT * FROM $sustainableSessionsTable WHERE user_id = ?';
      List<dynamic> parameters = [userId];

      if (startDate != null) {
        query += ' AND created_at >= ?';
        parameters.add(startDate.toIso8601String());
      }

      if (endDate != null) {
        query += ' AND created_at <= ?';
        parameters.add(endDate.toIso8601String());
      }

      if (sessionRating != null) {
        query += ' AND session_rating = ?';
        parameters.add(sessionRating);
      }

      if (deviceId != null) {
        query += ' AND device_id = ?';
        parameters.add(deviceId);
      }

      query += ' ORDER BY created_at DESC LIMIT ? OFFSET ?';
      parameters.addAll([limit, offset]);

      final results = await db.execute(query, parameters);
      return results.map((row) => SustainableForceSessionModelX.fromRow(row)).toList();
    } catch (e) {
      throw DatabaseFailure(
        'Database error: ${e.toString()}',
        'get_filtered_sustainable_force_sessions_error',
      );
    }
  }

  /// Encode temporal data blob to base64
  Future<String?> _encodeTemporalDataBlob(Uint8List? data) async {
    if (data == null) return null;
    return TemporalBlobStorageService.prepareForStorage(data);
  }
}