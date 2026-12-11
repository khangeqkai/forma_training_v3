import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/train/domain/services/max_pull_new_best.dart';
import 'package:forma_training/features/train/domain/services/rest_final_count.dart';
import 'package:forma_training/features/train/presentation/train_strings.dart';

void main() {
  group('isRestFinalCount', () {
    test('the last three seconds of a rest count down', () {
      for (final remaining in [3, 2, 1]) {
        expect(
          isRestFinalCount(restSeconds: 25, remainingSeconds: remaining),
          isTrue,
          reason: '$remaining s left',
        );
      }
    });

    test('earlier in the rest, and at zero, it does not', () {
      expect(isRestFinalCount(restSeconds: 25, remainingSeconds: 4), isFalse);
      expect(isRestFinalCount(restSeconds: 25, remainingSeconds: 0), isFalse);
    });

    test('a rest no longer than the count still looks like a rest', () {
      expect(isRestFinalCount(restSeconds: 3, remainingSeconds: 2), isFalse);
      expect(isRestFinalCount(restSeconds: 2, remainingSeconds: 1), isFalse);
    });

    test('no rest running, no count', () {
      expect(isRestFinalCount(restSeconds: null, remainingSeconds: 2), isFalse);
    });
  });

  group('bandTarget', () {
    test('a whole target has no decimal', () {
      expect(TrainStrings.bandTarget(32, 'kg'), '32 kg');
      expect(TrainStrings.bandTarget(31.96, 'kg'), '32 kg');
    });

    test('otherwise one decimal', () {
      expect(TrainStrings.bandTarget(28.8, 'kg'), '28.8 kg');
      expect(TrainStrings.bandTarget(70.548, 'lbs'), '70.5 lbs');
    });
  });

  group('isMaxPullNewBest', () {
    test('beating the record on the edge is a new best', () {
      expect(isMaxPullNewBest(sessionKg: 41.5, recordKg: 39.0), isTrue);
    });

    test('equalling or missing the record is not', () {
      expect(isMaxPullNewBest(sessionKg: 39.0, recordKg: 39.0), isFalse);
      expect(isMaxPullNewBest(sessionKg: 38.0, recordKg: 39.0), isFalse);
    });

    test('compared as saved, to one decimal', () {
      expect(isMaxPullNewBest(sessionKg: 39.04, recordKg: 39.0), isFalse);
    });

    test('nothing to beat: no record, or the hand never pulled on the edge',
        () {
      expect(isMaxPullNewBest(sessionKg: 41.5, recordKg: null), isFalse);
      expect(isMaxPullNewBest(sessionKg: 41.5, recordKg: 0), isFalse);
    });

    test('a hand that did not pull is not', () {
      expect(isMaxPullNewBest(sessionKg: 0, recordKg: 39.0), isFalse);
    });
  });
}
