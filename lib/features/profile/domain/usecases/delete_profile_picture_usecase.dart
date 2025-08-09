import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

class DeleteProfilePictureUsecase {
  final ProfileRepository repository;

  DeleteProfilePictureUsecase(this.repository);

  Future<Either<Failure, UserProfileEntity>> call({
    required String userId,
    required String? currentImageUrl,
  }) async {
    try {
      // Delete profile picture and update profile
      final result = await repository.deleteProfilePicture(
        userId: userId,
        currentImageUrl: currentImageUrl,
      );

      return result.fold(
        (failure) => Left(failure),
        (updatedProfile) => Right(updatedProfile),
      );
    } catch (e) {
      return Left(StorageFailure(
        'Failed to delete profile picture: ${e.toString()}',
        'DELETE_FAILED',
      ));
    }
  }
}