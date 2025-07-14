import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

class GetProfileUsecase {
  final ProfileRepository repository;

  GetProfileUsecase(this.repository);

  Future<Either<Failure, UserProfileEntity>> call(String userId) async {
    LoggerService.logSystemAction(
      action: 'get_profile',
      feature: 'profile',
      context: {'user_id': userId},
      result: 'initiated',
    );

    final result = await repository.getProfile(userId);
    
    return result.fold(
      (failure) {
        LoggerService.logError(
          action: 'get_profile',
          feature: 'profile',
          errorMessage: 'Failed to get user profile',
          error: failure,
          context: {
            'user_id': userId,
            'failure_code': failure.code,
            'failure_message': failure.message,
          },
        );
        return Left(failure);
      },
      (profile) {
        LoggerService.logSystemAction(
          action: 'get_profile',
          feature: 'profile',
          result: 'success',
          context: {
            'user_id': userId,
            'profile_id': profile.id,
            'has_climbing_data': profile.boulderingScale != null || profile.sportClimbingScale != null,
            'weight_kg': profile.weightKg,
            'height_cm': profile.heightCm,
          },
        );
        return Right(profile);
      },
    );
  }
}