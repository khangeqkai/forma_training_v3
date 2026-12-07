import 'package:image_picker/image_picker.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

class UploadProfilePictureUsecase {
  final ProfileRepository repository;

  UploadProfilePictureUsecase(this.repository);

  Future<Either<Failure, UserProfileEntity>> call({
    required String userId,
    required XFile imageFile,
  }) async {
    try {
      // Validate image file
      if (!_isValidImageFile(imageFile)) {
        return const Left(ValidationFailure(
          'Invalid image file format. Please select a JPEG, PNG, GIF, or WebP image.',
          'INVALID_IMAGE_FORMAT',
        ));
      }

      // Upload profile picture and update profile
      final result = await repository.uploadProfilePicture(
        userId: userId,
        imageFile: imageFile,
      );

      return result.fold(
        (failure) => Left(failure),
        (updatedProfile) => Right(updatedProfile),
      );
    } catch (e) {
      return Left(StorageFailure(
        'Failed to upload profile picture: ${e.toString()}',
        'UPLOAD_FAILED',
      ));
    }
  }

  bool _isValidImageFile(XFile file) {
    final validExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp'];
    // XFile.name, not .path: in a browser the path is a blob: URL with no
    // file extension.
    final fileName = file.name.toLowerCase();
    return validExtensions.any((ext) => fileName.endsWith(ext));
  }
}