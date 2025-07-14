import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

class UpdateProfileUsecase {
  final ProfileRepository repository;

  UpdateProfileUsecase(this.repository);

  Future<Either<Failure, UserProfileEntity>> call(UserProfileEntity profile) async {
    final stopwatch = LoggerService.startPerformanceTracking('update_profile', feature: 'profile');
    
    LoggerService.logSystemAction(
      action: 'update_profile',
      feature: 'profile',
      context: {
        'user_id': profile.userId,
        'profile_id': profile.id,
        'bouldering_scale': profile.boulderingScale,
        'bouldering_grade': profile.boulderingGrade,
        'sport_climbing_scale': profile.sportClimbingScale,
        'sport_climbing_grade': profile.sportClimbingGrade,
        'weight_kg': profile.weightKg,
        'height_cm': profile.heightCm,
      },
      result: 'initiated',
    );

    final result = await repository.updateProfile(profile);
    
    return result.fold(
      (failure) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'update_profile',
          feature: 'profile',
          result: 'failed',
          context: {
            'user_id': profile.userId,
            'profile_id': profile.id,
            'error_code': failure.code,
          },
        );
        
        LoggerService.logError(
          action: 'update_profile',
          feature: 'profile',
          errorMessage: 'Failed to update user profile',
          error: failure,
          context: {
            'user_id': profile.userId,
            'profile_id': profile.id,
            'failure_code': failure.code,
            'failure_message': failure.message,
          },
        );
        
        return Left(failure);
      },
      (updatedProfile) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'update_profile',
          feature: 'profile',
          result: 'success',
          context: {
            'user_id': profile.userId,
            'profile_id': updatedProfile.id,
          },
        );
        
        LoggerService.logBusinessEvent(
          event: 'user_profile_updated',
          feature: 'profile',
          result: 'success',
          context: {
            'user_id': profile.userId,
            'profile_id': updatedProfile.id,
            'bouldering_scale': updatedProfile.boulderingScale,
            'bouldering_grade': updatedProfile.boulderingGrade,
            'sport_climbing_scale': updatedProfile.sportClimbingScale,
            'sport_climbing_grade': updatedProfile.sportClimbingGrade,
          },
        );
        
        return Right(updatedProfile);
      },
    );
  }
}