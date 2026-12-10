import 'package:image_picker/image_picker.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_profile_entity.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserProfileEntity>> createProfile(
      UserProfileEntity profile);
  
  /// Creates profile during onboarding using direct Supabase insertion
  /// to avoid race conditions with username availability checking.
  /// After creation, PowerSync will sync the data down automatically.
  Future<Either<Failure, UserProfileEntity>> createProfileForOnboarding(
      UserProfileEntity profile);
      
  /// The last onboarding step: writes the profile (marked onboarded) to the
  /// server, then keeps the local copy in step.
  Future<Either<Failure, UserProfileEntity>> finishOnboarding(
      UserProfileEntity profile);

  Future<Either<Failure, UserProfileEntity>> getProfile(String userId);
  Future<Either<Failure, UserProfileEntity>> updateProfile(
      UserProfileEntity profile);
  Future<Either<Failure, bool>> checkOnboardingComplete(String userId);
  Future<Either<Failure, bool>> checkUsernameAvailability(String username);
  
  /// Upload a profile picture and update the user's profile
  Future<Either<Failure, UserProfileEntity>> uploadProfilePicture({
    required String userId,
    required XFile imageFile,
  });
  
  /// Delete the current profile picture and update the user's profile
  Future<Either<Failure, UserProfileEntity>> deleteProfilePicture({
    required String userId,
    required String? currentImageUrl,
  });
}
