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
}