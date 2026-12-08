import '../../../../core/utils/stored_time.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/failures.dart';
import '../models/max_pull_session_model.dart';

abstract class MaxPullSessionRemoteDataSource {
  Future<MaxPullSessionModel> createMaxPullSession(MaxPullSessionModel session);
  Future<MaxPullSessionModel> getMaxPullSession(String sessionId);
  Future<List<MaxPullSessionModel>> getMaxPullSessions(String userId);
  Future<List<MaxPullSessionModel>> getRecentMaxPullSessions(String userId, int limit);
  Future<List<MaxPullSessionModel>> getPaginatedMaxPullSessions(String userId, int limit, int offset);
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  );
  Future<MaxPullSessionModel> updateMaxPullSession(MaxPullSessionModel session);
  Future<void> deleteMaxPullSession(String sessionId);
  
  // Device-specific filtering methods for structured training target calculations
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDevice(String userId, String deviceId);
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDeviceAndDateRange(
    String userId,
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  );
}

class MaxPullSessionRemoteDataSourceImpl implements MaxPullSessionRemoteDataSource {
  final SupabaseClient _supabaseClient;

  MaxPullSessionRemoteDataSourceImpl(this._supabaseClient);

  /// Id of the signed-in user. Single-row queries filter on it as well as on
  /// the row id, so they never rely on row-level security alone.
  String _requireUserId() {
    final user = _supabaseClient.auth.currentUser;
    if (user == null) {
      throw const AuthFailure(
        'Sign in to access max pull sessions.',
        'max_pull_session_not_signed_in',
      );
    }
    return user.id;
  }

  @override
  Future<MaxPullSessionModel> createMaxPullSession(MaxPullSessionModel session) async {
    try {
      // Create a map without the id field for insertion (let database auto-generate)
      final insertData = session.toJson();
      insertData.remove('id');

      final response = await _supabaseClient
          .from('maxpull_sessions')
          .insert(insertData)
          .select()
          .single();

      return MaxPullSessionModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to create max pull session. Please try again.',
        'create_max_pull_session_failed',
      );
    }
  }

  @override
  Future<MaxPullSessionModel> getMaxPullSession(String sessionId) async {
    final userId = _requireUserId();
    try {
      final response = await _supabaseClient
          .from('maxpull_sessions')
          .select()
          .eq('id', sessionId)
          .eq('user_id', userId)
          .single();

      return MaxPullSessionModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to get max pull session. Please try again.',
        'get_max_pull_session_failed',
      );
    }
  }

  @override
  Future<List<MaxPullSessionModel>> getMaxPullSessions(String userId) async {
    try {
      final response = await _supabaseClient
          .from('maxpull_sessions')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => MaxPullSessionModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to get max pull sessions. Please try again.',
        'get_max_pull_sessions_failed',
      );
    }
  }

  @override
  Future<List<MaxPullSessionModel>> getRecentMaxPullSessions(
      String userId, int limit) async {
    try {
      final response = await _supabaseClient
          .from('maxpull_sessions')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => MaxPullSessionModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to get recent max pull sessions. Please try again.',
        'get_recent_max_pull_sessions_failed',
      );
    }
  }

  @override
  Future<List<MaxPullSessionModel>> getPaginatedMaxPullSessions(
      String userId, int limit, int offset) async {
    try {
      final response = await _supabaseClient
          .from('maxpull_sessions')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(limit)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => MaxPullSessionModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to get paginated max pull sessions. Please try again.',
        'get_paginated_max_pull_sessions_failed',
      );
    }
  }

  @override
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final response = await _supabaseClient
          .from('maxpull_sessions')
          .select()
          .eq('user_id', userId)
          .gte('created_at', StoredTime.formatUtcInstant(startDate))
          .lte('created_at', StoredTime.formatUtcInstant(endDate))
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => MaxPullSessionModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to get max pull sessions by date range. Please try again.',
        'get_max_pull_sessions_by_date_range_failed',
      );
    }
  }

  @override
  Future<MaxPullSessionModel> updateMaxPullSession(MaxPullSessionModel session) async {
    final userId = _requireUserId();
    try {
      final response = await _supabaseClient
          .from('maxpull_sessions')
          .update(session.toJson())
          .eq('id', session.id)
          .eq('user_id', userId)
          .select()
          .single();

      return MaxPullSessionModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to update max pull session. Please try again.',
        'update_max_pull_session_failed',
      );
    }
  }

  @override
  Future<void> deleteMaxPullSession(String sessionId) async {
    final userId = _requireUserId();
    try {
      await _supabaseClient
          .from('maxpull_sessions')
          .delete()
          .eq('id', sessionId)
          .eq('user_id', userId);
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to delete max pull session. Please try again.',
        'delete_max_pull_session_failed',
      );
    }
  }

  @override
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDevice(String userId, String deviceId) async {
    try {
      final response = await _supabaseClient
          .from('maxpull_sessions')
          .select()
          .eq('user_id', userId)
          .eq('device_id', deviceId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => MaxPullSessionModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to get max pull sessions by device. Please try again.',
        'get_max_pull_sessions_by_device_failed',
      );
    }
  }

  @override
  Future<List<MaxPullSessionModel>> getMaxPullSessionsByDeviceAndDateRange(
    String userId,
    String deviceId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final response = await _supabaseClient
          .from('maxpull_sessions')
          .select()
          .eq('user_id', userId)
          .eq('device_id', deviceId)
          .gte('created_at', StoredTime.formatUtcInstant(startDate))
          .lte('created_at', StoredTime.formatUtcInstant(endDate))
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => MaxPullSessionModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to get max pull sessions by device and date range. Please try again.',
        'get_max_pull_sessions_by_device_and_date_range_failed',
      );
    }
  }

  Failure _mapPostgrestException(PostgrestException e) {
    switch (e.code) {
      case '23505': // unique_violation
        return const NetworkFailure(
          'A max pull session with this ID already exists.',
          'max_pull_session_already_exists',
        );
      case '23503': // foreign_key_violation
        return const NetworkFailure(
          'Invalid user or device reference.',
          'invalid_reference',
        );
      case '42501': // insufficient_privilege
        return const NetworkFailure(
          'Permission denied. Please log in again.',
          'permission_denied',
        );
      case 'PGRST116': // no rows returned
        return const NetworkFailure(
          'Max pull session not found.',
          'max_pull_session_not_found',
        );
      default:
        return NetworkFailure(
          e.message,
          'database_error',
        );
    }
  }
}