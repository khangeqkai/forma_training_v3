import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/core/utils/either.dart';
import 'package:forma_training/features/home/domain/services/effort_signal_service.dart';
import 'package:forma_training/features/home/domain/usecases/get_effort_signal_usecase.dart';
import 'package:forma_training/features/train/domain/entities/repetition_entity.dart';
import 'package:forma_training/features/train/domain/entities/set_entity.dart';
import 'package:forma_training/features/train/domain/entities/training_profile_entity.dart';
import 'package:forma_training/features/train/domain/repositories/training_profile_repository.dart';

import 'home_insight_fixtures.dart';

class _Profiles implements TrainingProfileRepository {
  _Profiles(this.result);

  final Either<Failure, TrainingProfileEntity?> result;

  @override
  Future<Either<Failure, TrainingProfileEntity?>> getTrainingProfile(
          String profileId) async =>
      result;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

TrainingProfileEntity _workout(double load) => TrainingProfileEntity(
      id: 'p1',
      userId: 'u1',
      name: 'Endurance',
      deviceId: 'd1',
      targetPowerMode: TargetPowerMode.percentMaxPull,
      sets: [
        SetEntity(id: 's1', orderIndex: 0, repetitions: [
          RepetitionEntity(
              id: 'r1',
              type: RepetitionType.left,
              durationSeconds: 30,
              targetLoad: load),
        ]),
      ],
      createdAt: DateTime(2026, 10, 1),
      updatedAt: DateTime(2026, 10, 1),
    );

void main() {
  final day = DateTime(2026, 12, 5, 18);
  // Matches the fixture's default plan: one left rep, 30 s at 40%.
  final easyRuns = [
    for (var i = 0; i < 3; i++)
      performance(
          id: 'r$i',
          completedAt: day.subtract(Duration(days: 7 * i)),
          rating: 'easy',
          onTargetPct: 99),
  ];

  GetEffortSignalUseCase useCase(Either<Failure, TrainingProfileEntity?> r) =>
      GetEffortSignalUseCase(_Profiles(r), const EffortSignalService());

  test('kept while the workout is unchanged', () async {
    final signal = await useCase(Right(_workout(40)))(easyRuns, day);
    expect(signal, isNotNull);
  });

  test('dropped once the workout has been edited since those runs', () async {
    final signal = await useCase(Right(_workout(45)))(easyRuns, day);
    expect(signal, isNull);
  });

  test('dropped when the workout was deleted', () async {
    final signal = await useCase(const Right(null))(easyRuns, day);
    expect(signal, isNull);
  });

  test('a failed workout read is an error, not a quiet card', () {
    expect(
      useCase(const Left(ProfileFailure('offline', 'offline')))(easyRuns, day),
      throwsStateError,
    );
  });
}
