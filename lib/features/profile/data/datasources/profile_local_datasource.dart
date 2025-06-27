import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../models/user_profile_model.dart';

abstract class ProfileLocalDataSource {
  Future<UserProfileModel> createProfile(UserProfileModel profile);
  Future<UserProfileModel?> getProfile(String userId);
  Future<UserProfileModel> updateProfile(UserProfileModel profile);
  Future<bool> checkOnboardingComplete(String userId);
  Stream<UserProfileModel?> watchProfile(String userId);
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  @override
  Future<UserProfileModel> createProfile(UserProfileModel profile) async {
    try {
      LoggerService.info('ProfileLocalDataSource: Creating profile for user ${profile.userId}');
      
      final results = await db.execute('''
        INSERT INTO $userProfilesTable(
          id, user_id, name, date_of_birth, gender, weight_kg, height_cm,
          climbing_type, climbing_scale, climbing_grade, onboard_complete,
          created_at, updated_at
        ) VALUES(uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime(), datetime())
        RETURNING *
      ''', [
        profile.userId,
        profile.name,
        profile.dateOfBirth.toIso8601String(),
        profile.gender,
        profile.weightKg,
        profile.heightCm,
        profile.climbingType,
        profile.climbingScale,
        profile.climbingGrade,
        profile.onboardComplete ? 1 : 0,
      ]);
      
      if (results.isEmpty) {
        throw const DatabaseFailure('Failed to create profile', 'create_profile_failed');
      }
      
      final createdProfile = UserProfileModelX.fromRow(results.first);
      LoggerService.info('ProfileLocalDataSource: Profile created successfully with ID ${createdProfile.id}');
      return createdProfile;
    } catch (e) {
      LoggerService.error('ProfileLocalDataSource: Failed to create profile - $e');
      throw const DatabaseFailure('Failed to create profile', 'create_profile_failed');
    }
  }

  @override
  Future<UserProfileModel?> getProfile(String userId) async {
    try {
      LoggerService.info('ProfileLocalDataSource: Getting profile for user $userId');
      
      final results = await db.execute(
        'SELECT * FROM $userProfilesTable WHERE user_id = ?',
        [userId]
      );
      
      LoggerService.debug('ProfileLocalDataSource: Query results count: ${results.length}');
      
      if (results.isEmpty) {
        LoggerService.info('ProfileLocalDataSource: No profile found for user $userId');
        return null;
      }
      
      final result = results.first;
      LoggerService.debug('ProfileLocalDataSource: Row keys: ${result.keys}');
      LoggerService.debug('ProfileLocalDataSource: Row values: ${result.values}');
      
      // Safely call fromRow and catch the specific error
      try {
        final profile = UserProfileModelX.fromRow(result);
        LoggerService.info('ProfileLocalDataSource: Successfully created profile from row');
        return profile;
      } catch (fromRowError, fromRowStackTrace) {
        LoggerService.error('ProfileLocalDataSource: Error in UserProfileModelX.fromRow - $fromRowError');
        LoggerService.error('ProfileLocalDataSource: fromRow stack trace: $fromRowStackTrace');
        rethrow;
      }
    } catch (e, stackTrace) {
      LoggerService.error('ProfileLocalDataSource: Failed to get profile - $e');
      LoggerService.error('ProfileLocalDataSource: Stack trace: $stackTrace');
      throw const DatabaseFailure('Failed to get profile', 'get_profile_failed');
    }
  }

  @override
  Future<UserProfileModel> updateProfile(UserProfileModel profile) async {
    try {
      LoggerService.info('ProfileLocalDataSource: Updating profile for user ${profile.userId}');
      
      final results = await db.execute('''
        UPDATE $userProfilesTable 
        SET name = ?, date_of_birth = ?, gender = ?, weight_kg = ?, height_cm = ?,
            climbing_type = ?, climbing_scale = ?, climbing_grade = ?, 
            onboard_complete = ?, updated_at = datetime()
        WHERE user_id = ?
        RETURNING *
      ''', [
        profile.name,
        profile.dateOfBirth.toIso8601String(),
        profile.gender,
        profile.weightKg,
        profile.heightCm,
        profile.climbingType,
        profile.climbingScale,
        profile.climbingGrade,
        profile.onboardComplete ? 1 : 0,
        profile.userId,
      ]);
      
      if (results.isEmpty) {
        throw const DatabaseFailure('Failed to update profile - profile not found', 'update_profile_not_found');
      }
      
      // Safe access to first result
      final firstResult = results.first;
      final updatedProfile = UserProfileModelX.fromRow(firstResult);
      LoggerService.info('ProfileLocalDataSource: Profile updated successfully for user ${profile.userId}');
      return updatedProfile;
    } catch (e) {
      LoggerService.error('ProfileLocalDataSource: Failed to update profile - $e');
      throw const DatabaseFailure('Failed to update profile', 'update_profile_failed');
    }
  }

  @override
  Future<bool> checkOnboardingComplete(String userId) async {
    try {
      LoggerService.info('ProfileLocalDataSource: Checking onboarding complete for user $userId');
      
      final results = await db.execute(
        'SELECT onboard_complete FROM $userProfilesTable WHERE user_id = ?',
        [userId]
      );
      
      LoggerService.debug('ProfileLocalDataSource: Onboarding check results count: ${results.length}');
      
      if (results.isEmpty) {
        LoggerService.info('ProfileLocalDataSource: No profile found for user $userId - onboarding not complete');
        return false;
      }
      
      final result = results.first;
      LoggerService.debug('ProfileLocalDataSource: Onboarding check row keys: ${result.keys}');
      LoggerService.debug('ProfileLocalDataSource: Onboarding check row values: ${result.values}');
      
      final isComplete = result['onboard_complete'] == 1;
      LoggerService.info('ProfileLocalDataSource: Onboarding complete status for user $userId: $isComplete');
      return isComplete;
    } catch (e, stackTrace) {
      LoggerService.error('ProfileLocalDataSource: Failed to check onboarding complete - $e');
      LoggerService.error('ProfileLocalDataSource: Onboarding check stack trace: $stackTrace');
      return false;
    }
  }

  @override
  Stream<UserProfileModel?> watchProfile(String userId) {
    LoggerService.info('ProfileLocalDataSource: Setting up watch for profile user $userId');
    
    return db.watch(
      'SELECT * FROM $userProfilesTable WHERE user_id = ?',
      parameters: [userId]
    ).map((results) {
      if (results.isEmpty) {
        LoggerService.debug('ProfileLocalDataSource: No profile found in watch for user $userId');
        return null;
      }
      
      // Safe access to first element with additional check
      try {
        final firstResult = results.first;
        final profile = UserProfileModelX.fromRow(firstResult);
        LoggerService.debug('ProfileLocalDataSource: Profile data updated in watch for user $userId');
        return profile;
      } catch (e) {
        LoggerService.error('ProfileLocalDataSource: Error accessing first result in watch for user $userId - $e');
        return null;
      }
    });
  }
}