import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../models/user_profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserProfileModel> createProfile(UserProfileModel profile);
  Future<UserProfileModel> getProfile(String userId);
  Future<UserProfileModel> updateProfile(UserProfileModel profile);
  Future<bool> checkOnboardingComplete(String userId);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final SupabaseClient _supabaseClient;

  ProfileRemoteDataSourceImpl(this._supabaseClient);

  @override
  Future<UserProfileModel> createProfile(UserProfileModel profile) async {
    try {
      LoggerService.info('ProfileRemoteDataSource: Creating profile for user ${profile.userId}');
      
      // Create a map without the id field for insertion
      final insertData = profile.toJson();
      insertData.remove('id'); // Remove id so database can auto-generate it
      
      final response = await _supabaseClient
          .from('user_profiles')
          .insert(insertData)
          .select()
          .single();

      LoggerService.info('ProfileRemoteDataSource: Profile created successfully');
      return UserProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      LoggerService.error('ProfileRemoteDataSource: PostgrestException creating profile - ${e.message}');
      throw _mapPostgrestException(e);
    } catch (e) {
      LoggerService.error('ProfileRemoteDataSource: Unexpected error creating profile - $e');
      throw const NetworkFailure(
        'Failed to create profile. Please try again.',
        'create_profile_failed',
      );
    }
  }

  @override
  Future<UserProfileModel> getProfile(String userId) async {
    try {
      LoggerService.info('ProfileRemoteDataSource: Getting profile for user $userId');
      
      final response = await _supabaseClient
          .from('user_profiles')
          .select()
          .eq('user_id', userId)
          .single();

      LoggerService.info('ProfileRemoteDataSource: Profile retrieved successfully');
      return UserProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      LoggerService.error('ProfileRemoteDataSource: PostgrestException getting profile - ${e.message}');
      throw _mapPostgrestException(e);
    } catch (e) {
      LoggerService.error('ProfileRemoteDataSource: Unexpected error getting profile - $e');
      throw const NetworkFailure(
        'Failed to get profile. Please try again.',
        'get_profile_failed',
      );
    }
  }

  @override
  Future<UserProfileModel> updateProfile(UserProfileModel profile) async {
    try {
      LoggerService.info('ProfileRemoteDataSource: Updating profile for user ${profile.userId}');
      
      final response = await _supabaseClient
          .from('user_profiles')
          .update(profile.toJson())
          .eq('user_id', profile.userId)
          .select()
          .single();

      LoggerService.info('ProfileRemoteDataSource: Profile updated successfully');
      return UserProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      LoggerService.error('ProfileRemoteDataSource: PostgrestException updating profile - ${e.message}');
      throw _mapPostgrestException(e);
    } catch (e) {
      LoggerService.error('ProfileRemoteDataSource: Unexpected error updating profile - $e');
      throw const NetworkFailure(
        'Failed to update profile. Please try again.',
        'update_profile_failed',
      );
    }
  }

  @override
  Future<bool> checkOnboardingComplete(String userId) async {
    try {
      LoggerService.info('ProfileRemoteDataSource: Checking onboarding status for user $userId');
      
      final response = await _supabaseClient
          .from('user_profiles')
          .select('onboard_complete')
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) {
        LoggerService.info('ProfileRemoteDataSource: No profile found, onboarding not complete');
        return false;
      }

      final isComplete = response['onboard_complete'] as bool;
      LoggerService.info('ProfileRemoteDataSource: Onboarding complete status: $isComplete');
      return isComplete;
    } on PostgrestException catch (e) {
      LoggerService.error('ProfileRemoteDataSource: PostgrestException checking onboarding - ${e.message}');
      throw _mapPostgrestException(e);
    } catch (e) {
      LoggerService.error('ProfileRemoteDataSource: Unexpected error checking onboarding - $e');
      throw const NetworkFailure(
        'Failed to check onboarding status. Please try again.',
        'check_onboarding_failed',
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
          e.message ?? 'Database error occurred.',
          'database_error',
        );
    }
  }
}