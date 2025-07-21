import '../../../../core/errors/failures.dart';
import '../../../../core/utils/either.dart';
import '../repositories/auth_repository.dart';

class SendOtpUsecase {
  const SendOtpUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, void>> call(String email) async {
    final result = await _repository.sendOtp(email);
    
    return result.fold(
      (failure) => Left(failure),
      (success) => Right(success),
    );
  }
}