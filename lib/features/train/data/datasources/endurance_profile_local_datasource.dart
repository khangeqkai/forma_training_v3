import '../../../../core/errors/failures.dart';
import '../../../../models/schema.dart';
import '../../../../powersync.dart';
import '../models/endurance_profile_model.dart';

abstract class EnduranceProfileLocalDataSource {
  Future<EnduranceProfileModel> createEnduranceProfile(EnduranceProfileModel profile);
  Future<EnduranceProfileModel> createEnduranceProfileWithId(EnduranceProfileModel profile);
  Future<EnduranceProfileModel?> getEnduranceProfile(String profileId);
  Future<List<EnduranceProfileModel>> getEnduranceProfiles(String userId);
  Future<EnduranceProfileModel> updateEnduranceProfile(EnduranceProfileModel profile);
  Future<void> deleteEnduranceProfile(String profileId);
  Stream<List<EnduranceProfileModel>> watchEnduranceProfiles(String userId);
  
  /// Update preferred_device_id for profiles referencing a specific device
  Future<void> updateProfilesDeviceReference(String userId, String deviceId, String? newDeviceId);
  
  /// Get profiles that reference a specific device
  Future<List<EnduranceProfileModel>> getProfilesByDeviceId(String userId, String deviceId);
}

class EnduranceProfileLocalDataSourceImpl implements EnduranceProfileLocalDataSource {
  @override
  Future<EnduranceProfileModel> createEnduranceProfile(EnduranceProfileModel profile) async {
    try {
      final results = await db.execute('''
        INSERT INTO $enduranceProfilesTable(
          id, user_id, name, work_duration_seconds, rest_duration_seconds,
          sets_config_json, rest_between_sets_seconds, target_hands, power_mode,
          manual_power_kg, is_default, preferred_device_id, created_at, updated_at
        ) VALUES(uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime(), datetime())
        RETURNING *
      ''', [
        profile.userId,
        profile.name,
        profile.workDurationSeconds,
        profile.restDurationSeconds,
        profile.setsConfigJson,
        profile.restBetweenSetsSeconds,
        profile.targetHands,
        profile.powerMode,
        profile.manualPowerKg,
        profile.isDefault ? 1 : 0,
        profile.preferredDeviceId,
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure('Failed to create endurance profile',
            'create_endurance_profile_failed');
      }

      final createdProfile = EnduranceProfileModelLocalX.fromRow(results.first);
      return createdProfile;
    } catch (e) {
      throw DatabaseFailure('Failed to create endurance profile: $e',
          'create_endurance_profile_failed');
    }
  }

  @override
  Future<EnduranceProfileModel> createEnduranceProfileWithId(EnduranceProfileModel profile) async {
    try {
      final results = await db.execute('''
        INSERT INTO $enduranceProfilesTable(
          id, user_id, name, work_duration_seconds, rest_duration_seconds,
          sets_config_json, rest_between_sets_seconds, target_hands, power_mode,
          manual_power_kg, is_default, preferred_device_id, created_at, updated_at
        ) VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        RETURNING *
      ''', [
        profile.id,
        profile.userId,
        profile.name,
        profile.workDurationSeconds,
        profile.restDurationSeconds,
        profile.setsConfigJson,
        profile.restBetweenSetsSeconds,
        profile.targetHands,
        profile.powerMode,
        profile.manualPowerKg,
        profile.isDefault ? 1 : 0,
        profile.preferredDeviceId,
        profile.createdAt.toIso8601String(),
        profile.updatedAt.toIso8601String(),
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure('Failed to create endurance profile with ID',
            'create_endurance_profile_with_id_failed');
      }

      final createdProfile = EnduranceProfileModelLocalX.fromRow(results.first);
      return createdProfile;
    } catch (e) {
      throw const DatabaseFailure('Failed to create endurance profile with ID',
          'create_endurance_profile_with_id_failed');
    }
  }

  @override
  Future<EnduranceProfileModel?> getEnduranceProfile(String profileId) async {
    try {
      final results = await db.execute(
          'SELECT * FROM $enduranceProfilesTable WHERE id = ?', [profileId]);

      if (results.isEmpty) {
        return null;
      }

      final result = results.first;
      final profile = EnduranceProfileModelLocalX.fromRow(result);
      return profile;
    } catch (e) {
      throw const DatabaseFailure(
          'Failed to get endurance profile', 'get_endurance_profile_failed');
    }
  }

  @override
  Future<List<EnduranceProfileModel>> getEnduranceProfiles(String userId) async {
    try {
      final results = await db.execute(
          'SELECT * FROM $enduranceProfilesTable WHERE user_id = ? ORDER BY created_at DESC',
          [userId]);

      return results.map((row) => EnduranceProfileModelLocalX.fromRow(row)).toList();
    } catch (e) {
      throw const DatabaseFailure(
          'Failed to get endurance profiles', 'get_endurance_profiles_failed');
    }
  }

  @override
  Future<EnduranceProfileModel> updateEnduranceProfile(EnduranceProfileModel profile) async {
    try {
      final results = await db.execute('''
        UPDATE $enduranceProfilesTable 
        SET name = ?, work_duration_seconds = ?, rest_duration_seconds = ?,
            sets_config_json = ?, rest_between_sets_seconds = ?, target_hands = ?,
            power_mode = ?, manual_power_kg = ?, is_default = ?, preferred_device_id = ?, updated_at = datetime()
        WHERE id = ?
        RETURNING *
      ''', [
        profile.name,
        profile.workDurationSeconds,
        profile.restDurationSeconds,
        profile.setsConfigJson,
        profile.restBetweenSetsSeconds,
        profile.targetHands,
        profile.powerMode,
        profile.manualPowerKg,
        profile.isDefault ? 1 : 0,
        profile.preferredDeviceId,
        profile.id,
      ]);

      if (results.isEmpty) {
        throw const DatabaseFailure(
            'Failed to update endurance profile - profile not found',
            'update_endurance_profile_not_found');
      }

      final updatedProfile = EnduranceProfileModelLocalX.fromRow(results.first);
      return updatedProfile;
    } catch (e) {
      throw const DatabaseFailure('Failed to update endurance profile',
          'update_endurance_profile_failed');
    }
  }

  @override
  Future<void> deleteEnduranceProfile(String profileId) async {
    try {
      await db.execute('DELETE FROM $enduranceProfilesTable WHERE id = ?', [profileId]);
    } catch (e) {
      throw const DatabaseFailure('Failed to delete endurance profile',
          'delete_endurance_profile_failed');
    }
  }

  @override
  Stream<List<EnduranceProfileModel>> watchEnduranceProfiles(String userId) {
    return db
        .watch(
            'SELECT * FROM $enduranceProfilesTable WHERE user_id = ? ORDER BY created_at DESC',
            parameters: [userId])
        .map((results) {
      try {
        return results.map((row) => EnduranceProfileModelLocalX.fromRow(row)).toList();
      } catch (e) {
        return <EnduranceProfileModel>[];
      }
    });
  }

  @override
  Future<void> updateProfilesDeviceReference(String userId, String deviceId, String? newDeviceId) async {
    try {
      await db.execute('''
        UPDATE $enduranceProfilesTable 
        SET preferred_device_id = ?, updated_at = datetime()
        WHERE user_id = ? AND preferred_device_id = ?
      ''', [
        newDeviceId, // Usually null for device deletion (simulating ON DELETE SET NULL)
        userId,
        deviceId,
      ]);
    } catch (e) {
      throw const DatabaseFailure('Failed to update profile device references',
          'update_profile_device_references_failed');
    }
  }

  @override
  Future<List<EnduranceProfileModel>> getProfilesByDeviceId(String userId, String deviceId) async {
    try {
      final results = await db.execute('''
        SELECT * FROM $enduranceProfilesTable 
        WHERE user_id = ? AND preferred_device_id = ?
        ORDER BY created_at DESC
      ''', [userId, deviceId]);

      return results.map((row) => EnduranceProfileModelLocalX.fromRow(row)).toList();
    } catch (e) {
      throw const DatabaseFailure('Failed to get profiles by device ID',
          'get_profiles_by_device_id_failed');
    }
  }
}

extension EnduranceProfileModelLocalX on EnduranceProfileModel {
  static EnduranceProfileModel fromRow(Map<String, dynamic> row) {
    return EnduranceProfileModel(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      name: row['name'] as String,
      workDurationSeconds: row['work_duration_seconds'] as int,
      restDurationSeconds: row['rest_duration_seconds'] as int,
      setsConfigJson: row['sets_config_json'] as String? ?? '[]',
      restBetweenSetsSeconds: row['rest_between_sets_seconds'] as int,
      targetHands: row['target_hands'] as String,
      powerMode: row['power_mode'] as String,
      manualPowerKg: row['manual_power_kg'] as int,
      isDefault: (row['is_default'] as int) == 1,
      preferredDeviceId: row['preferred_device_id'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
      updatedAt: DateTime.parse(row['updated_at'] as String),
    );
  }
}