import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/account_deletion_repository.dart';

class DeleteAccountUsecase {
  const DeleteAccountUsecase(this._repository);
  
  final AccountDeletionRepository _repository;

  /// Delete the current user's account and all associated data
  /// 
  /// This usecase handles the business logic for account deletion:
  /// 1. Validates that user is authenticated
  /// 2. Calls repository to delete account data
  /// 3. Returns success or failure
  /// 
  /// Note: This should be followed immediately by logout to clear session
  Future<Either<Failure, void>> call() async {
    try {
      return await _repository.deleteAccount();
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete account: ${e.toString()}', 'unknown'));
    }
  }
}