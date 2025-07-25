import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/profile_repository.dart';

class CheckUsernameAvailabilityUseCase {
  final ProfileRepository repository;

  CheckUsernameAvailabilityUseCase(this.repository);

  Future<Either<Failure, bool>> call(String username) async {
    // Trim username before checking
    final trimmedUsername = username.trim();
    
    // Basic validation before hitting the server
    if (trimmedUsername.isEmpty) {
      return const Left(ValidationFailure(
        'Username cannot be empty',
        'empty_username',
      ));
    }
    
    if (trimmedUsername.length < 3) {
      return const Left(ValidationFailure(
        'Username must be at least 3 characters',
        'username_too_short',
      ));
    }
    
    if (trimmedUsername.length > 32) {
      return const Left(ValidationFailure(
        'Username must be 32 characters or less',
        'username_too_long',
      ));
    }
    
    return repository.checkUsernameAvailability(trimmedUsername);
  }
}