import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

class CreateProfileUsecase {
  final ProfileRepository repository;

  CreateProfileUsecase(this.repository);

  Future<Either<Failure, UserProfileEntity>> call(UserProfileEntity profile) async {
    final stopwatch = LoggerService.startPerformanceTracking('create_profile', feature: 'profile');
    
    LoggerService.logSystemAction(
      action: 'create_profile',
      feature: 'profile',
      context: {
        'user_id': profile.userId,
        'bouldering_scale': profile.boulderingScale,
        'bouldering_grade': profile.boulderingGrade,
        'sport_climbing_scale': profile.sportClimbingScale,
        'sport_climbing_grade': profile.sportClimbingGrade,
        'weight_kg': profile.weightKg,
        'height_cm': profile.heightCm,
      },
      result: 'initiated',
    );

    final result = await repository.createProfile(profile);
    
    return result.fold(
      (failure) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'create_profile',
          feature: 'profile',
          result: 'failed',
          context: {
            'user_id': profile.userId,
            'error_code': failure.code,
          },
        );
        
        LoggerService.logError(
          action: 'create_profile',
          feature: 'profile',
          errorMessage: 'Failed to create user profile',
          error: failure,
          context: {
            'user_id': profile.userId,
            'failure_code': failure.code,
            'failure_message': failure.message,
          },
        );
        
        return Left(failure);
      },
      (createdProfile) {
        LoggerService.endPerformanceTracking(
          stopwatch,
          'create_profile',
          feature: 'profile',
          result: 'success',
          context: {
            'user_id': profile.userId,
            'profile_id': createdProfile.id,
          },
        );
        
        LoggerService.logBusinessEvent(
          event: 'user_profile_created',
          feature: 'profile',
          result: 'success',
          context: {
            'user_id': profile.userId,
            'profile_id': createdProfile.id,
            'bouldering_scale': createdProfile.boulderingScale,
            'bouldering_grade': createdProfile.boulderingGrade,
            'sport_climbing_scale': createdProfile.sportClimbingScale,
            'sport_climbing_grade': createdProfile.sportClimbingGrade,
            'onboarding_completed': true,
          },
        );
        
        return Right(createdProfile);
      },
    );
  }
}