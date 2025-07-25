import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/failures.dart';
import '../models/user_profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserProfileModel> createProfile(UserProfileModel profile);
  Future<UserProfileModel> getProfile(String userId);
  Future<UserProfileModel> updateProfile(UserProfileModel profile);
  Future<bool> checkOnboardingComplete(String userId);
  Future<bool> checkUsernameAvailability(String username);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final SupabaseClient _supabaseClient;

  ProfileRemoteDataSourceImpl(this._supabaseClient);

  @override
  Future<UserProfileModel> createProfile(UserProfileModel profile) async {
    try {
      // Create a map without the id field for insertion
      final insertData = profile.toJson();
      insertData.remove('id'); // Remove id so database can auto-generate it
      
      // Debug logging
      print('🐛 [DEBUG] Supabase insertData: $insertData');
      print('🐛 [DEBUG] Username in insertData: ${insertData['username']}');
      print('🐛 [DEBUG] onboard_complete in insertData: ${insertData['onboard_complete']} (type: ${insertData['onboard_complete'].runtimeType})');
      
      final response = await _supabaseClient
          .from('user_profiles')
          .insert(insertData)
          .select()
          .single();

      return UserProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('🐛 [SUPABASE_ERROR] PostgrestException: ${e.code} - ${e.message}');
      print('🐛 [SUPABASE_ERROR] Details: ${e.details}');
      throw _mapPostgrestException(e);
    } catch (e) {
      print('🐛 [SUPABASE_ERROR] General exception: $e');
      throw const NetworkFailure(
        'Failed to create profile. Please try again.',
        'create_profile_failed',
      );
    }
  }

  @override
  Future<UserProfileModel> getProfile(String userId) async {
    try {
      final response = await _supabaseClient
          .from('user_profiles')
          .select()
          .eq('user_id', userId)
          .single();

      return UserProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to get profile. Please try again.',
        'get_profile_failed',
      );
    }
  }

  @override
  Future<UserProfileModel> updateProfile(UserProfileModel profile) async {
    try {
      final response = await _supabaseClient
          .from('user_profiles')
          .update(profile.toJson())
          .eq('user_id', profile.userId)
          .select()
          .single();

      return UserProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to update profile. Please try again.',
        'update_profile_failed',
      );
    }
  }

  @override
  Future<bool> checkOnboardingComplete(String userId) async {
    try {
      final response = await _supabaseClient
          .from('user_profiles')
          .select('onboard_complete')
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) {
        return false;
      }

      final isComplete = response['onboard_complete'] as bool;
      return isComplete;
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to check onboarding status. Please try again.',
        'check_onboarding_failed',
      );
    }
  }

  @override
  Future<bool> checkUsernameAvailability(String username) async {
    try {
      // Use the RPC function we created in the migration
      final response = await _supabaseClient
          .rpc('check_username_availability', params: {'input_username': username});
      
      return response as bool;
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkFailure(
        'Failed to check username availability. Please try again.',
        'check_username_failed',
      );
    }
  }

  Failure _mapPostgrestException(PostgrestException e) {
    switch (e.code) {
      case '23505': // unique_violation
        return const NetworkFailure(
          'Profile already exists for this user.',
          'profile_already_exists',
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
          'Profile not found.',
          'profile_not_found',
        );
      default:
        return NetworkFailure(
          e.message,
          'database_error',
        );
    }
  }
}