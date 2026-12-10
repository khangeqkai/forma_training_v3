import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/train/data/models/set_model.dart';
import 'package:forma_training/features/train/domain/entities/repetition_entity.dart';
import 'package:forma_training/features/train/domain/entities/set_entity.dart';

SetEntity _set(double? load) => SetEntity(id: 's', orderIndex: 0, repetitions: [
      RepetitionEntity(
          id: 'r1',
          type: RepetitionType.left,
          durationSeconds: 10,
          targetLoad: load),
      const RepetitionEntity(
          id: 'r2', type: RepetitionType.rest, durationSeconds: 60),
    ]);

void main() {
  group('SetModel.toJson', () {
    test('stores work reps with their target and rests without one', () {
      expect(SetModel.toJson(_set(90)), [
        [0, 90, 10],
        [2, 60],
      ]);
    });

    test('refuses a work rep with no target instead of storing 0', () {
      expect(() => SetModel.toJson(_set(null)), throwsArgumentError);
    });
  });
}
