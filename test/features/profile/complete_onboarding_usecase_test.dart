import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/core/utils/either.dart';
import 'package:forma_training/features/climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import 'package:forma_training/features/climbing_metrics/domain/repositories/climbing_metrics_repository.dart';
import 'package:forma_training/features/profile/domain/entities/user_profile_entity.dart';
import 'package:forma_training/features/profile/domain/repositories/profile_repository.dart';
import 'package:forma_training/features/profile/domain/usecases/complete_onboarding_usecase.dart';

final _t = DateTime(2026, 12, 10);

UserProfileEntity _profile({String id = '', String username = 'climber'}) =>
    UserProfileEntity(
      id: id,
      userId: 'u1',
      name: 'Zoë',
      username: username,
      dateOfBirth: DateTime(1990, 1, 1),
      onboardComplete: true,
      createdAt: _t,
      updatedAt: _t,
    );

ClimbingMetricsEntity _metrics({String id = '', double weightKg = 70}) =>
    ClimbingMetricsEntity(
      id: id,
      userId: 'u1',
      gender: const Gender.female(),
      weightKg: weightKg,
      heightCm: 170,
      createdAt: _t,
      updatedAt: _t,
    );

class _Profiles implements ProfileRepository {
  UserProfileEntity? row;
  bool usernameFree = true;

  /// Which unique key the database reports when both clash
  String clashCode = 'profile_already_exists';
  final created = <UserProfileEntity>[];
  final updated = <UserProfileEntity>[];

  @override
  Future<Either<Failure, UserProfileEntity>> createProfileForOnboarding(
      UserProfileEntity profile) async {
    if (row != null) return Left(NetworkFailure('exists', clashCode));
    if (takenByOthers.contains(profile.username)) {
      return const Left(ValidationFailure('taken', 'username_taken'));
    }
    created.add(profile);
    return Right(row = profile.copyWith(id: 'p1'));
  }

  final takenByOthers = <String>{};

  @override
  Future<Either<Failure, UserProfileEntity>> getProfile(String userId) async =>
      row == null
          ? const Left(NetworkFailure('none', 'profile_not_found'))
          : Right(row!);

  @override
  Future<Either<Failure, UserProfileEntity>> finishOnboarding(
      UserProfileEntity profile) async {
    updated.add(profile);
    return Right(row = profile);
  }

  @override
  Future<Either<Failure, bool>> checkUsernameAvailability(
          String username) async =>
      Right(usernameFree);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Metrics implements ClimbingMetricsRepository {
  ClimbingMetricsEntity? row;
  bool failCreate = false;
  final created = <ClimbingMetricsEntity>[];
  final updated = <ClimbingMetricsEntity>[];

  @override
  Future<Either<Failure, ClimbingMetricsEntity>> getClimbingMetrics(
          String userId) async =>
      row == null
          ? const Left(NetworkFailure('none', 'climbing_metrics_not_found'))
          : Right(row!);

  @override
  Future<Either<Failure, ClimbingMetricsEntity>> createClimbingMetrics(
      ClimbingMetricsEntity metrics) async {
    if (failCreate) return const Left(DatabaseFailure('disk', 'disk'));
    created.add(metrics);
    return Right(row = metrics.copyWith(id: 'm1'));
  }

  @override
  Future<Either<Failure, ClimbingMetricsEntity>> updateClimbingMetrics(
      ClimbingMetricsEntity metrics) async {
    updated.add(metrics);
    return Right(row = metrics);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('the profile is onboarded only after the metrics are saved', () async {
    final profiles = _Profiles();
    final metrics = _Metrics()..failCreate = true;
    final usecase =
        CompleteOnboardingUsecase(profiles: profiles, metrics: metrics);

    final failed =
        await usecase(profile: _profile(), climbingMetrics: _metrics());
    expect(failed.isLeft, isTrue);
    expect(profiles.created.single.onboardComplete, isFalse);
    expect(profiles.row!.onboardComplete, isFalse);

    // Trying again finishes the same profile instead of "already exists"
    metrics.failCreate = false;
    final retried =
        await usecase(profile: _profile(), climbingMetrics: _metrics());
    expect(retried.isRight, isTrue);
    expect(retried.right.id, 'p1');
    expect(retried.right.onboardComplete, isTrue);
    expect(metrics.created, hasLength(1));
  });

  test('a retry updates metrics an earlier attempt saved', () async {
    final profiles = _Profiles()..row = _profile(id: 'p1');
    final metrics = _Metrics()..row = _metrics(id: 'm1', weightKg: 60);
    final usecase =
        CompleteOnboardingUsecase(profiles: profiles, metrics: metrics);

    final result = await usecase(
        profile: _profile(), climbingMetrics: _metrics(weightKg: 72));
    expect(result.isRight, isTrue);
    expect(metrics.created, isEmpty);
    expect(metrics.updated.single.id, 'm1');
    expect(metrics.updated.single.weightKg, 72);
  });

  test('a retry whose clash is reported on the username still resumes',
      () async {
    final profiles = _Profiles()
      ..row = _profile(id: 'p1')
      ..clashCode = 'username_taken';
    final usecase =
        CompleteOnboardingUsecase(profiles: profiles, metrics: _Metrics());

    final result =
        await usecase(profile: _profile(), climbingMetrics: _metrics());
    expect(result.isRight, isTrue);
    expect(result.right.onboardComplete, isTrue);
  });

  test("someone else's username is reported as taken", () async {
    final profiles = _Profiles()..takenByOthers.add('climber');
    final usecase =
        CompleteOnboardingUsecase(profiles: profiles, metrics: _Metrics());

    final result =
        await usecase(profile: _profile(), climbingMetrics: _metrics());
    expect(result.left.code, 'username_taken');
  });

  test('a retry with a new username that is taken says so', () async {
    final profiles = _Profiles()
      ..row = _profile(id: 'p1', username: 'first')
      ..usernameFree = false;
    final usecase =
        CompleteOnboardingUsecase(profiles: profiles, metrics: _Metrics());

    final result = await usecase(
        profile: _profile(username: 'second'), climbingMetrics: _metrics());
    expect(result.left.code, 'username_taken');
    expect(profiles.updated, isEmpty);
  });
}
