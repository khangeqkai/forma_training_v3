import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';

abstract class AccountDeletionRepository {
  /// Delete the current user's account and all associated data
  /// This should be called while the user is still authenticated
  Future<Either<Failure, void>> deleteAccount();
}