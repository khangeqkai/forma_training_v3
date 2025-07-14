import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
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
    final stopwatch = LoggerService.startPerformanceTracking('create_profile', feature: 'profile');
    
    LoggerService.logAction(
      action: 'create_profile',
      feature: 'profile',
      result: 'initiated',
      context: {
        'user_id': profile.userId,
        'has_climbing_data': profile.boulderingScale != null || profile.sportClimbingScale != null,
        'onboard_complete': profile.onboardComplete,
      },
    );
    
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
        LoggerService.logError(
          action: 'create_profile',
          feature: 'profile',
          errorMessage: 'Database returned empty results',
          context: {'user_id': profile.userId},
        );
        throw const DatabaseFailure('Failed to create profile', 'create_profile_failed');
      }
      
      final createdProfile = UserProfileModelX.fromRow(results.first);
      
      LoggerService.logBusinessEvent(
        event: 'profile_created',
        feature: 'profile',
        result: 'success',
        context: {
          'profile_id': createdProfile.id,
          'user_id': profile.userId,
          'bouldering_scale': profile.boulderingScale,
          'sport_climbing_scale': profile.sportClimbingScale,
          'onboard_complete': profile.onboardComplete,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      return createdProfile;
    } catch (e) {
      LoggerService.logError(
        action: 'create_profile',
        feature: 'profile',
        errorMessage: 'Database operation failed',
        error: e,
        context: {
          'user_id': profile.userId,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      throw const DatabaseFailure('Failed to create profile', 'create_profile_failed');
    }
  }

  @override
  Future<UserProfileModel> createProfileWithId(UserProfileModel profile) async {
    final stopwatch = LoggerService.startPerformanceTracking('create_profile_with_id', feature: 'profile');
    
    LoggerService.logAction(
      action: 'create_profile_with_id',
      feature: 'profile',
      result: 'initiated',
      context: {
        'user_id': profile.userId,
        'profile_id': profile.id,
        'has_climbing_data': profile.boulderingScale != null || profile.sportClimbingScale != null,
        'onboard_complete': profile.onboardComplete,
      },
    );
    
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
        LoggerService.logError(
          action: 'create_profile_with_id',
          feature: 'profile',
          errorMessage: 'Database returned empty results',
          context: {'user_id': profile.userId, 'profile_id': profile.id},
        );
        throw const DatabaseFailure('Failed to create profile with ID', 'create_profile_with_id_failed');
      }
      
      final createdProfile = UserProfileModelX.fromRow(results.first);
      
      LoggerService.logBusinessEvent(
        event: 'profile_created_with_id',
        feature: 'profile',
        result: 'success',
        context: {
          'profile_id': createdProfile.id,
          'user_id': profile.userId,
          'bouldering_scale': profile.boulderingScale,
          'sport_climbing_scale': profile.sportClimbingScale,
          'onboard_complete': profile.onboardComplete,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      return createdProfile;
    } catch (e) {
      LoggerService.logError(
        action: 'create_profile_with_id',
        feature: 'profile',
        errorMessage: 'Database operation failed',
        error: e,
        context: {
          'user_id': profile.userId,
          'profile_id': profile.id,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      throw const DatabaseFailure('Failed to create profile with ID', 'create_profile_with_id_failed');
    }
  }

  @override
  Future<UserProfileModel?> getProfile(String userId) async {
    final stopwatch = LoggerService.startPerformanceTracking('get_profile', feature: 'profile');
    
    LoggerService.logAction(
      action: 'get_profile',
      feature: 'profile',
      result: 'initiated',
      context: {'user_id': userId},
    );
    
    try {
      final results = await db.execute(
        'SELECT * FROM $userProfilesTable WHERE user_id = ?',
        [userId]
      );
      
      if (results.isEmpty) {
        LoggerService.logAction(
          action: 'get_profile',
          feature: 'profile',
          result: 'not_found',
          context: {
            'user_id': userId,
            'performance_ms': stopwatch.elapsedMilliseconds,
          },
        );
        return null;
      }
      
      final result = results.first;
      
      try {
        final profile = UserProfileModelX.fromRow(result);
        
        LoggerService.logAction(
          action: 'get_profile',
          feature: 'profile',
          result: 'success',
          context: {
            'user_id': userId,
            'profile_id': profile.id,
            'onboard_complete': profile.onboardComplete,
            'has_climbing_data': profile.boulderingScale != null || profile.sportClimbingScale != null,
            'performance_ms': stopwatch.elapsedMilliseconds,
          },
        );
        
        return profile;
      } catch (fromRowError, fromRowStackTrace) {
        LoggerService.logError(
          action: 'get_profile',
          feature: 'profile',
          errorMessage: 'Failed to parse database row',
          error: fromRowError,
          stackTrace: fromRowStackTrace,
          context: {
            'user_id': userId,
            'row_keys': result.keys.toList(),
            'performance_ms': stopwatch.elapsedMilliseconds,
          },
        );
        rethrow;
      }
    } catch (e, stackTrace) {
      LoggerService.logError(
        action: 'get_profile',
        feature: 'profile',
        errorMessage: 'Database query failed',
        error: e,
        stackTrace: stackTrace,
        context: {
          'user_id': userId,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      throw const DatabaseFailure('Failed to get profile', 'get_profile_failed');
    }
  }

  @override
  Future<UserProfileModel> updateProfile(UserProfileModel profile) async {
    final stopwatch = LoggerService.startPerformanceTracking('update_profile', feature: 'profile');
    
    LoggerService.logAction(
      action: 'update_profile',
      feature: 'profile',
      result: 'initiated',
      context: {
        'user_id': profile.userId,
        'profile_id': profile.id,
        'onboard_complete_change': profile.onboardComplete,
        'has_climbing_data': profile.boulderingScale != null || profile.sportClimbingScale != null,
      },
    );
    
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
        LoggerService.logError(
          action: 'update_profile',
          feature: 'profile',
          errorMessage: 'Profile not found for update',
          context: {
            'user_id': profile.userId,
            'profile_id': profile.id,
            'performance_ms': stopwatch.elapsedMilliseconds,
          },
        );
        throw const DatabaseFailure('Failed to update profile - profile not found', 'update_profile_not_found');
      }
      
      final firstResult = results.first;
      final updatedProfile = UserProfileModelX.fromRow(firstResult);
      
      LoggerService.logBusinessEvent(
        event: 'profile_updated',
        feature: 'profile',
        result: 'success',
        context: {
          'user_id': profile.userId,
          'profile_id': updatedProfile.id,
          'onboard_complete': profile.onboardComplete,
          'bouldering_scale': profile.boulderingScale,
          'sport_climbing_scale': profile.sportClimbingScale,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      return updatedProfile;
    } catch (e) {
      LoggerService.logError(
        action: 'update_profile',
        feature: 'profile',
        errorMessage: 'Database update operation failed',
        error: e,
        context: {
          'user_id': profile.userId,
          'profile_id': profile.id,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      throw const DatabaseFailure('Failed to update profile', 'update_profile_failed');
    }
  }

  @override
  Future<bool> checkOnboardingComplete(String userId) async {
    final stopwatch = LoggerService.startPerformanceTracking('check_onboarding_complete', feature: 'profile');
    
    LoggerService.logAction(
      action: 'check_onboarding_complete',
      feature: 'profile',
      result: 'initiated',
      context: {'user_id': userId},
    );
    
    try {
      final results = await db.execute(
        'SELECT onboard_complete FROM $userProfilesTable WHERE user_id = ?',
        [userId]
      );
      
      if (results.isEmpty) {
        LoggerService.logAction(
          action: 'check_onboarding_complete',
          feature: 'profile',
          result: 'profile_not_found',
          context: {
            'user_id': userId,
            'onboarding_complete': false,
            'performance_ms': stopwatch.elapsedMilliseconds,
          },
        );
        return false;
      }
      
      final result = results.first;
      final isComplete = result['onboard_complete'] == 1;
      
      LoggerService.logAction(
        action: 'check_onboarding_complete',
        feature: 'profile',
        result: 'success',
        context: {
          'user_id': userId,
          'onboarding_complete': isComplete,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      return isComplete;
    } catch (e, stackTrace) {
      LoggerService.logError(
        action: 'check_onboarding_complete',
        feature: 'profile',
        errorMessage: 'Database query failed',
        error: e,
        stackTrace: stackTrace,
        context: {
          'user_id': userId,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      return false;
    }
  }

  @override
  Stream<UserProfileModel?> watchProfile(String userId) {
    LoggerService.logSystemAction(
      action: 'setup_profile_watch',
      feature: 'profile',
      result: 'initiated',
      context: {'user_id': userId},
    );
    
    return db.watch(
      'SELECT * FROM $userProfilesTable WHERE user_id = ?',
      parameters: [userId]
    ).map((results) {
      if (results.isEmpty) {
        LoggerService.logAction(
          action: 'profile_watch_update',
          feature: 'profile',
          result: 'no_profile',
          context: {'user_id': userId},
        );
        return null;
      }
      
      try {
        final firstResult = results.first;
        final profile = UserProfileModelX.fromRow(firstResult);
        
        LoggerService.logAction(
          action: 'profile_watch_update',
          feature: 'profile',
          result: 'profile_updated',
          context: {
            'user_id': userId,
            'profile_id': profile.id,
            'onboard_complete': profile.onboardComplete,
            'has_climbing_data': profile.boulderingScale != null || profile.sportClimbingScale != null,
          },
        );
        
        return profile;
      } catch (e) {
        LoggerService.logError(
          action: 'profile_watch_update',
          feature: 'profile',
          errorMessage: 'Failed to parse profile from watch stream',
          error: e,
          context: {'user_id': userId},
        );
        return null;
      }
    });
  }
}