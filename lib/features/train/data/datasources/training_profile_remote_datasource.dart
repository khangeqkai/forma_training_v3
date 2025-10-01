import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/failures.dart';
import '../models/training_profile_model.dart';

abstract class TrainingProfileRemoteDataSource {
  Future<TrainingProfileModel> createTrainingProfile(TrainingProfileModel profile);
  Future<List<TrainingProfileModel>> getUserTrainingProfiles(String userId);
  Future<void> deleteTrainingProfile(String profileId);
  Future<TrainingProfileModel?> getTrainingProfile(String profileId);
  Future<TrainingProfileModel> updateTrainingProfile(TrainingProfileModel profile);
}

class TrainingProfileRemoteDataSourceImpl implements TrainingProfileRemoteDataSource {
  final SupabaseClient supabaseClient;

  TrainingProfileRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<TrainingProfileModel> createTrainingProfile(TrainingProfileModel profile) async {
    try {
      // Parse JSON string to object for Supabase JSONB column
      final repetitionsJson = profile.repetitionsJson.isNotEmpty
          ? jsonDecode(profile.repetitionsJson)
          : [];

      final response = await supabaseClient
          .from('training_profiles')
          .insert({
            'user_id': profile.userId,
            'name': profile.name,
            'device_id': profile.deviceId,
            'target_power_mode': profile.targetPowerMode,
            'repetitions_json': repetitionsJson,
          })
          .select()
          .single();

      return TrainingProfileModel.fromJson(response);
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to create training profile remotely',
        'create_training_profile_remote_failed',
      );
    }
  }

  @override
  Future<List<TrainingProfileModel>> getUserTrainingProfiles(String userId) async {
    try {
      final response = await supabaseClient
          .from('training_profiles')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => TrainingProfileModel.fromJson(json))
          .toList();
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to get user training profiles remotely',
        'get_user_training_profiles_remote_failed',
      );
    }
  }

  @override
  Future<void> deleteTrainingProfile(String profileId) async {
    try {
      await supabaseClient
          .from('training_profiles')
          .delete()
          .eq('id', profileId);
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to delete training profile remotely',
        'delete_training_profile_remote_failed',
      );
    }
  }

  @override
  Future<TrainingProfileModel?> getTrainingProfile(String profileId) async {
    try {
      final response = await supabaseClient
          .from('training_profiles')
          .select()
          .eq('id', profileId)
          .maybeSingle();

      return response != null ? TrainingProfileModel.fromJson(response) : null;
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to get training profile remotely',
        'get_training_profile_remote_failed',
      );
    }
  }

  @override
  Future<TrainingProfileModel> updateTrainingProfile(TrainingProfileModel profile) async {
    try {
      // Parse JSON string to object for Supabase JSONB column
      final repetitionsJson = profile.repetitionsJson.isNotEmpty
          ? jsonDecode(profile.repetitionsJson)
          : [];

      final response = await supabaseClient
          .from('training_profiles')
          .update({
            'name': profile.name,
            'device_id': profile.deviceId,
            'target_power_mode': profile.targetPowerMode,
            'repetitions_json': repetitionsJson,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', profile.id)
          .select()
          .single();

      return TrainingProfileModel.fromJson(response);
    } catch (e) {
      throw const DatabaseFailure(
        'Failed to update training profile remotely',
        'update_training_profile_remote_failed',
      );
    }
  }
}
