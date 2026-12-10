import '../../../../core/errors/failures.dart';
import '../../../../core/utils/either.dart';
import '../repositories/auth_repository.dart';

class SignOutUsecase {
  const SignOutUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, void>> call({required bool discardUnsyncedChanges}) =>
      _repository.signOut(discardUnsyncedChanges: discardUnsyncedChanges);

  Future<Either<Failure, int>> unsyncedChangeCount() =>
      _repository.unsyncedChangeCount();
}