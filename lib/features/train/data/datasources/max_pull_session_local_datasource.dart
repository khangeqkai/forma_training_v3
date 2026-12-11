import '../../../../core/utils/stored_time.dart';
import 'dart:typed_data';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/temporal_blob_storage_service.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../../domain/entities/max_pull_test_entity.dart';
import '../models/max_pull_session_model.dart';

/// Every column but the force samples. Lists (Home, Analytics, targets) only
/// need the max values, and decoding every test's samples made them slower
/// with every test saved. A session's samples are read by id
/// ([MaxPullSessionLocalDataSource.getMaxPullSession]), as its detail page
/// and export do.
const String _summaryColumns = '''
  id, user_id, session_rating, device_id, device_name, device_size_mm,
  device_color_hex, notes, current_weight, bouldering_scale, bouldering_grade,
  sport_climbing_scale, sport_climbing_grade, max_pull_left, max_pull_right,
  workload_left, workload_right, created_at, updated_at''';

abstract class MaxPullSessionLocalDataSource {
  Future<MaxPullSessionModel> createMaxPullSession(MaxPullSessionModel session);
  Future<MaxPullSessionModel?> getMaxPullSession(String sessionId);
  Future<List<MaxPullSessionModel>> getMaxPullSessions(String userId);
  Future<List<MaxPullSessionModel>> getRecentMaxPullSessions(
      String userId, int limit);
  Future<List<MaxPullSessionModel>> getPaginatedMaxPullSessions(
      String userId, int limit, int offset);
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  );
  Future<MaxPullSessionModel> updateMaxPullSession(MaxPullSessionModel session);
  Future<void> deleteMaxPullSession(String sessionId);

  // Device-specific filtering methods for structured training target calculations
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDevice(
      String userId, String deviceId);

  /// The device's tests without force recordings, newest first, re-emitted
  /// whenever a test is saved, edited or deleted.
  Stream<List<MaxPullTestEntity>> watchMaxPullTestsByDevice(
      String userId, String deviceId);
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDeviceAndDateRange(
    String userId,
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  );

  // Comprehensive filtering method
  Future<List<MaxPullSessionModel>> getFilteredMaxPullSessions(
    String userId, {
    int limit = 20,
    int offset = 0,
    DateTime? startDate,
    DateTime? endDate,
    String? sessionRating,
    String? deviceId,
  });
}

class MaxPullSessionLocalDataSourceImpl
    implements MaxPullSessionLocalDataSource {
  @override
  Future<MaxPullSessionModel> createMaxPullSession(
      MaxPullSessionModel session) async {
    try {
      final results = await db.execute('''
        INSERT INTO $maxPullSessionsTable(
          id, user_id, session_rating, device_id, device_name, device_size_mm, device_color_hex,
          notes, current_weight, bouldering_scale, bouldering_grade, sport_climbing_scale, sport_climbing_grade,
          max_pull_left, max_pull_right, workload_left, workload_right, temporal_data_blob,
          created_at, updated_at
        ) VALUES(uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime(), datetime())
        RETURNING *
      ''', [
        session.userId,
        session.sessionRating,
        session.deviceId,
        session.deviceName,
        session.deviceSizeMm != null
            ? double.parse(session.deviceSizeMm!.toStringAsFixed(1))
            : null,
        session.deviceColorHex,
        session.notes,
        session.currentWeight != null
            ? double.parse(session.currentWeight!.toStringAsFixed(1))
            : null,
        session.boulderingScale,
        session.boulderingGrade,
        session.sportClimbingScale,
        session.sportClimbingGrade,
        double.parse(session.maxPullLeft.toStringAsFixed(1)),
        double.parse(session.maxPullRight.toStringAsFixed(1)),
        double.parse(session.workloadLeft.toStringAsFixed(1)),
        double.parse(session.workloadRight.toStringAsFixed(1)),
        await _encodeTemporalDataBlob(session.temporalDataBlob),
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure('Failed to create max pull session',
            'create_max_pull_session_failed');
      }

      final createdSession = MaxPullSessionModelX.fromRow(results.first);
      return createdSession;
    } on DatabaseFailure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Failed to create max pull session: $e',
          'create_max_pull_session_failed');
    }
  }

  @override
  Future<MaxPullSessionModel?> getMaxPullSession(String sessionId) async {
    try {
      final results = await db.execute(
          'SELECT * FROM $maxPullSessionsTable WHERE id = ?', [sessionId]);

      if (results.isEmpty) {
        return null;
      }

      final result = results.first;
      final session = MaxPullSessionModelX.fromRow(result);
      return session;
    } catch (e) {
      throw const DatabaseFailure(
          'Failed to get max pull session', 'get_max_pull_session_failed');
    }
  }

  @override
  Future<List<MaxPullSessionModel>> getMaxPullSessions(String userId) async {
    try {
      final results = await db.execute(
          'SELECT $_summaryColumns FROM $maxPullSessionsTable WHERE user_id = ? ORDER BY datetime(created_at) DESC, id DESC',
          [userId]);

      return results
          .map((row) => MaxPullSessionModelX.fromRow(row, withSamples: false))
          .toList();
    } catch (e) {
      throw const DatabaseFailure(
          'Failed to get max pull sessions', 'get_max_pull_sessions_failed');
    }
  }

  @override
  Future<List<MaxPullSessionModel>> getRecentMaxPullSessions(
      String userId, int limit) async {
    try {
      final results = await db.execute(
          'SELECT $_summaryColumns FROM $maxPullSessionsTable WHERE user_id = ? ORDER BY datetime(created_at) DESC, id DESC LIMIT ?',
          [userId, limit]);

      return results
          .map((row) => MaxPullSessionModelX.fromRow(row, withSamples: false))
          .toList();
    } catch (e) {
      throw const DatabaseFailure('Failed to get recent max pull sessions',
          'get_recent_max_pull_sessions_failed');
    }
  }

  @override
  Future<List<MaxPullSessionModel>> getPaginatedMaxPullSessions(
      String userId, int limit, int offset) async {
    try {
      final results = await db.execute(
          'SELECT $_summaryColumns FROM $maxPullSessionsTable WHERE user_id = ? ORDER BY datetime(created_at) DESC, id DESC LIMIT ? OFFSET ?',
          [userId, limit, offset]);

      return results
          .map((row) => MaxPullSessionModelX.fromRow(row, withSamples: false))
          .toList();
    } catch (e) {
      throw const DatabaseFailure('Failed to get paginated max pull sessions',
          'get_paginated_max_pull_sessions_failed');
    }
  }

  @override
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final results = await db.execute('''
        SELECT $_summaryColumns FROM $maxPullSessionsTable 
        WHERE user_id = ? AND datetime(created_at) >= datetime(?) AND datetime(created_at) <= datetime(?) 
        ORDER BY datetime(created_at) DESC, id DESC
      ''', [
        userId,
        StoredTime.formatUtcInstant(startDate),
        StoredTime.formatUtcInstant(endDate)
      ]);

      return results
          .map((row) => MaxPullSessionModelX.fromRow(row, withSamples: false))
          .toList();
    } catch (e) {
      throw const DatabaseFailure(
          'Failed to get max pull sessions by date range',
          'get_max_pull_sessions_by_date_range_failed');
    }
  }

  @override
  Future<MaxPullSessionModel> updateMaxPullSession(
      MaxPullSessionModel session) async {
    try {
      final results = await db.execute('''
        UPDATE $maxPullSessionsTable 
        SET session_rating = ?, device_id = ?, notes = ?, current_weight = ?,
            bouldering_scale = ?, bouldering_grade = ?, sport_climbing_scale = ?, sport_climbing_grade = ?,
            max_pull_left = ?, max_pull_right = ?, workload_left = ?, workload_right = ?,
            updated_at = datetime()
        WHERE id = ?
        RETURNING *
      ''', [
        session.sessionRating,
        session.deviceId,
        session.notes,
        session.currentWeight != null
            ? double.parse(session.currentWeight!.toStringAsFixed(1))
            : null,
        session.boulderingScale,
        session.boulderingGrade,
        session.sportClimbingScale,
        session.sportClimbingGrade,
        double.parse(session.maxPullLeft.toStringAsFixed(1)),
        double.parse(session.maxPullRight.toStringAsFixed(1)),
        double.parse(session.workloadLeft.toStringAsFixed(1)),
        double.parse(session.workloadRight.toStringAsFixed(1)),
        session.id,
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure(
            'Failed to update max pull session - session not found',
            'update_max_pull_session_not_found');
      }

      final updatedSession = MaxPullSessionModelX.fromRow(results.first);
      return updatedSession;
    } catch (e) {
      throw const DatabaseFailure('Failed to update max pull session',
          'update_max_pull_session_failed');
    }
  }

  @override
  Future<void> deleteMaxPullSession(String sessionId) async {
    try {
      await db.execute(
          'DELETE FROM $maxPullSessionsTable WHERE id = ?', [sessionId]);
    } catch (e) {
      throw const DatabaseFailure('Failed to delete max pull session',
          'delete_max_pull_session_failed');
    }
  }

  @override
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDevice(
      String userId, String deviceId) async {
    try {
      final results = await db.getAll('''
        SELECT $_summaryColumns FROM $maxPullSessionsTable 
        WHERE user_id = ? AND device_id = ? 
        ORDER BY datetime(created_at) DESC, id DESC
      ''', [userId, deviceId]);

      return results
          .map((row) => MaxPullSessionModelX.fromRow(row, withSamples: false))
          .toList();
    } catch (e) {
      throw const DatabaseFailure('Failed to get max pull sessions by device',
          'get_max_pull_sessions_by_device_failed');
    }
  }

  @override
  Stream<List<MaxPullTestEntity>> watchMaxPullTestsByDevice(
      String userId, String deviceId) {
    return db.watch('''
      SELECT id, created_at, device_id, max_pull_left, max_pull_right,
             current_weight, notes
      FROM $maxPullSessionsTable
      WHERE user_id = ? AND device_id = ?
      ORDER BY datetime(created_at) DESC, id DESC
    ''', parameters: [userId, deviceId]).map((rows) => rows
        .map((row) => MaxPullTestEntity(
              id: row['id'] as String,
              createdAt:
                  StoredTime.parseUtcInstant(row['created_at'] as String),
              deviceId: row['device_id'] as String?,
              // An empty hand column is a hand that was not tested, which
              // the app records as 0 (see MaxPullSessionModelX.fromRow).
              leftKg: (row['max_pull_left'] as num?)?.toDouble() ?? 0,
              rightKg: (row['max_pull_right'] as num?)?.toDouble() ?? 0,
              bodyWeightKg: (row['current_weight'] as num?)?.toDouble(),
              notes: row['notes'] as String?,
            ))
        .toList());
  }

  @override
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDeviceAndDateRange(
      String userId,
      String deviceId,
      DateTime startDate,
      DateTime endDate) async {
    try {
      final results = await db.getAll('''
        SELECT $_summaryColumns FROM $maxPullSessionsTable 
        WHERE user_id = ? AND device_id = ? 
        AND datetime(created_at) >= datetime(?) AND datetime(created_at) <= datetime(?)
        ORDER BY datetime(created_at) DESC, id DESC
      ''', [
        userId,
        deviceId,
        StoredTime.formatUtcInstant(startDate),
        StoredTime.formatUtcInstant(endDate),
      ]);

      return results
          .map((row) => MaxPullSessionModelX.fromRow(row, withSamples: false))
          .toList();
    } catch (e) {
      throw const DatabaseFailure(
          'Failed to get max pull sessions by device and date range',
          'get_max_pull_sessions_by_device_and_date_range_failed');
    }
  }

  /// Encode temporal data blob using the complete storage pipeline
  ///
  /// Pipeline: RLE+Delta compressed data → Zstd compression → Base64 encoding → Database storage
  ///
  /// A failure throws, so the session is not saved without its force curve.
  Future<String?> _encodeTemporalDataBlob(Uint8List? temporalDataBlob) async {
    if (temporalDataBlob == null) return null;
    return TemporalBlobStorageService.prepareForStorage(temporalDataBlob);
  }

  @override
  Future<List<MaxPullSessionModel>> getFilteredMaxPullSessions(
    String userId, {
    int limit = 20,
    int offset = 0,
    DateTime? startDate,
    DateTime? endDate,
    String? sessionRating,
    String? deviceId,
  }) async {
    try {
      // Build the dynamic query with conditions
      var query = 'SELECT $_summaryColumns FROM $maxPullSessionsTable WHERE user_id = ?';
      final parameters = <dynamic>[userId];

      // Add date range filter
      if (startDate != null) {
        query += ' AND datetime(created_at) >= datetime(?)';
        parameters.add(StoredTime.formatUtcInstant(startDate));
      }
      // endDate is exclusive: the start of the day after the range
      if (endDate != null) {
        query += ' AND datetime(created_at) < datetime(?)';
        parameters.add(StoredTime.formatUtcInstant(endDate));
      }

      // Add session rating filter
      if (sessionRating != null) {
        query += ' AND session_rating = ?';
        parameters.add(sessionRating);
      }

      // Add device filter
      if (deviceId != null) {
        query += ' AND device_id = ?';
        parameters.add(deviceId);
      }

      // Add ordering, limit and offset
      query += ' ORDER BY datetime(created_at) DESC, id DESC LIMIT ? OFFSET ?';
      parameters.addAll([limit, offset]);

      final results = await db.execute(query, parameters);
      return results
          .map((row) => MaxPullSessionModelX.fromRow(row, withSamples: false))
          .toList();
    } catch (e) {
      throw const DatabaseFailure('Failed to get filtered max pull sessions',
          'get_filtered_max_pull_sessions_failed');
    }
  }
}
