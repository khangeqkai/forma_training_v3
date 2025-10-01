import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/training_profile_entity.dart';

abstract class TrainingProfileRepository {
  /// Create a new training profile
  Future<Either<Failure, TrainingProfileEntity>> createTrainingProfile(
    TrainingProfileEntity profile,
  );

  /// Get all training profiles for a user
  Future<Either<Failure, List<TrainingProfileEntity>>> getUserTrainingProfiles(
    String userId,
  );

  /// Get a specific training profile by ID
  Future<Either<Failure, TrainingProfileEntity?>> getTrainingProfile(
    String profileId,
  );

  /// Update an existing training profile
  Future<Either<Failure, TrainingProfileEntity>> updateTrainingProfile(
    TrainingProfileEntity profile,
  );

  /// Delete a training profile
  Future<Either<Failure, void>> deleteTrainingProfile(
    String profileId,
  );
}
