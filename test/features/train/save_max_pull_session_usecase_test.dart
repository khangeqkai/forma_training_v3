import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/core/utils/either.dart';
import 'package:forma_training/features/train/domain/entities/max_pull_session_entity.dart';
import 'package:forma_training/features/train/domain/repositories/max_pull_session_repository.dart';
import 'package:forma_training/features/train/domain/usecases/save_max_pull_session_usecase.dart';

class _Repository implements MaxPullSessionRepository {
  final saved = <MaxPullSessionEntity>[];

  @override
  Future<Either<Failure, MaxPullSessionEntity>> createMaxPullSession(
      MaxPullSessionEntity session) async {
    saved.add(session);
    return Right(session);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

SaveMaxPullSessionParams _params(Uint8List? blob) => SaveMaxPullSessionParams(
      userId: 'u',
      sessionRating: 'moderate',
      maxPullLeft: 40,
      maxPullRight: 41,
      workloadLeft: 0,
      workloadRight: 0,
      temporalDataBlob: blob,
    );

void main() {
  group('SaveMaxPullSessionUseCase', () {
    for (final (name, blob) in [
      ('no curve', null),
      ('an empty curve', Uint8List(0)),
    ]) {
      test('refuses a max pull with $name', () async {
        final repository = _Repository();
        final result =
            await SaveMaxPullSessionUseCase(repository)(_params(blob));
        expect(result.isLeft, isTrue);
        expect(result.left.code, 'max_pull_no_force_curve');
        expect(repository.saved, isEmpty);
      });
    }

    test('saves a max pull with its curve', () async {
      final repository = _Repository();
      final result = await SaveMaxPullSessionUseCase(repository)(
          _params(Uint8List.fromList([1, 2, 3])));
      expect(result.isRight, isTrue);
      expect(repository.saved, hasLength(1));
    });
  });
}
