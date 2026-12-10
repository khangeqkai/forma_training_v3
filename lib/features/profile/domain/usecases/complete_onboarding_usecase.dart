import '../../../../core/errors/failures.dart';
import '../../../../core/utils/either.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../../../climbing_metrics/domain/repositories/climbing_metrics_repository.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

/// Saves a new user's profile and climbing metrics so an attempt that failed
/// part-way can be finished by trying again:
/// 1. the profile row, marked not onboarded;
/// 2. the climbing metrics (updated if an earlier attempt saved them);
/// 3. the profile marked onboarded, with the values entered now.
/// Until step 3 the app keeps the user in onboarding, so it never opens
/// without metrics.
class CompleteOnboardingUsecase {
  final ProfileRepository profiles;
  final ClimbingMetricsRepository metrics;

  const CompleteOnboardingUsecase({
    required this.profiles,
    required this.metrics,
  });

  Future<Either<Failure, UserProfileEntity>> call({
    required UserProfileEntity profile,
    required ClimbingMetricsEntity climbingMetrics,
  }) async {
    final stored = await _profileRow(profile);
    if (stored.isLeft) return Left(stored.left);

    final metricsSaved = await _saveMetrics(climbingMetrics);
    if (metricsSaved.isLeft) return Left(metricsSaved.left);

    return profiles.finishOnboarding(stored.right.copyWith(
      name: profile.name,
      username: profile.username,
      dateOfBirth: profile.dateOfBirth,
      onboardComplete: true,
      updatedAt: DateTime.now(),
    ));
  }

  /// Unique keys the insert can clash on. Postgres reports only one, so
  /// either may mean "an earlier attempt already made this user's row".
  static const _clashCodes = {'profile_already_exists', 'username_taken'};

  /// Creates the profile row, or continues with the one an earlier attempt
  /// created for this user.
  Future<Either<Failure, UserProfileEntity>> _profileRow(
      UserProfileEntity profile) async {
    final created = await profiles
        .createProfileForOnboarding(profile.copyWith(onboardComplete: false));
    if (created.isRight || !_clashCodes.contains(created.left.code)) {
      return created;
    }

    final existing = await profiles.getProfile(profile.userId);
    if (existing.isLeft) {
      // No row of this user's: the clash was someone else's username
      return existing.left.code == 'profile_not_found' ? created : existing;
    }

    // The earlier attempt held its own username; a new one must be free
    final username = profile.username;
    if (username != null && username != existing.right.username) {
      final available = await profiles.checkUsernameAvailability(username);
      if (available.isLeft) return Left(available.left);
      if (!available.right) {
        return const Left(ValidationFailure(
          'That username is taken. Choose another.',
          'username_taken',
        ));
      }
    }
    return existing;
  }

  Future<Either<Failure, ClimbingMetricsEntity>> _saveMetrics(
      ClimbingMetricsEntity entered) async {
    final current = await metrics.getClimbingMetrics(entered.userId);
    if (current.isRight) {
      return metrics.updateClimbingMetrics(entered.copyWith(
        id: current.right.id,
        createdAt: current.right.createdAt,
        updatedAt: DateTime.now(),
      ));
    }
    if (current.left.code != 'climbing_metrics_not_found') {
      return current;
    }
    return metrics.createClimbingMetrics(entered);
  }
}
