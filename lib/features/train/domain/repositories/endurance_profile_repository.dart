import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/endurance_profile_entity.dart';

abstract class EnduranceProfileRepository {
  Future<Either<Failure, EnduranceProfileEntity>> createEnduranceProfile(
      EnduranceProfileEntity profile, String userId);
  Future<Either<Failure, EnduranceProfileEntity?>> getEnduranceProfile(String profileId);
  Future<Either<Failure, List<EnduranceProfileEntity>>> getEnduranceProfiles(String userId);
  Future<Either<Failure, EnduranceProfileEntity>> updateEnduranceProfile(
      EnduranceProfileEntity profile, String userId);
  Future<Either<Failure, void>> deleteEnduranceProfile(String profileId);
  Stream<List<EnduranceProfileEntity>> watchEnduranceProfiles(String userId);
  
  /// Update preferred_device_id for profiles referencing a specific device
  /// Used for local constraint simulation when devices are deleted
  Future<Either<Failure, void>> updateProfilesDeviceReference(
      String userId, String deviceId, String? newDeviceId);
  
  /// Get profiles that reference a specific device
  /// Used to identify affected profiles before device deletion
  Future<Either<Failure, List<EnduranceProfileEntity>>> getProfilesByDeviceId(
      String userId, String deviceId);
  
  // Profile ordering methods for local persistence
  
  /// Saves the order of endurance profiles for a user
  Future<Either<Failure, void>> saveProfileOrder(String userId, List<String> profileIds);
  
  /// Gets the saved order of endurance profiles for a user
  /// Returns null if no custom order has been saved
  Future<Either<Failure, List<String>?>> getProfileOrder(String userId);
  
  /// Clears the saved profile order for a user (resets to default ordering)
  Future<Either<Failure, void>> clearProfileOrder(String userId);
  
  /// Checks if the user has customized their profile order
  Future<Either<Failure, bool>> hasCustomProfileOrder(String userId);

  /// Creates a copy of an existing profile with a new name and ID
  Future<Either<Failure, EnduranceProfileEntity>> copyEnduranceProfile(
      String profileId, String newName, String userId);
}