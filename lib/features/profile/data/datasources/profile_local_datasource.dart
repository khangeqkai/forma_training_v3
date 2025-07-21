import '../../../../core/errors/failures.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../models/user_profile_model.dart';

abstract class ProfileLocalDataSource {
  Future<UserProfileModel> createProfile(UserProfileModel profile);
  Future<UserProfileModel> createProfileWithId(UserProfileModel profile);
  Future<UserProfileModel?> getProfile(String userId);
  Future<UserProfileModel> updateProfile(UserProfileModel profile);
  Future<bool> checkOnboardingComplete(String userId);
  Stream<UserProfileModel?> watchProfile(String userId);
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  @override
  Future<UserProfileModel> createProfile(UserProfileModel profile) async {
    try {
      final results = await db.execute('''
        INSERT INTO $userProfilesTable(
          id, user_id, name, date_of_birth, gender, weight_kg, height_cm,
          bouldering_scale, bouldering_grade, sport_climbing_scale, sport_climbing_grade, onboard_complete,
          created_at, updated_at
        ) VALUES(uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime(), datetime())
        RETURNING *
      ''', [
        profile.userId,
        profile.name,
        profile.dateOfBirth.toIso8601String(),
        profile.gender,
        profile.weightKg,
        profile.heightCm,
        profile.boulderingScale,
        profile.boulderingGrade,
        profile.sportClimbingScale,
        profile.sportClimbingGrade,
        profile.onboardComplete ? 1 : 0,
      ]);
      
      if (results.isEmpty) {
        throw const DatabaseFailure('Failed to create profile', 'create_profile_failed');
      }
      
      final createdProfile = UserProfileModelX.fromRow(results.first);
      
      return createdProfile;
    } catch (e) {
      throw const DatabaseFailure('Failed to create profile', 'create_profile_failed');
    }
  }

  @override
  Future<UserProfileModel> createProfileWithId(UserProfileModel profile) async {
    try {
      final results = await db.execute('''
        INSERT INTO $userProfilesTable(
          id, user_id, name, date_of_birth, gender, weight_kg, height_cm,
          bouldering_scale, bouldering_grade, sport_climbing_scale, sport_climbing_grade, onboard_complete,
          created_at, updated_at
        ) VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        RETURNING *
      ''', [
        profile.id, // Use the provided ID instead of generating a new one
        profile.userId,
        profile.name,
        profile.dateOfBirth.toIso8601String(),
        profile.gender,
        profile.weightKg,
        profile.heightCm,
        profile.boulderingScale,
        profile.boulderingGrade,
        profile.sportClimbingScale,
        profile.sportClimbingGrade,
        profile.onboardComplete ? 1 : 0,
        profile.createdAt.toIso8601String(),
        profile.updatedAt.toIso8601String(),
      ]);
      
      if (results.isEmpty) {
        throw const DatabaseFailure('Failed to create profile with ID', 'create_profile_with_id_failed');
      }
      
      final createdProfile = UserProfileModelX.fromRow(results.first);
      
      return createdProfile;
    } catch (e) {
      throw const DatabaseFailure('Failed to create profile with ID', 'create_profile_with_id_failed');
    }
  }

  @override
  Future<UserProfileModel?> getProfile(String userId) async {
    try {
      final results = await db.execute(
        'SELECT * FROM $userProfilesTable WHERE user_id = ?',
        [userId]
      );
      
      if (results.isEmpty) {
        return null;
      }
      
      final result = results.first;
      
      try {
        final profile = UserProfileModelX.fromRow(result);
        
        return profile;
      } catch (fromRowError) {
        rethrow;
      }
    } catch (e) {
      throw const DatabaseFailure('Failed to get profile', 'get_profile_failed');
    }
  }

  @override
  Future<UserProfileModel> updateProfile(UserProfileModel profile) async {
    try {
      final results = await db.execute('''
        UPDATE $userProfilesTable 
        SET name = ?, date_of_birth = ?, gender = ?, weight_kg = ?, height_cm = ?,
            bouldering_scale = ?, bouldering_grade = ?, sport_climbing_scale = ?, sport_climbing_grade = ?, 
            onboard_complete = ?, updated_at = datetime()
        WHERE user_id = ?
        RETURNING *
      ''', [
        profile.name,
        profile.dateOfBirth.toIso8601String(),
        profile.gender,
        profile.weightKg,
        profile.heightCm,
        profile.boulderingScale,
        profile.boulderingGrade,
        profile.sportClimbingScale,
        profile.sportClimbingGrade,
        profile.onboardComplete ? 1 : 0,
        profile.userId,
      ]);
      
      if (results.isEmpty) {
        throw const DatabaseFailure('Failed to update profile - profile not found', 'update_profile_not_found');
      }
      
      final firstResult = results.first;
      final updatedProfile = UserProfileModelX.fromRow(firstResult);
      
      return updatedProfile;
    } catch (e) {
      throw const DatabaseFailure('Failed to update profile', 'update_profile_failed');
    }
  }

  @override
  Future<bool> checkOnboardingComplete(String userId) async {
    try {
      final results = await db.execute(
        'SELECT onboard_complete FROM $userProfilesTable WHERE user_id = ?',
        [userId]
      );
      
      if (results.isEmpty) {
        return false;
      }
      
      final result = results.first;
      final isComplete = result['onboard_complete'] == 1;
      
      return isComplete;
    } catch (e) {
      return false;
    }
  }

  @override
  Stream<UserProfileModel?> watchProfile(String userId) {
    return db.watch(
      'SELECT * FROM $userProfilesTable WHERE user_id = ?',
      parameters: [userId]
    ).map((results) {
      if (results.isEmpty) {
        return null;
      }
      
      try {
        final firstResult = results.first;
        final profile = UserProfileModelX.fromRow(firstResult);
        
        return profile;
      } catch (e) {
        return null;
      }
    });
  }
}