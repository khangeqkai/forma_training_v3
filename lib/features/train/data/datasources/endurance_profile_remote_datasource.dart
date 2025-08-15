import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/failures.dart';
import '../models/endurance_profile_model.dart';

abstract class EnduranceProfileRemoteDataSource {
  Future<EnduranceProfileModel> createEnduranceProfile(EnduranceProfileModel profile);
  Future<EnduranceProfileModel?> getEnduranceProfile(String profileId);
  Future<List<EnduranceProfileModel>> getEnduranceProfiles(String userId);
  Future<EnduranceProfileModel> updateEnduranceProfile(EnduranceProfileModel profile);
  Future<void> deleteEnduranceProfile(String profileId);
}

class EnduranceProfileRemoteDataSourceImpl implements EnduranceProfileRemoteDataSource {
  final SupabaseClient supabaseClient;

  EnduranceProfileRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<EnduranceProfileModel> createEnduranceProfile(EnduranceProfileModel profile) async {
    try {
      final response = await supabaseClient
          .from('endurance_profiles')
          .insert(profile.toJson())
          .select()
          .single();

      return EnduranceProfileModel.fromJson(response);
    } catch (e) {
      throw const NetworkFailure('Failed to create endurance profile',
          'create_endurance_profile_failed');
    }
  }

  @override
  Future<EnduranceProfileModel?> getEnduranceProfile(String profileId) async {
    try {
      final response = await supabaseClient
          .from('endurance_profiles')
          .select()
          .eq('id', profileId)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return EnduranceProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        // No rows returned
        return null;
      }
      throw NetworkFailure('Failed to get endurance profile: ${e.message}',
          'get_endurance_profile_failed');
    } catch (e) {
      throw const NetworkFailure('Failed to get endurance profile',
          'get_endurance_profile_failed');
    }
  }

  @override
  Future<List<EnduranceProfileModel>> getEnduranceProfiles(String userId) async {
    try {
      final response = await supabaseClient
          .from('endurance_profiles')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => EnduranceProfileModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      throw NetworkFailure('Failed to get endurance profiles: ${e.message}',
          'get_endurance_profiles_failed');
    } catch (e) {
      throw const NetworkFailure('Failed to get endurance profiles',
          'get_endurance_profiles_failed');
    }
  }

  @override
  Future<EnduranceProfileModel> updateEnduranceProfile(EnduranceProfileModel profile) async {
    try {
      final response = await supabaseClient
          .from('endurance_profiles')
          .update(profile.toJson())
          .eq('id', profile.id)
          .select()
          .single();

      return EnduranceProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        throw const NetworkFailure('Endurance profile not found',
            'endurance_profile_not_found');
      }
      throw NetworkFailure('Failed to update endurance profile: ${e.message}',
          'update_endurance_profile_failed');
    } catch (e) {
      throw const NetworkFailure('Failed to update endurance profile',
          'update_endurance_profile_failed');
    }
  }

  @override
  Future<void> deleteEnduranceProfile(String profileId) async {
    try {
      await supabaseClient
          .from('endurance_profiles')
          .delete()
          .eq('id', profileId);
    } on PostgrestException catch (e) {
      throw NetworkFailure('Failed to delete endurance profile: ${e.message}',
          'delete_endurance_profile_failed');
    } catch (e) {
      throw const NetworkFailure('Failed to delete endurance profile',
          'delete_endurance_profile_failed');
    }
  }
}