import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/failures.dart';
import '../models/climbing_metrics_model.dart';

abstract class ClimbingMetricsRemoteDataSource {
  Future<ClimbingMetricsModel> createClimbingMetrics(
      ClimbingMetricsModel metrics);
  Future<ClimbingMetricsModel> getClimbingMetrics(String userId);
  Future<ClimbingMetricsModel> updateClimbingMetrics(
      ClimbingMetricsModel metrics);
  Future<void> deleteClimbingMetrics(String userId);
}

class ClimbingMetricsRemoteDataSourceImpl
    implements ClimbingMetricsRemoteDataSource {
  final SupabaseClient _supabaseClient;

  ClimbingMetricsRemoteDataSourceImpl(this._supabaseClient);

  @override
  Future<ClimbingMetricsModel> createClimbingMetrics(
      ClimbingMetricsModel metrics) async {
    try {
      // Create a map without the id field for insertion
      final insertData = metrics.toJson();
      insertData.remove('id'); // Remove id so database can auto-generate it

      final response = await _supabaseClient
          .from('climbing_metrics')
          .insert(insertData)
          .select()
          .single();

      return ClimbingMetricsModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to create climbing metrics. Please try again.',
        'create_climbing_metrics_failed',
      );
    }
  }

  @override
  Future<ClimbingMetricsModel> getClimbingMetrics(String userId) async {
    try {
      final response = await _supabaseClient
          .from('climbing_metrics')
          .select()
          .eq('user_id', userId)
          .single();

      return ClimbingMetricsModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to get climbing metrics. Please try again.',
        'get_climbing_metrics_failed',
      );
    }
  }

  @override
  Future<ClimbingMetricsModel> updateClimbingMetrics(
      ClimbingMetricsModel metrics) async {
    try {
      final response = await _supabaseClient
          .from('climbing_metrics')
          .update(metrics.toJson())
          .eq('user_id', metrics.userId)
          .select()
          .single();

      return ClimbingMetricsModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to update climbing metrics. Please try again.',
        'update_climbing_metrics_failed',
      );
    }
  }

  @override
  Future<void> deleteClimbingMetrics(String userId) async {
    try {
      await _supabaseClient
          .from('climbing_metrics')
          .delete()
          .eq('user_id', userId);
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to delete climbing metrics. Please try again.',
        'delete_climbing_metrics_failed',
      );
    }
  }

  Failure _mapPostgrestException(PostgrestException e) {
    switch (e.code) {
      case '23505': // unique_violation
        return const NetworkFailure(
          'Climbing metrics already exist for this user.',
          'climbing_metrics_already_exist',
        );
      case '23503': // foreign_key_violation
        return const NetworkFailure(
          'Invalid user reference.',
          'invalid_user',
        );
      case '42501': // insufficient_privilege
        return const NetworkFailure(
          'Permission denied. Please log in again.',
          'permission_denied',
        );
      case 'PGRST116': // no rows returned
        return const NetworkFailure(
          'Climbing metrics not found.',
          'climbing_metrics_not_found',
        );
      default:
        return NetworkFailure(
          e.message,
          'database_error',
        );
    }
  }
}
