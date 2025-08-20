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
}